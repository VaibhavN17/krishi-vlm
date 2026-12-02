import 'package:flutter/material.dart';
import '../controllers/app_preferences_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/diagnosis_result.dart';
import '../services/advisory_service.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import '../services/classifier_service.dart';
import '../services/remote_sync_service.dart';
import '../services/storage_service.dart';
import '../services/voice_service.dart';
import 'chat_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'scan_screen.dart';

/// Top-level 5-section navigation shell: Home, Scan, Reports, Agri-Chat, and Profile.
class HomeShell extends StatefulWidget {
  final AppPreferencesController preferences;
  final AuthService authService;
  final StorageService storageService;
  final RemoteSyncService syncService;

  const HomeShell({
    super.key,
    required this.preferences,
    required this.authService,
    required this.storageService,
    required this.syncService,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final ClassifierService _classifierService = ClassifierService();
  final AdvisoryService _advisoryService = AdvisoryService();
  final VoiceService _voiceService = VoiceService();
  late final ChatService _chatService;

  int _currentIndex = 0;
  int _historyRefreshSignal = 0;
  DiagnosisResult? _chatAttachedDiagnosis;

  @override
  void initState() {
    super.initState();
    _chatService = ChatService(
      advisoryService: _advisoryService,
      storageService: widget.storageService,
    );
    _advisoryService.ensureLoaded(
      languageCode: widget.preferences.languageCode,
    );
    _classifierService.initialize().catchError((_) {});
    widget.syncService.refreshStatus(
      userId: widget.authService.currentUser?.id,
    );
  }

  void _handleDiagnosisSaved(DiagnosisResult _) {
    setState(() => _historyRefreshSignal++);
    final uid = widget.authService.currentUser?.id;
    widget.syncService.syncPending(userId: uid);
  }

  void _handleAskAssistant(DiagnosisResult diagnosis) {
    setState(() {
      _chatAttachedDiagnosis = diagnosis;
      _currentIndex = 3; // Agri-Chat tab
    });
  }

  void _navigateToTab(int index) {
    setState(() {
      _currentIndex = index;
      if (index == 0 || index == 2) {
        _historyRefreshSignal++;
      }
    });
    if (index == 4) {
      widget.syncService.refreshStatus(
        userId: widget.authService.currentUser?.id,
      );
    }
  }

  @override
  void dispose() {
    _classifierService.dispose();
    _voiceService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(
            preferences: widget.preferences,
            authService: widget.authService,
            classifierService: _classifierService,
            advisoryService: _advisoryService,
            storageService: widget.storageService,
            chatService: _chatService,
            voiceService: _voiceService,
            syncService: widget.syncService,
            refreshSignal: _historyRefreshSignal,
            onNavigateTab: _navigateToTab,
            onAskAssistant: _handleAskAssistant,
          ),
          ScanScreen(
            preferences: widget.preferences,
            classifierService: _classifierService,
            advisoryService: _advisoryService,
            storageService: widget.storageService,
            chatService: _chatService,
            voiceService: _voiceService,
            userId: widget.authService.currentUser?.id,
            isActive: _currentIndex == 1,
            onDiagnosisSaved: _handleDiagnosisSaved,
            onAskAssistant: _handleAskAssistant,
          ),
          HistoryScreen(
            preferences: widget.preferences,
            classifierService: _classifierService,
            advisoryService: _advisoryService,
            storageService: widget.storageService,
            chatService: _chatService,
            voiceService: _voiceService,
            syncService: widget.syncService,
            farmerProfile: widget.authService.currentUser,
            userId: widget.authService.currentUser?.id,
            refreshSignal: _historyRefreshSignal,
            onAskAssistant: _handleAskAssistant,
          ),
          ChatScreen(
            preferences: widget.preferences,
            advisoryService: _advisoryService,
            storageService: widget.storageService,
            chatService: _chatService,
            voiceService: _voiceService,
            classifierService: _classifierService,
            syncService: widget.syncService,
            farmerProfile: widget.authService.currentUser,
            userId: widget.authService.currentUser?.id,
            initialAttachedDiagnosis: _chatAttachedDiagnosis,
            onDiagnosisSaved: _handleDiagnosisSaved,
          ),
          ProfileScreen(
            preferences: widget.preferences,
            authService: widget.authService,
            storageService: widget.storageService,
            syncService: widget.syncService,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _navigateToTab,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_rounded),
            label: l10n.tabHome,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.document_scanner_rounded),
            label: l10n.tabScan,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.history_rounded),
            label: l10n.tabReports,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.support_agent_rounded),
            label: l10n.tabChat,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_rounded),
            label: l10n.tabProfile,
          ),
        ],
      ),
    );
  }
}
