import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../controllers/app_preferences_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/diagnosis_result.dart';
import '../models/disease_advisory.dart';
import '../services/advisory_service.dart';
import '../services/chat_service.dart';
import '../services/classifier_service.dart';
import '../services/storage_service.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/advisory_card.dart';
import '../widgets/app_bar_controls.dart';
import '../widgets/dosage_calculator_card.dart';
import '../widgets/heatmap_overlay.dart';
import 'chat_screen.dart';

/// Displays the scanned sugarcane leaf, 4x4 XAI focus heatmap, voice playback,
/// Guntha/Acre dosage calculator, pathology guidance, and Share / Ask AI actions.
class ReportDetailScreen extends StatefulWidget {
  final DiagnosisResult result;
  final AppPreferencesController preferences;
  final ClassifierService classifierService;
  final AdvisoryService advisoryService;
  final StorageService storageService;
  final ChatService chatService;
  final VoiceService voiceService;
  final ValueChanged<DiagnosisResult>? onAskAssistant;
  final ValueChanged<DiagnosisResult>? onResultUpdated;

  const ReportDetailScreen({
    super.key,
    required this.result,
    required this.preferences,
    required this.classifierService,
    required this.advisoryService,
    required this.storageService,
    required this.chatService,
    required this.voiceService,
    this.onAskAssistant,
    this.onResultUpdated,
  });

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  static const String _reportSpeechId = 'report_detail_summary';

  late DiagnosisResult _result;
  DiseaseAdvisory? _advisory;
  String? _loadedLang;
  bool _showHeatmap = false;
  bool _computingHeatmap = false;

  @override
  void initState() {
    super.initState();
    _result = widget.result;
    widget.preferences.addListener(_onPrefsChanged);
    _loadAdvisory();
  }

  void _onPrefsChanged() {
    if (widget.preferences.languageCode != _loadedLang) {
      _loadAdvisory();
    }
  }

  Future<void> _loadAdvisory() async {
    final lang = widget.preferences.languageCode;
    final loaded = await widget.advisoryService.loadAdvisory(
      _result.predictedClass,
      languageCode: lang,
    );
    if (mounted) {
      setState(() {
        _advisory = loaded;
        _loadedLang = lang;
      });
    }
  }

  Future<void> _toggleHeatmap(bool enabled) async {
    if (!enabled) {
      setState(() => _showHeatmap = false);
      return;
    }

    if (_result.occlusionHeatmap != null) {
      setState(() => _showHeatmap = true);
      return;
    }

    setState(() {
      _showHeatmap = true;
      _computingHeatmap = true;
    });

    try {
      final heatmap = await widget.classifierService.computeOcclusionHeatmap(
        _result.imagePath,
        targetClass: _result.predictedClass,
      );
      final updated = _result.copyWith(occlusionHeatmap: heatmap);

      if (!_result.isUncertain) {
        await widget.storageService.updateDiagnosis(updated);
      }

      if (!mounted) return;
      setState(() {
        _result = updated;
        _computingHeatmap = false;
      });
      widget.onResultUpdated?.call(updated);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _showHeatmap = false;
        _computingHeatmap = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not compute focus map: $e')),
      );
    }
  }

  Future<void> _toggleListenReport() async {
    final isThisSpeaking =
        widget.voiceService.isSpeaking.value &&
        widget.voiceService.activeSpeakingId.value == _reportSpeechId;

    if (isThisSpeaking) {
      await widget.voiceService.stopSpeaking();
      return;
    }

    final advisory = _advisory;
    final lang = widget.preferences.languageCode;
    final pct = (_result.confidence * 100).toStringAsFixed(0);
    final diseaseName = advisory?.displayName ?? _result.predictedClass;

    final speechBuffer = StringBuffer()..write('$diseaseName. ');
    if (advisory != null) {
      speechBuffer
        ..write('${advisory.severityLevel}. ')
        ..write('$pct%. ')
        ..write('${advisory.confirmationCheck}. ')
        ..write('${advisory.immediateActions.join('. ')}. ')
        ..write(advisory.antibioticsNote);
    } else {
      speechBuffer.write('$pct%.');
    }

    await widget.voiceService.speak(
      speechBuffer.toString(),
      languageCode: lang,
      utteranceId: _reportSpeechId,
    );
  }

  Future<void> _shareReport() async {
    final advisory = _advisory;
    final pct = (_result.confidence * 100).toStringAsFixed(1);
    final dateStr = DateFormat('dd MMM yyyy, hh:mm a').format(
      _result.timestamp,
    );

    final buffer = StringBuffer()
      ..writeln('Sugarcane Leaf Doctor — Field Report')
      ..writeln('Date: $dateStr')
      ..writeln(
        'Diagnosis: ${advisory?.displayName ?? _result.predictedClass} ($pct%)',
      )
      ..writeln(
        'Status: ${_result.isUncertain ? 'Uncertain (<70%)' : 'Confident'}',
      );

    if (advisory != null) {
      buffer
        ..writeln('Pathogen: ${advisory.pathogen} (${advisory.pathogenType})')
        ..writeln('Severity: ${advisory.severityLevel}')
        ..writeln('\nConfirmation:\n${advisory.confirmationCheck}')
        ..writeln(
          '\nImmediate Actions:\n- ${advisory.immediateActions.join('\n- ')}',
        );
      if (advisory.bioAgents.isNotEmpty) {
        buffer.writeln('\nBio-Agents:\n- ${advisory.bioAgents.join('\n- ')}');
      }
      if (advisory.chemicalControl.isNotEmpty) {
        buffer.writeln(
          '\nControl:\n- ${advisory.chemicalControl.join('\n- ')}',
        );
      }
      buffer
        ..writeln('\nAntibiotics Warning:\n${advisory.antibioticsNote}')
        ..writeln('\nPrevention:\n- ${advisory.prevention.join('\n- ')}');
    }

    final file = File(_result.imagePath);
    if (await file.exists()) {
      await Share.shareXFiles(
        [XFile(file.path)],
        text: buffer.toString(),
        subject:
            'Sugarcane Diagnosis: ${advisory?.displayName ?? _result.predictedClass}',
      );
    } else {
      await Share.share(
        buffer.toString(),
        subject:
            'Sugarcane Diagnosis: ${advisory?.displayName ?? _result.predictedClass}',
      );
    }
  }

  void _openAssistant() {
    widget.voiceService.stopSpeaking();
    if (widget.onAskAssistant != null) {
      widget.onAskAssistant!(_result);
      Navigator.of(context).pop();
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatScreen(
          preferences: widget.preferences,
          advisoryService: widget.advisoryService,
          storageService: widget.storageService,
          chatService: widget.chatService,
          voiceService: widget.voiceService,
          initialAttachedDiagnosis: _result,
        ),
      ),
    );
  }

  @override
  void dispose() {
    widget.preferences.removeListener(_onPrefsChanged);
    widget.voiceService.stopSpeaking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final advisory = _advisory;
    final brightness = Theme.of(context).brightness;
    final scheme = Theme.of(context).colorScheme;
    final accent = AppTheme.diseaseColor(
      _result.predictedClass,
      isUncertain: _result.isUncertain,
      brightness: brightness,
    );
    final pct = (_result.confidence * 100).toStringAsFixed(1);
    final dateStr = DateFormat('dd MMM yyyy, hh:mm a').format(
      _result.timestamp,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.reportTitle),
        actions: [
          IconButton(
            tooltip: l10n.shareReport,
            onPressed: _shareReport,
            icon: const Icon(Icons.share_rounded),
          ),
          AppBarControls(preferences: widget.preferences),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          HeatmapOverlay(
            imagePath: _result.imagePath,
            heatmap: _result.occlusionHeatmap,
            showHeatmap: _showHeatmap,
            isComputing: _computingHeatmap,
          ),
          const SizedBox(height: 12),
          _buildListenButton(l10n, scheme),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: SwitchListTile(
              value: _showHeatmap,
              onChanged: _computingHeatmap ? null : _toggleHeatmap,
              activeThumbColor: scheme.secondary,
              secondary: Icon(Icons.grid_on_rounded, color: scheme.secondary),
              title: Text(
                l10n.showHeatmapTitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                l10n.showHeatmapSubtitle,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildSummaryCard(l10n, advisory, accent, pct, dateStr, brightness),
          const SizedBox(height: 16),
          if (advisory != null) ...[
            AdvisoryCard(
              title: l10n.cardConfirmationTitle,
              subheading: l10n.cardConfirmationSub,
              icon: Icons.fact_check_rounded,
              accentColor: scheme.secondary,
              body: advisory.confirmationCheck,
              bullets: advisory.keywords,
            ),
            const SizedBox(height: 14),
            AdvisoryCard(
              title: l10n.cardImmediateTitle,
              subheading: l10n.cardImmediateSub,
              icon: Icons.bolt_rounded,
              accentColor: accent,
              bullets: advisory.immediateActions,
            ),
            const SizedBox(height: 14),
            _buildControlAndAntibioticsCard(l10n, advisory, brightness),
            const SizedBox(height: 14),
            DosageCalculatorCard(
              diseaseClass: _result.predictedClass,
              languageCode: widget.preferences.languageCode,
            ),
            const SizedBox(height: 14),
            AdvisoryCard(
              title: l10n.cardPreventionTitle,
              subheading: l10n.cardPreventionSub,
              icon: Icons.shield_rounded,
              accentColor: scheme.primary,
              bullets: advisory.prevention,
            ),
            const SizedBox(height: 14),
          ],
          AdvisoryCard(
            title: l10n.cardKvkTitle,
            icon: Icons.account_balance_outlined,
            accentColor: scheme.secondary,
            body: l10n.cardKvkBody,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _openAssistant,
            icon: const Icon(Icons.support_agent_rounded),
            label: Text(l10n.askAiAboutReport),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _shareReport,
            icon: const Icon(Icons.share_rounded),
            label: Text(l10n.shareReport),
          ),
        ],
      ),
    );
  }

  Widget _buildListenButton(AppLocalizations l10n, ColorScheme scheme) {
    return ValueListenableBuilder<String?>(
      valueListenable: widget.voiceService.activeSpeakingId,
      builder: (context, activeId, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: widget.voiceService.isSpeaking,
          builder: (context, speaking, _) {
            final isPlaying = speaking && activeId == _reportSpeechId;
            return SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: isPlaying
                      ? AppTheme.dangerRed
                      : scheme.secondary,
                  foregroundColor: isPlaying ? Colors.white : scheme.onSecondary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _toggleListenReport,
                icon: Icon(
                  isPlaying
                      ? Icons.stop_circle_rounded
                      : Icons.volume_up_rounded,
                  size: 24,
                ),
                label: Text(
                  isPlaying ? l10n.stopListening : l10n.listenToReport,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSummaryCard(
    AppLocalizations l10n,
    DiseaseAdvisory? advisory,
    Color accent,
    String pct,
    String dateStr,
    Brightness brightness,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final pathogenType = advisory?.pathogenType ?? 'Unknown';
    final displayName = advisory?.displayName ?? _result.predictedClass;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.55), width: 1.4),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accent.withValues(alpha: 0.55)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      AppTheme.diseaseIcon(_result.predictedClass),
                      color: accent,
                      size: 17,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      displayName,
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: scheme.secondary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  l10n.pathogenLabel(pathogenType),
                  style: TextStyle(
                    color: scheme.secondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$pct%',
                style: TextStyle(
                  color: accent,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _result.isUncertain
                          ? l10n.uncertainDetection
                          : l10n.confidentDetection,
                      style: TextStyle(
                        color: _result.isUncertain
                            ? AppTheme.warningAmber
                            : scheme.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                      ),
                    ),
                    Text(
                      dateStr,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (advisory != null && advisory.summary.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              advisory.summary,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
          const SizedBox(height: 16),
          Text(
            l10n.probabilityBreakdown,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          ..._result.sortedProbabilities.map((entry) {
            final barColor = AppTheme.diseaseColor(
              entry.key,
              brightness: brightness,
            );
            final labelPct = (entry.value * 100).toStringAsFixed(1);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        entry.key,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '$labelPct%',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: entry.value.clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                      valueColor: AlwaysStoppedAnimation<Color>(barColor),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildControlAndAntibioticsCard(
    AppLocalizations l10n,
    DiseaseAdvisory advisory,
    Brightness brightness,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final danger = brightness == Brightness.light
        ? const Color(0xFFB91C1C)
        : AppTheme.dangerRed;

    final controlBullets = <String>[
      if (advisory.bioAgents.isNotEmpty) ...[
        ...advisory.bioAgents.map((b) => '${l10n.bioAgentPrefix}: $b'),
      ] else if (advisory.isViral)
        l10n.viralBioAgentNote,
      if (advisory.chemicalControl.isNotEmpty)
        ...advisory.chemicalControl
      else if (advisory.isHealthy)
        l10n.healthyChemicalNote,
    ];

    return Column(
      children: [
        AdvisoryCard(
          title: l10n.cardControlTitle,
          subheading: advisory.isViral
              ? l10n.cardControlSubViral
              : l10n.cardControlSubFungal,
          icon: Icons.science_rounded,
          accentColor: scheme.secondary,
          bullets: controlBullets,
        ),
        const SizedBox(height: 12),
        AdvisoryCard(
          title: l10n.cardAntibioticsTitle,
          subheading: l10n.cardAntibioticsSub,
          icon: Icons.warning_amber_rounded,
          accentColor: danger,
          highlighted: true,
          body: advisory.antibioticsNote,
        ),
      ],
    );
  }
}
