import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../controllers/app_preferences_controller.dart';
import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/remote_sync_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bar_controls.dart';

/// Farmer profile, land details editor, data storage transparency summary,
/// local-first sync status, and logout (admin AI/DB config lives in code only).
class ProfileScreen extends StatefulWidget {
  final AppPreferencesController preferences;
  final AuthService authService;
  final StorageService storageService;
  final RemoteSyncService syncService;

  const ProfileScreen({
    super.key,
    required this.preferences,
    required this.authService,
    required this.storageService,
    required this.syncService,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const List<String> _varieties = [
    'Co 86032',
    'CoM 0265',
    'Co 0238',
    'CoC 671',
    'Other',
  ];

  static const List<String> _soilTypes = [
    'Black Cotton',
    'Medium Loam',
    'Light / Sandy',
    'Red Soil',
  ];

  static const List<String> _irrigationTypes = [
    'Drip',
    'Flood / Furrow',
    'Canal',
    'Rainfed',
  ];

  static const List<String> _plantingTypes = [
    'Suru',
    'Adsali',
    'Pre-seasonal',
    'Ratoon (Khodwa)',
  ];

  final _nameController = TextEditingController();
  final _villageController = TextEditingController();
  final _acresController = TextEditingController();

  String _caneVariety = 'Co 86032';
  String _soilType = 'Black Cotton';
  String _irrigationType = 'Drip';
  String _plantingType = 'Suru';
  int _savedReportsCount = 0;
  int _savedChatsCount = 0;
  bool _savingProfile = false;

  @override
  void initState() {
    super.initState();
    _loadFields();
  }

  Future<void> _loadFields() async {
    final user = widget.authService.currentUser;
    if (user != null) {
      _nameController.text = user.fullName;
      _villageController.text = user.village;
      _acresController.text = user.farmAreaAcres.toStringAsFixed(1);
      if (_varieties.contains(user.caneVariety)) {
        _caneVariety = user.caneVariety;
      }
      if (_soilTypes.contains(user.soilType)) {
        _soilType = user.soilType;
      }
      if (_irrigationTypes.contains(user.irrigationType)) {
        _irrigationType = user.irrigationType;
      }
      if (_plantingTypes.contains(user.plantingType)) {
        _plantingType = user.plantingType;
      }
    }

    final reports = await widget.storageService.loadHistory(userId: user?.id);
    final chats = await widget.storageService.loadChatHistory(userId: user?.id);
    await widget.syncService.refreshStatus(userId: user?.id);

    if (!mounted) return;
    setState(() {
      _savedReportsCount = reports.length;
      _savedChatsCount = chats.length;
    });
  }

  Future<void> _saveProfile(AppLocalizations l10n) async {
    setState(() => _savingProfile = true);
    try {
      await widget.authService.updateProfile(
        fullName: _nameController.text,
        village: _villageController.text,
        farmAreaAcres: double.tryParse(_acresController.text.trim()) ?? 1.0,
        soilType: _soilType,
        irrigationType: _irrigationType,
        caneVariety: _caneVariety,
        plantingType: _plantingType,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.profileSavedMessage)),
      );
      await widget.syncService.refreshStatus(
        userId: widget.authService.currentUser?.id,
      );
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  Future<void> _triggerManualSync(AppLocalizations l10n) async {
    final uid = widget.authService.currentUser?.id;
    if (uid == null) return;
    final outcome = await widget.syncService.syncPending(userId: uid);
    if (!mounted) return;

    final message = switch (outcome) {
      SyncOutcome.synced => l10n.syncSuccessMessage,
      SyncOutcome.nothingPending => l10n.syncAllUpToDate,
      SyncOutcome.offline => l10n.syncOfflineMessage,
      SyncOutcome.noEndpointConfigured => l10n.syncSavedLocallyOnlyMessage,
      SyncOutcome.failed => l10n.syncFailedMessage,
    };
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _confirmLogout(AppLocalizations l10n) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.logoutLabel),
        content: Text(l10n.logoutConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancelLabel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.dangerRed),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.logoutLabel),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await widget.authService.logout();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _villageController.dispose();
    _acresController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final user = widget.authService.currentUser;
    final acresValue =
        double.tryParse(_acresController.text.trim()) ??
        (user?.farmAreaAcres ?? 1.0);
    final gunthaValue = (acresValue * 40).round();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileTitle),
        actions: [
          AppBarControls(preferences: widget.preferences),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadFields,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            if (user != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: scheme.primary.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        'assets/images/app_icon.png',
                        width: 58,
                        height: 58,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.fullName,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user.identifier,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${user.village.isEmpty ? l10n.homeFarmerFallback : user.village} • ${user.farmAreaAcres.toStringAsFixed(1)} ${l10n.plotUnitAcre} (${user.farmAreaGuntha} ${l10n.plotUnitGuntha})',
                            style: TextStyle(
                              color: scheme.secondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            _buildFarmerAndLandCard(l10n, scheme, gunthaValue),
            const SizedBox(height: 16),
            _buildDataStorageCard(l10n, scheme),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.dangerRed,
                side: const BorderSide(color: AppTheme.dangerRed),
              ),
              onPressed: () => _confirmLogout(l10n),
              icon: const Icon(Icons.logout_rounded),
              label: Text(l10n.logoutLabel),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFarmerAndLandCard(
    AppLocalizations l10n,
    ColorScheme scheme,
    int gunthaValue,
  ) {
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
              Icon(Icons.agriculture_rounded, color: scheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.farmerLandDetailsTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: l10n.authFullNameLabel,
              prefixIcon: const Icon(Icons.person_outline_rounded),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _villageController,
                  decoration: InputDecoration(
                    labelText: l10n.authVillageLabel,
                    prefixIcon: const Icon(Icons.location_on_outlined),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _acresController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l10n.authFarmAcresLabel,
                    helperText: '$gunthaValue ${l10n.plotUnitGuntha}',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _caneVariety,
            decoration: InputDecoration(
              labelText: l10n.landVarietyLabel,
              prefixIcon: const Icon(Icons.grass_rounded),
            ),
            items: _varieties
                .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _caneVariety = v);
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _soilType,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.landSoilLabel),
                  items: _soilTypes
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _soilType = v);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _irrigationType,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.landIrrigationLabel,
                  ),
                  items: _irrigationTypes
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _irrigationType = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _plantingType,
            decoration: InputDecoration(
              labelText: l10n.landPlantingStageLabel,
              prefixIcon: const Icon(Icons.spa_outlined),
            ),
            items: _plantingTypes
                .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _plantingType = v);
            },
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _savingProfile ? null : () => _saveProfile(l10n),
              icon: const Icon(Icons.save_rounded),
              label: Text(l10n.saveProfileButton),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataStorageCard(AppLocalizations l10n, ColorScheme scheme) {
    return ValueListenableBuilder<SyncSnapshot>(
      valueListenable: widget.syncService.syncState,
      builder: (context, snap, _) {
        final statusColor = snap.isOnline
            ? scheme.primary
            : AppTheme.warningAmber;
        final lastSyncText = snap.lastSyncAt != null
            ? DateFormat('dd MMM, hh:mm a').format(snap.lastSyncAt!)
            : l10n.syncNeverLabel;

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
                  Icon(Icons.shield_outlined, color: scheme.secondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.dataStorageTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: statusColor),
                    ),
                    child: Text(
                      snap.isOnline ? l10n.onlineLabel : l10n.offlineLabel,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                l10n.dataStorageDescription,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 14.5,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatBox(
                      label: l10n.tabReports,
                      value: '$_savedReportsCount',
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatBox(
                      label: l10n.tabChat,
                      value: '$_savedChatsCount',
                      color: scheme.secondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatBox(
                      label: l10n.dataPendingLabel,
                      value: '${snap.pendingCount}',
                      color: AppTheme.warningAmber,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                l10n.syncLastTimeLabel(lastSyncText),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: snap.isSyncing
                      ? null
                      : () => _triggerManualSync(l10n),
                  icon: snap.isSyncing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.sync_rounded),
                  label: Text(l10n.syncNowButton),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}
