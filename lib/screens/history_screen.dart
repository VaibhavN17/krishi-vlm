import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../controllers/app_preferences_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/diagnosis_result.dart';
import '../models/user_account.dart';
import '../services/advisory_service.dart';
import '../services/chat_service.dart';
import '../services/classifier_service.dart';
import '../services/remote_sync_service.dart';
import '../services/storage_service.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bar_controls.dart';
import 'report_detail_screen.dart';

/// Displays saved leaf scan reports with disease filter chips and delete support.
class HistoryScreen extends StatefulWidget {
  final AppPreferencesController preferences;
  final ClassifierService classifierService;
  final AdvisoryService advisoryService;
  final StorageService storageService;
  final ChatService chatService;
  final VoiceService voiceService;
  final RemoteSyncService? syncService;
  final UserAccount? farmerProfile;
  final String? userId;
  final int refreshSignal;
  final ValueChanged<DiagnosisResult>? onAskAssistant;

  const HistoryScreen({
    super.key,
    required this.preferences,
    required this.classifierService,
    required this.advisoryService,
    required this.storageService,
    required this.chatService,
    required this.voiceService,
    this.syncService,
    this.farmerProfile,
    this.userId,
    required this.refreshSignal,
    this.onAskAssistant,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const List<String> _filters = [
    'All',
    'RedRot',
    'Rust',
    'Mosaic',
    'Yellow',
    'Healthy',
  ];

  List<DiagnosisResult> _allReports = [];
  String _selectedFilter = 'All';
  bool _loading = true;
  String? _loadedLang;

  @override
  void initState() {
    super.initState();
    widget.preferences.addListener(_onPrefsChanged);
    _loadReports();
  }

  @override
  void didUpdateWidget(covariant HistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshSignal != oldWidget.refreshSignal) {
      _loadReports();
    }
  }

  void _onPrefsChanged() {
    if (widget.preferences.languageCode != _loadedLang) {
      _loadReports();
    }
  }

  Future<void> _loadReports() async {
    final lang = widget.preferences.languageCode;
    await widget.advisoryService.ensureLoaded(languageCode: lang);
    final items = await widget.storageService.loadHistory(
      userId: widget.userId,
    );
    if (!mounted) return;
    setState(() {
      _allReports = items;
      _loading = false;
      _loadedLang = lang;
    });
  }

  List<DiagnosisResult> get _filteredReports {
    if (_selectedFilter == 'All') return _allReports;
    return _allReports
        .where((r) => r.predictedClass == _selectedFilter)
        .toList();
  }

  String _localizedFilterLabel(String filter, AppLocalizations l10n) {
    switch (filter) {
      case 'All':
        return l10n.filterAll;
      case 'RedRot':
        return l10n.classRedRot;
      case 'Rust':
        return l10n.classRust;
      case 'Mosaic':
        return l10n.classMosaic;
      case 'Yellow':
        return l10n.classYellow;
      case 'Healthy':
        return l10n.classHealthy;
      default:
        return filter;
    }
  }

  Future<void> _deleteReport(DiagnosisResult item, AppLocalizations l10n) async {
    await widget.storageService.deleteDiagnosis(item.id);
    if (!mounted) return;
    setState(() {
      _allReports.removeWhere((r) => r.id == item.id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.deletedReport(item.predictedClass))),
    );
  }

  Future<void> _openReport(DiagnosisResult item) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReportDetailScreen(
          result: item,
          preferences: widget.preferences,
          classifierService: widget.classifierService,
          advisoryService: widget.advisoryService,
          storageService: widget.storageService,
          chatService: widget.chatService,
          voiceService: widget.voiceService,
          onAskAssistant: widget.onAskAssistant,
          onResultUpdated: (_) => _loadReports(),
        ),
      ),
    );
    await _loadReports();
  }

  @override
  void dispose() {
    widget.preferences.removeListener(_onPrefsChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final filtered = _filteredReports;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.savedReportsTitle),
        actions: [
          if (_allReports.isNotEmpty)
            IconButton(
              tooltip: l10n.refreshTooltip,
              onPressed: _loadReports,
              icon: const Icon(Icons.refresh_rounded),
            ),
          AppBarControls(preferences: widget.preferences),
        ],
      ),
      body: Column(
        children: [
          _buildFarmerStorageSummaryCard(l10n, scheme),
          SizedBox(
            height: 52,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final selected = _selectedFilter == filter;
                final chipColor = filter == 'All'
                    ? scheme.primary
                    : AppTheme.diseaseColor(filter, brightness: brightness);
                return FilterChip(
                  label: Text(_localizedFilterLabel(filter, l10n)),
                  selected: selected,
                  selectedColor: chipColor.withValues(alpha: 0.2),
                  checkmarkColor: chipColor,
                  side: BorderSide(
                    color: selected
                        ? chipColor
                        : Theme.of(context).dividerColor,
                  ),
                  onSelected: (_) => setState(() => _selectedFilter = filter),
                );
              },
            ),
          ),
          Expanded(
            child: _loading
                ? Center(
                    child: CircularProgressIndicator(color: scheme.primary),
                  )
                : filtered.isEmpty
                    ? _emptyState(l10n, scheme)
                    : RefreshIndicator(
                        color: scheme.primary,
                        onRefresh: _loadReports,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) =>
                              _buildReportCard(filtered[index], l10n),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFarmerStorageSummaryCard(
    AppLocalizations l10n,
    ColorScheme scheme,
  ) {
    final user = widget.farmerProfile;
    final syncedCount = _allReports.where((r) => r.isSynced).length;
    final localOnlyCount = _allReports.length - syncedCount;

    final landLine = user == null
        ? ''
        : [
            user.fullName,
            if (user.village.isNotEmpty) user.village,
            '${user.farmAreaAcres.toStringAsFixed(1)} ${l10n.plotUnitAcre} (${user.farmAreaGuntha} ${l10n.plotUnitGuntha})',
            if (user.caneVariety.isNotEmpty) user.caneVariety,
          ].join(' • ');

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (landLine.isNotEmpty) ...[
            Row(
              children: [
                Icon(Icons.landscape_rounded, size: 16, color: scheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    landLine,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
          ],
          Row(
            children: [
              Icon(
                Icons.storage_rounded,
                size: 15,
                color: scheme.secondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.reportsStorageSummary(
                    _allReports.length,
                    syncedCount,
                    localOnlyCount,
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _emptyState(AppLocalizations l10n, ColorScheme scheme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: scheme.surface,
                shape: BoxShape.circle,
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Icon(
                Icons.history_toggle_off_rounded,
                size: 40,
                color: Theme.of(context).hintColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _selectedFilter == 'All'
                  ? l10n.emptyReportsAll
                  : l10n.emptyReportsFiltered(
                      _localizedFilterLabel(_selectedFilter, l10n),
                    ),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.emptyReportsHint,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).hintColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(DiagnosisResult item, AppLocalizations l10n) {
    final lang = widget.preferences.languageCode;
    final advisory = widget.advisoryService.getAdvisory(
      item.predictedClass,
      languageCode: lang,
    );
    final brightness = Theme.of(context).brightness;
    final scheme = Theme.of(context).colorScheme;
    final accent = AppTheme.diseaseColor(
      item.predictedClass,
      isUncertain: item.isUncertain,
      brightness: brightness,
    );
    final pct = (item.confidence * 100).toStringAsFixed(1);
    final dateStr = DateFormat('dd MMM yyyy • hh:mm a').format(item.timestamp);
    final imageFile = File(item.imagePath);

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppTheme.dangerRed.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.dangerRed.withValues(alpha: 0.6)),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: AppTheme.dangerRed,
        ),
      ),
      onDismissed: (_) => _deleteReport(item, l10n),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openReport(item),
        child: Container(
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: imageFile.existsSync()
                      ? Image.file(imageFile, fit: BoxFit.cover)
                      : Container(
                          color: scheme.primary.withValues(alpha: 0.1),
                          child: Icon(
                            Icons.eco_rounded,
                            color: scheme.primary,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            advisory?.displayName ?? item.predictedClass,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontSize: 16),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$pct%',
                            style: TextStyle(
                              color: accent,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      advisory != null
                          ? '${advisory.pathogenType} • ${advisory.severityLevel}'
                          : item.predictedClass,
                      style: TextStyle(
                        color: scheme.secondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          item.isSynced
                              ? Icons.cloud_done_outlined
                              : Icons.cloud_upload_outlined,
                          size: 14,
                          color: item.isSynced
                              ? scheme.primary
                              : Theme.of(context).hintColor,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            dateStr,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.deleteTooltip,
                onPressed: () => _deleteReport(item, l10n),
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: Theme.of(context).hintColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
