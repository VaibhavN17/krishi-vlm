import 'package:flutter/material.dart';
import '../controllers/app_preferences_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/diagnosis_result.dart';
import '../services/advisory_service.dart';
import '../services/chat_service.dart';
import '../services/classifier_service.dart';
import '../services/storage_service.dart';
import '../services/voice_service.dart';
import 'chat_screen.dart';
import 'history_screen.dart';
import 'scan_screen.dart';

/// Top-level 3-tab navigation shell: Scan, Reports, and Agri-Chat.
class HomeShell extends StatefulWidget {
  final AppPreferencesController preferences;

  const HomeShell({
    super.key,
    required this.preferences,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final ClassifierService _classifierService = ClassifierService();
  final AdvisoryService _advisoryService = AdvisoryService();
  final StorageService _storageService = StorageService();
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
      storageService: _storageService,
    );
    _advisoryService.ensureLoaded(
      languageCode: widget.preferences.languageCode,
    );
    _classifierService.initialize();
  }

  void _handleDiagnosisSaved(DiagnosisResult _) {
    setState(() => _historyRefreshSignal++);
  }

  void _handleAskAssistant(DiagnosisResult diagnosis) {
    setState(() {
      _chatAttachedDiagnosis = diagnosis;
      _currentIndex = 2;
    });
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
          ScanScreen(
            preferences: widget.preferences,
            classifierService: _classifierService,
            advisoryService: _advisoryService,
            storageService: _storageService,
            chatService: _chatService,
            voiceService: _voiceService,
            isActive: _currentIndex == 0,
            onDiagnosisSaved: _handleDiagnosisSaved,
            onAskAssistant: _handleAskAssistant,
          ),
          HistoryScreen(
            preferences: widget.preferences,
            classifierService: _classifierService,
            advisoryService: _advisoryService,
            storageService: _storageService,
            chatService: _chatService,
            voiceService: _voiceService,
            refreshSignal: _historyRefreshSignal,
            onAskAssistant: _handleAskAssistant,
          ),
          ChatScreen(
            preferences: widget.preferences,
            advisoryService: _advisoryService,
            storageService: _storageService,
            chatService: _chatService,
            voiceService: _voiceService,
            initialAttachedDiagnosis: _chatAttachedDiagnosis,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
            if (index == 1) {
              _historyRefreshSignal++;
            }
          });
        },
        items: [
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
        ],
      ),
    );
  }
}
