import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import '../controllers/app_preferences_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/chat_message.dart';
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

/// Optimized Agri-Chat interface with clearly separated Farmer vs Agri-Doctor
/// message cards, in-chat camera/gallery leaf scanning, voice STT/TTS,
/// full conversation/land context, and local-first DB sync (no admin settings in UI).
class ChatScreen extends StatefulWidget {
  final AppPreferencesController preferences;
  final AdvisoryService advisoryService;
  final StorageService storageService;
  final ChatService chatService;
  final VoiceService voiceService;
  final ClassifierService? classifierService;
  final RemoteSyncService? syncService;
  final UserAccount? farmerProfile;
  final String? userId;
  final DiagnosisResult? initialAttachedDiagnosis;
  final ValueChanged<DiagnosisResult>? onDiagnosisSaved;

  const ChatScreen({
    super.key,
    required this.preferences,
    required this.advisoryService,
    required this.storageService,
    required this.chatService,
    required this.voiceService,
    this.classifierService,
    this.syncService,
    this.farmerProfile,
    this.userId,
    this.initialAttachedDiagnosis,
    this.onDiagnosisSaved,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();

  List<ChatMessage> _messages = [];
  List<DiagnosisResult> _recentReports = [];
  DiagnosisResult? _attachedDiagnosis;
  bool _isSending = false;
  bool _isScanningPhoto = false;

  @override
  void initState() {
    super.initState();
    _attachedDiagnosis = widget.initialAttachedDiagnosis;
    _initStateAsync();
  }

  @override
  void didUpdateWidget(covariant ChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialAttachedDiagnosis != null &&
        widget.initialAttachedDiagnosis?.id !=
            oldWidget.initialAttachedDiagnosis?.id) {
      setState(() {
        _attachedDiagnosis = widget.initialAttachedDiagnosis;
      });
    }
  }

  Future<void> _initStateAsync() async {
    await widget.advisoryService.ensureLoaded(
      languageCode: widget.preferences.languageCode,
    );
    final history = await widget.storageService.loadChatHistory(
      userId: widget.userId,
    );
    final reports = await widget.storageService.loadHistory(
      userId: widget.userId,
    );
    await widget.syncService?.refreshStatus(userId: widget.userId);

    if (!mounted) return;
    setState(() {
      _messages = history;
      _recentReports = reports;
    });
    _scrollToBottom();
  }

  Future<void> _sendMessage({
    String? preset,
    String? imagePath,
    DiagnosisResult? overrideDiagnosis,
  }) async {
    if (widget.voiceService.isListening.value) {
      await widget.voiceService.stopListening();
    }

    final text = (preset ?? _inputController.text).trim();
    if ((text.isEmpty && imagePath == null) || _isSending) return;

    if (preset == null) {
      _inputController.clear();
    }

    final effectiveDiag = overrideDiagnosis ?? _attachedDiagnosis;
    final userMsg = ChatMessage(
      id: '${DateTime.now().microsecondsSinceEpoch}_usr',
      userId: widget.userId,
      role: ChatRole.user,
      text: text,
      timestamp: DateTime.now(),
      attachedDiagnosisId: effectiveDiag?.id,
      attachedDiagnosisLabel: effectiveDiag?.predictedClass,
      imagePath: imagePath,
      syncStatus: 'pending',
    );

    final historySnapshot = List<ChatMessage>.from(_messages);

    setState(() {
      _messages.add(userMsg);
      _isSending = true;
    });
    _scrollToBottom();

    // 1. Store user message locally FIRST before network call.
    await widget.storageService.saveChatMessage(
      userMsg,
      userId: widget.userId,
    );

    final reply = await widget.chatService.sendMessage(
      userMessage: text,
      history: historySnapshot,
      diagnosisContext: effectiveDiag,
      recentReports: _recentReports,
      farmerProfile: widget.farmerProfile,
      imagePath: imagePath,
      userId: widget.userId,
      languageCode: widget.preferences.languageCode,
    );

    // 2. Store agent answer locally FIRST.
    await widget.storageService.saveChatMessage(
      reply,
      userId: widget.userId,
    );

    if (!mounted) return;
    setState(() {
      _messages.add(reply);
      _isSending = false;
    });
    _scrollToBottom();

    // 3. Sync pending records to remote DB if Internet access is available.
    if (widget.syncService != null) {
      await widget.syncService!.syncPending(userId: widget.userId);
      final refreshed = await widget.storageService.loadChatHistory(
        userId: widget.userId,
      );
      if (mounted && refreshed.isNotEmpty) {
        setState(() => _messages = refreshed);
      }
    }
  }

  Future<void> _showPhotoAttachOptions(AppLocalizations l10n) async {
    if (_isSending || _isScanningPhoto) return;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListTile(
                  leading: Icon(
                    Icons.camera_alt_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(l10n.chatScanCameraOption),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    _pickAndAnalyzePhoto(ImageSource.camera, l10n);
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.photo_library_rounded,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  title: Text(l10n.chatAddGalleryOption),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    _pickAndAnalyzePhoto(ImageSource.gallery, l10n);
                  },
                ),
                if (_recentReports.isNotEmpty)
                  ListTile(
                    leading: const Icon(
                      Icons.history_rounded,
                      color: AppTheme.warningAmber,
                    ),
                    title: Text(l10n.chatAttachSavedReportOption),
                    onTap: () {
                      Navigator.of(sheetCtx).pop();
                      _showSavedReportPicker(l10n);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showSavedReportPicker(AppLocalizations l10n) async {
    final reports = await widget.storageService.loadHistory(
      userId: widget.userId,
    );
    if (!mounted || reports.isEmpty) return;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: ListView.separated(
            shrinkWrap: true,
            padding: const EdgeInsets.all(16),
            itemCount: reports.length > 8 ? 8 : reports.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, idx) {
              final r = reports[idx];
              final pct = (r.confidence * 100).toStringAsFixed(1);
              final advisory = widget.advisoryService.getAdvisory(
                r.predictedClass,
                languageCode: widget.preferences.languageCode,
              );
              return ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Theme.of(context).dividerColor),
                ),
                leading: Icon(
                  AppTheme.diseaseIcon(r.predictedClass),
                  color: AppTheme.diseaseColor(
                    r.predictedClass,
                    brightness: Theme.of(context).brightness,
                  ),
                ),
                title: Text(advisory?.displayName ?? r.predictedClass),
                subtitle: Text('$pct%'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  setState(() => _attachedDiagnosis = r);
                },
              );
            },
          ),
        );
      },
    );
  }

  Future<String> _persistChatScanImage(String sourcePath) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final scansDir = Directory('${docsDir.path}${Platform.pathSeparator}scans');
    if (!await scansDir.exists()) {
      await scansDir.create(recursive: true);
    }
    final filename = 'chat_leaf_${DateTime.now().microsecondsSinceEpoch}.jpg';
    final destPath = '${scansDir.path}${Platform.pathSeparator}$filename';
    await File(sourcePath).copy(destPath);
    return destPath;
  }

  Future<void> _pickAndAnalyzePhoto(
    ImageSource source,
    AppLocalizations l10n,
  ) async {
    setState(() => _isScanningPhoto = true);
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 92,
      );
      if (picked == null) return;

      final savedPath = await _persistChatScanImage(picked.path);
      DiagnosisResult? diagnosis;

      if (widget.classifierService != null) {
        final raw = await widget.classifierService!.classifyImageFile(
          savedPath,
        );
        diagnosis = raw.copyWith(userId: widget.userId);
        if (diagnosis.confidence >= DiagnosisResult.confidenceThreshold) {
          await widget.storageService.saveDiagnosis(
            diagnosis,
            userId: widget.userId,
          );
          widget.onDiagnosisSaved?.call(diagnosis);
          final updatedReports = await widget.storageService.loadHistory(
            userId: widget.userId,
          );
          if (mounted) {
            setState(() => _recentReports = updatedReports);
          }
        }
      }

      if (!mounted) return;
      if (diagnosis != null) {
        setState(() => _attachedDiagnosis = diagnosis);
      }

      final typedText = _inputController.text.trim();
      final prompt = typedText.isNotEmpty
          ? typedText
          : l10n.chatAnalyzePhotoPrompt;
      if (typedText.isNotEmpty) {
        _inputController.clear();
      }

      await _sendMessage(
        preset: prompt,
        imagePath: savedPath,
        overrideDiagnosis: diagnosis,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.chatPhotoError}: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isScanningPhoto = false);
      }
    }
  }

  Future<void> _toggleMic(AppLocalizations l10n) async {
    if (widget.voiceService.isListening.value) {
      await widget.voiceService.stopListening();
      return;
    }

    await widget.voiceService.startListening(
      languageCode: widget.preferences.languageCode,
      onResult: (words) {
        if (!mounted) return;
        _inputController.value = TextEditingValue(
          text: words,
          selection: TextSelection.collapsed(offset: words.length),
        );
      },
      onUnavailable: () {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.micUnavailable)),
        );
      },
    );
  }

  Future<void> _toggleSpeakMessage(ChatMessage msg) async {
    final isThisSpeaking =
        widget.voiceService.isSpeaking.value &&
        widget.voiceService.activeSpeakingId.value == msg.id;

    if (isThisSpeaking) {
      await widget.voiceService.stopSpeaking();
      return;
    }

    await widget.voiceService.speak(
      msg.text,
      languageCode: widget.preferences.languageCode,
      utteranceId: msg.id,
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _clearConversation() async {
    await widget.voiceService.stopSpeaking();
    await widget.storageService.clearChatHistory(userId: widget.userId);
    await widget.syncService?.refreshStatus(userId: widget.userId);
    if (!mounted) return;
    setState(() => _messages = []);
  }

  void _openDiagnosisById(String? diagnosisId) {
    if (diagnosisId == null || widget.classifierService == null) return;
    DiagnosisResult? match;
    if (_attachedDiagnosis?.id == diagnosisId) {
      match = _attachedDiagnosis;
    } else {
      for (final r in _recentReports) {
        if (r.id == diagnosisId) {
          match = r;
          break;
        }
      }
    }
    if (match == null) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReportDetailScreen(
          result: match!,
          preferences: widget.preferences,
          classifierService: widget.classifierService!,
          advisoryService: widget.advisoryService,
          storageService: widget.storageService,
          chatService: widget.chatService,
          voiceService: widget.voiceService,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Flexible(
              child: Text(
                l10n.chatTitle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            _buildOnlineBadge(l10n, scheme),
          ],
        ),
        actions: [
          AppBarControls(preferences: widget.preferences),
          if (_messages.isNotEmpty)
            IconButton(
              tooltip: l10n.clearChatTooltip,
              onPressed: _clearConversation,
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: Column(
        children: [
          if (_attachedDiagnosis != null) _buildAttachedBanner(l10n),
          if (_isScanningPhoto)
            LinearProgressIndicator(color: scheme.primary, minHeight: 3),
          Expanded(
            child: _messages.isEmpty
                ? _buildEmptyChatView(l10n, scheme)
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
                    itemCount: _messages.length + (_isSending ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _messages.length) {
                        return _buildTypingIndicator(l10n, scheme);
                      }
                      final msg = _messages[index];
                      return msg.isUser
                          ? _buildUserBubble(msg, l10n, scheme)
                          : _buildAgentBubble(msg, l10n, scheme);
                    },
                  ),
          ),
          _buildComposer(l10n, scheme),
        ],
      ),
    );
  }

  Widget _buildOnlineBadge(AppLocalizations l10n, ColorScheme scheme) {
    if (widget.syncService == null) {
      return const SizedBox.shrink();
    }
    return ValueListenableBuilder<SyncSnapshot>(
      valueListenable: widget.syncService!.syncState,
      builder: (context, snap, _) {
        final color = snap.isOnline ? scheme.primary : AppTheme.warningAmber;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.65)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              ),
              const SizedBox(width: 4),
              Text(
                snap.isOnline ? l10n.onlineLabel : l10n.offlineLabel,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAttachedBanner(AppLocalizations l10n) {
    final diag = _attachedDiagnosis!;
    final brightness = Theme.of(context).brightness;
    final accent = AppTheme.diseaseColor(
      diag.predictedClass,
      isUncertain: diag.isUncertain,
      brightness: brightness,
    );
    final pct = (diag.confidence * 100).toStringAsFixed(1);
    final file = File(diag.imagePath);

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 6, 14, 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          if (file.existsSync()) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(file, width: 34, height: 34, fit: BoxFit.cover),
            ),
            const SizedBox(width: 10),
          ] else ...[
            Icon(AppTheme.diseaseIcon(diag.predictedClass), color: accent, size: 20),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              l10n.attachedScanPrefix(diag.predictedClass, pct),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: l10n.detachScanTooltip,
            onPressed: () => setState(() => _attachedDiagnosis = null),
            icon: Icon(
              Icons.close_rounded,
              size: 18,
              color: Theme.of(context).hintColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyChatView(AppLocalizations l10n, ColorScheme scheme) {
    final suggestions = [
      l10n.quickQ1,
      l10n.quickQ2,
      l10n.quickQ3,
      l10n.quickQ4,
      l10n.quickQ5,
      l10n.quickQ6,
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    'assets/images/app_icon.png',
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.emptyChatTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.chatEmptySubtitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).hintColor,
                    fontSize: 14.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              l10n.chatSuggestedQuestionsTitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suggestions
                .map(
                  (q) => ActionChip(
                    label: Text(q, style: const TextStyle(fontSize: 13.5)),
                    onPressed: _isSending
                        ? null
                        : () => _sendMessage(preset: q),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  /// Right-aligned farmer chat bubble, visually distinct from the agent card.
  Widget _buildUserBubble(
    ChatMessage msg,
    AppLocalizations l10n,
    ColorScheme scheme,
  ) {
    final imageFile = msg.hasImage ? File(msg.imagePath!) : null;
    final timeStr = DateFormat('hh:mm a').format(msg.timestamp);
    final farmerName = widget.farmerProfile?.fullName ?? l10n.chatSenderYou;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 42),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 4, bottom: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  farmerName,
                  style: TextStyle(
                    color: scheme.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 6),
                CircleAvatar(
                  radius: 10,
                  backgroundColor: scheme.primary.withValues(alpha: 0.2),
                  child: Icon(
                    Icons.person_rounded,
                    size: 13,
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.16),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(4),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
              border: Border.all(
                color: scheme.primary.withValues(alpha: 0.55),
                width: 1.2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (imageFile != null && imageFile.existsSync()) ...[
                  GestureDetector(
                    onTap: () => _openDiagnosisById(msg.attachedDiagnosisId),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        imageFile,
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                if (msg.attachedDiagnosisLabel != null) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      msg.attachedDiagnosisLabel!,
                      style: TextStyle(
                        color: scheme.primary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
                if (msg.text.isNotEmpty)
                  SelectableText(
                    msg.text,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: 16.5,
                    ),
                  ),
                const SizedBox(height: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      timeStr,
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      msg.isSynced
                          ? Icons.cloud_done_outlined
                          : Icons.cloud_upload_outlined,
                      size: 13,
                      color: msg.isSynced
                          ? scheme.primary
                          : Theme.of(context).hintColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      msg.isSynced
                          ? l10n.chatStatusSynced
                          : l10n.chatStatusSavedLocally,
                      style: TextStyle(
                        fontSize: 11,
                        color: msg.isSynced
                            ? scheme.primary
                            : Theme.of(context).hintColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Left-aligned Agri-Doctor answer card with distinct avatar, badge, and formatted text.
  Widget _buildAgentBubble(
    ChatMessage msg,
    AppLocalizations l10n,
    ColorScheme scheme,
  ) {
    final isOfflineNotice = msg.source == ChatSource.offline || msg.isError;
    final headerColor = isOfflineNotice
        ? AppTheme.warningAmber
        : scheme.secondary;
    final timeStr = DateFormat('hh:mm a').format(msg.timestamp);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16, right: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 11,
                  backgroundColor: headerColor.withValues(alpha: 0.18),
                  child: Icon(
                    isOfflineNotice
                        ? Icons.wifi_off_rounded
                        : Icons.support_agent_rounded,
                    size: 14,
                    color: headerColor,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  l10n.chatSenderAgent,
                  style: TextStyle(
                    color: headerColor,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: headerColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isOfflineNotice
                        ? l10n.offlineLabel
                        : l10n.geminiSourceLabel,
                    style: TextStyle(
                      color: headerColor,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            decoration: BoxDecoration(
              color: isOfflineNotice
                  ? AppTheme.warningAmber.withValues(alpha: 0.08)
                  : scheme.surface,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
              border: Border.all(
                color: isOfflineNotice
                    ? AppTheme.warningAmber.withValues(alpha: 0.5)
                    : Theme.of(context).dividerColor,
                width: 1.2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FormattedAgentText(
                  text: msg.text,
                  baseStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 16.5,
                    height: 1.48,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      timeStr,
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      msg.isSynced
                          ? Icons.cloud_done_outlined
                          : Icons.cloud_upload_outlined,
                      size: 13,
                      color: msg.isSynced
                          ? scheme.primary
                          : Theme.of(context).hintColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      msg.isSynced
                          ? l10n.chatStatusSynced
                          : l10n.chatStatusSavedLocally,
                      style: TextStyle(
                        fontSize: 11,
                        color: msg.isSynced
                            ? scheme.primary
                            : Theme.of(context).hintColor,
                      ),
                    ),
                    const Spacer(),
                    ValueListenableBuilder<String?>(
                      valueListenable: widget.voiceService.activeSpeakingId,
                      builder: (context, activeId, _) {
                        return ValueListenableBuilder<bool>(
                          valueListenable: widget.voiceService.isSpeaking,
                          builder: (context, speaking, _) {
                            final playing = speaking && activeId == msg.id;
                            return IconButton(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              tooltip: playing
                                  ? l10n.stopSpeakingTooltip
                                  : l10n.listenMessageTooltip,
                              onPressed: () => _toggleSpeakMessage(msg),
                              icon: Icon(
                                playing
                                    ? Icons.stop_circle_rounded
                                    : Icons.volume_up_rounded,
                                size: 22,
                                color: playing
                                    ? AppTheme.dangerRed
                                    : scheme.secondary,
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator(AppLocalizations l10n, ColorScheme scheme) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: scheme.secondary,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              l10n.thinkingLabel,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComposer(AppLocalizations l10n, ColorScheme scheme) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
        decoration: BoxDecoration(
          color: scheme.surface,
          border: Border(
            top: BorderSide(color: Theme.of(context).dividerColor),
          ),
        ),
        child: ValueListenableBuilder<bool>(
          valueListenable: widget.voiceService.isListening,
          builder: (context, listening, _) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: l10n.chatAttachPhotoTooltip,
                  onPressed: (_isSending || _isScanningPhoto)
                      ? null
                      : () => _showPhotoAttachOptions(l10n),
                  icon: Icon(
                    Icons.add_a_photo_rounded,
                    color: scheme.primary,
                    size: 24,
                  ),
                ),
                GestureDetector(
                  onTap: _isSending ? null : () => _toggleMic(l10n),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 44,
                    height: 44,
                    margin: const EdgeInsets.only(bottom: 2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: listening
                          ? AppTheme.dangerRed
                          : scheme.secondary.withValues(alpha: 0.16),
                      border: Border.all(
                        color: listening
                            ? AppTheme.dangerRed
                            : scheme.secondary,
                        width: 1.6,
                      ),
                    ),
                    child: Icon(
                      listening ? Icons.mic_rounded : Icons.mic_none_rounded,
                      color: listening ? Colors.white : scheme.secondary,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: listening
                          ? l10n.micListeningHint
                          : l10n.chatInputHint,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide(
                          color: Theme.of(context).dividerColor,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide(
                          color: scheme.primary,
                          width: 1.6,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                    padding: const EdgeInsets.all(12),
                  ),
                  onPressed: _isSending ? null : () => _sendMessage(),
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Renders `**bold**` segments cleanly inside agent answers without showing raw asterisks.
class _FormattedAgentText extends StatelessWidget {
  final String text;
  final TextStyle? baseStyle;

  const _FormattedAgentText({
    required this.text,
    required this.baseStyle,
  });

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    final pattern = RegExp(r'\*\*(.+?)\*\*');
    var lastIndex = 0;

    for (final match in pattern.allMatches(text)) {
      if (match.start > lastIndex) {
        spans.add(TextSpan(text: text.substring(lastIndex, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(1),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      );
      lastIndex = match.end;
    }

    if (lastIndex < text.length) {
      spans.add(TextSpan(text: text.substring(lastIndex)));
    }

    return SelectableText.rich(
      TextSpan(style: baseStyle, children: spans),
    );
  }
}
