import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../controllers/app_preferences_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/diagnosis_result.dart';
import '../models/disease_advisory.dart';
import '../services/advisory_service.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import '../services/classifier_service.dart';
import '../services/remote_sync_service.dart';
import '../services/storage_service.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bar_controls.dart';
import '../widgets/dosage_calculator_card.dart';
import 'report_detail_screen.dart';

/// Organized farmer home dashboard showing greeting, live sync status,
/// quick actions, latest scan, and trilingual MPKV/VSI disease guide.
class HomeScreen extends StatefulWidget {
  final AppPreferencesController preferences;
  final AuthService authService;
  final ClassifierService classifierService;
  final AdvisoryService advisoryService;
  final StorageService storageService;
  final ChatService chatService;
  final VoiceService voiceService;
  final RemoteSyncService syncService;
  final int refreshSignal;
  final ValueChanged<int> onNavigateTab;
  final ValueChanged<DiagnosisResult> onAskAssistant;

  const HomeScreen({
    super.key,
    required this.preferences,
    required this.authService,
    required this.classifierService,
    required this.advisoryService,
    required this.storageService,
    required this.chatService,
    required this.voiceService,
    required this.syncService,
    required this.refreshSignal,
    required this.onNavigateTab,
    required this.onAskAssistant,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<DiagnosisResult> _reports = [];
  bool _loading = true;
  String? _loadedLang;

  @override
  void initState() {
    super.initState();
    widget.preferences.addListener(_onPrefsChanged);
    _loadDashboard();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshSignal != oldWidget.refreshSignal) {
      _loadDashboard();
    }
  }

  void _onPrefsChanged() {
    if (widget.preferences.languageCode != _loadedLang) {
      _loadDashboard();
    }
  }

  Future<void> _loadDashboard() async {
    final lang = widget.preferences.languageCode;
    final uid = widget.authService.currentUser?.id;
    await widget.advisoryService.ensureLoaded(languageCode: lang);
    final reports = await widget.storageService.loadHistory(userId: uid);
    await widget.syncService.refreshStatus(userId: uid);

    if (!mounted) return;
    setState(() {
      _reports = reports;
      _loading = false;
      _loadedLang = lang;
    });
  }

  void _openDosageSheet(AppLocalizations l10n) {
    var selectedDisease =
        _reports.isNotEmpty ? _reports.first.predictedClass : 'RedRot';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: selectedDisease,
                      decoration: InputDecoration(
                        labelText: l10n.homeSelectDiseaseLabel,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'RedRot',
                          child: Text(l10n.classRedRot),
                        ),
                        DropdownMenuItem(
                          value: 'Rust',
                          child: Text(l10n.classRust),
                        ),
                        DropdownMenuItem(
                          value: 'Mosaic',
                          child: Text(l10n.classMosaic),
                        ),
                        DropdownMenuItem(
                          value: 'Yellow',
                          child: Text(l10n.classYellow),
                        ),
                        DropdownMenuItem(
                          value: 'Healthy',
                          child: Text(l10n.classHealthy),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setSheetState(() => selectedDisease = v);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DosageCalculatorCard(
                      diseaseClass: selectedDisease,
                      languageCode: widget.preferences.languageCode,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openAdvisoryModal(DiseaseAdvisory advisory, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AppTheme.diseaseColor(
      advisory.className,
      brightness: Theme.of(context).brightness,
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: scheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          expand: false,
          builder: (_, scrollController) {
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        AppTheme.diseaseIcon(advisory.className),
                        color: accent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            advisory.displayName,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            '${advisory.pathogen} (${advisory.pathogenType})',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  advisory.summary,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.cardConfirmationTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  advisory.confirmationCheck,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.cardAntibioticsTitle,
                  style: TextStyle(
                    color: AppTheme.dangerRed,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  advisory.antibioticsNote,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    widget.onNavigateTab(3); // Agri-Chat tab
                  },
                  icon: const Icon(Icons.support_agent_rounded),
                  label: Text(l10n.tabChat),
                ),
              ],
            );
          },
        );
      },
    );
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
    final user = widget.authService.currentUser;
    final lang = widget.preferences.languageCode;
    final advisories = widget.advisoryService.diseaseList(languageCode: lang);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/app_icon.png',
                width: 30,
                height: 30,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.appTitle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          AppBarControls(preferences: widget.preferences),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboard,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            _buildGreetingAndSyncBanner(
              l10n,
              scheme,
              user?.fullName ?? l10n.homeFarmerFallback,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.homeQuickActionsTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.42,
              children: [
                _QuickActionTile(
                  icon: Icons.document_scanner_rounded,
                  title: l10n.homeActionScanTitle,
                  subtitle: l10n.homeActionScanSub,
                  color: scheme.primary,
                  onTap: () => widget.onNavigateTab(1),
                ),
                _QuickActionTile(
                  icon: Icons.support_agent_rounded,
                  title: l10n.homeActionChatTitle,
                  subtitle: l10n.homeActionChatSub,
                  color: scheme.secondary,
                  onTap: () => widget.onNavigateTab(3),
                ),
                _QuickActionTile(
                  icon: Icons.history_rounded,
                  title: l10n.homeActionReportsTitle,
                  subtitle: l10n.homeReportsCount(_reports.length),
                  color: AppTheme.warningAmber,
                  onTap: () => widget.onNavigateTab(2),
                ),
                _QuickActionTile(
                  icon: Icons.calculate_rounded,
                  title: l10n.homeActionCalcTitle,
                  subtitle: l10n.homeActionCalcSub,
                  color: const Color(0xFFA855F7),
                  onTap: () => _openDosageSheet(l10n),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              l10n.homeLatestScanTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_reports.isEmpty)
              _buildEmptyScanPrompt(l10n, scheme)
            else
              _buildLatestScanCard(_reports.first, l10n, scheme),
            const SizedBox(height: 18),
            Text(
              l10n.homeDiseaseGuideTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            ...advisories.map(
              (adv) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _DiseaseGuideTile(
                  advisory: adv,
                  onTap: () => _openAdvisoryModal(adv, l10n),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGreetingAndSyncBanner(
    AppLocalizations l10n,
    ColorScheme scheme,
    String name,
  ) {
    return ValueListenableBuilder<SyncSnapshot>(
      valueListenable: widget.syncService.syncState,
      builder: (context, snap, _) {
        final isOnline = snap.isOnline;
        final badgeColor = isOnline ? scheme.primary : AppTheme.warningAmber;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.homeGreeting(name),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      final uid = widget.authService.currentUser?.id;
                      if (uid != null) {
                        widget.syncService.syncPending(userId: uid);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: badgeColor),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            snap.isSyncing
                                ? Icons.sync_rounded
                                : (isOnline
                                    ? Icons.cloud_done_rounded
                                    : Icons.cloud_off_rounded),
                            size: 15,
                            color: badgeColor,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            isOnline ? l10n.onlineLabel : l10n.offlineLabel,
                            style: TextStyle(
                              color: badgeColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                snap.pendingCount == 0
                    ? l10n.homeLocalDbSynced
                    : l10n.homeLocalDbPending(snap.pendingCount),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyScanPrompt(AppLocalizations l10n, ColorScheme scheme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          Icon(Icons.eco_outlined, color: scheme.primary, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.homeNoScansYet,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () => widget.onNavigateTab(1),
            child: Text(l10n.tabScan),
          ),
        ],
      ),
    );
  }

  Widget _buildLatestScanCard(
    DiagnosisResult item,
    AppLocalizations l10n,
    ColorScheme scheme,
  ) {
    final advisory = widget.advisoryService.getAdvisory(
      item.predictedClass,
      languageCode: widget.preferences.languageCode,
    );
    final accent = AppTheme.diseaseColor(
      item.predictedClass,
      isUncertain: item.isUncertain,
      brightness: Theme.of(context).brightness,
    );
    final pct = (item.confidence * 100).toStringAsFixed(1);
    final dateStr = DateFormat('dd MMM yyyy • hh:mm a').format(item.timestamp);
    final imgFile = File(item.imagePath);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.of(context).push(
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
              onResultUpdated: (_) => _loadDashboard(),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accent.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 68,
                height: 68,
                child: imgFile.existsSync()
                    ? Image.file(imgFile, fit: BoxFit.cover)
                    : Container(
                        color: accent.withValues(alpha: 0.14),
                        child: Icon(
                          AppTheme.diseaseIcon(item.predictedClass),
                          color: accent,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    advisory?.displayName ?? item.predictedClass,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$pct% • $dateStr',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.tabChat,
              onPressed: () => widget.onAskAssistant(item),
              icon: Icon(Icons.support_agent_rounded, color: scheme.secondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 15.5,
                      ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DiseaseGuideTile extends StatelessWidget {
  final DiseaseAdvisory advisory;
  final VoidCallback onTap;

  const _DiseaseGuideTile({
    required this.advisory,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AppTheme.diseaseColor(
      advisory.className,
      brightness: Theme.of(context).brightness,
    );

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                AppTheme.diseaseIcon(advisory.className),
                color: accent,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    advisory.displayName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontSize: 15.5,
                        ),
                  ),
                  Text(
                    '${advisory.pathogenType} • ${advisory.severityLevel}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Theme.of(context).hintColor,
            ),
          ],
        ),
      ),
    );
  }
}
