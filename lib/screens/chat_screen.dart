import 'package:flutter/material.dart';
import '../controllers/app_preferences_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/chat_message.dart';
import '../models/diagnosis_result.dart';
import '../services/advisory_service.dart';
import '../services/chat_service.dart';
import '../services/storage_service.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bar_controls.dart';

/// Hybrid sugarcane agronomist assistant with TTS message playback,
/// trilingual Mic STT input, attached scan banner, and Gemini API key settings.
class ChatScreen extends StatefulWidget {
  final AppPreferencesController preferences;
  final AdvisoryService advisoryService;
  final StorageService storageService;
  final ChatService chatService;
  final VoiceService voiceService;
  final DiagnosisResult? initialAttachedDiagnosis;

  const ChatScreen({
    super.key,
    required this.preferences,
    required this.advisoryService,
    required this.storageService,
    required this.chatService,
    required this.voiceService,
    this.initialAttachedDiagnosis,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<ChatMessage> _messages = [];
  DiagnosisResult? _attachedDiagnosis;
  bool _hasApiKey = false;
  bool _lastReplyOffline = false;
  bool _isSending = false;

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
    final savedKey = await widget.storageService.getGeminiApiKey();
    final history = await widget.storageService.loadChatHistory();

    if (!mounted) return;
    setState(() {
      _hasApiKey = savedKey != null && savedKey.isNotEmpty;
      _messages = history;
    });
    _scrollToBottom();
  }

  Future<void> _sendMessage([String? preset]) async {
    if (widget.voiceService.isListening.value) {
      await widget.voiceService.stopListening();
    }

    final text = (preset ?? _inputController.text).trim();
    if (text.isEmpty || _isSending) return;

    if (preset == null) {
      _inputController.clear();
    }

    final userMsg = ChatMessage(
      id: '${DateTime.now().microsecondsSinceEpoch}_usr',
      role: ChatRole.user,
      text: text,
      timestamp: DateTime.now(),
      attachedDiagnosisId: _attachedDiagnosis?.id,
      attachedDiagnosisLabel: _attachedDiagnosis?.predictedClass,
    );

    setState(() {
      _messages.add(userMsg);
      _isSending = true;
    });
    _scrollToBottom();

    final reply = await widget.chatService.sendMessage(
      userMessage: text,
      history: _messages.sublist(0, _messages.length - 1),
      diagnosisContext: _attachedDiagnosis,
      languageCode: widget.preferences.languageCode,
    );

    if (!mounted) return;
    setState(() {
      _messages.add(reply);
      _isSending = false;
      _lastReplyOffline = reply.source == ChatSource.offline;
    });
    await widget.storageService.saveChatHistory(_messages);
    _scrollToBottom();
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

  Future<void> _openSettingsDialog(AppLocalizations l10n) async {
    final existingKey = await widget.storageService.getGeminiApiKey() ?? '';
    final keyController = TextEditingController(text: existingKey);
    var selectedLang = widget.preferences.languageCode;
    var obscureKey = true;

    if (!mounted) return;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        final scheme = Theme.of(dialogCtx).colorScheme;
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: scheme.surface,
              title: Text(l10n.settingsDialogTitle),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.geminiKeyLabel,
                      style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: keyController,
                      obscureText: obscureKey,
                      decoration: InputDecoration(
                        hintText: l10n.geminiKeyHint,
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscureKey
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () =>
                              setDialogState(() => obscureKey = !obscureKey),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.geminiKeyHelp,
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.preferredLanguageLabel,
                      style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: selectedLang,
                      items: [
                        DropdownMenuItem(
                          value: 'mr',
                          child: Text(l10n.languageMarathi),
                        ),
                        DropdownMenuItem(
                          value: 'hi',
                          child: Text(l10n.languageHindi),
                        ),
                        DropdownMenuItem(
                          value: 'en',
                          child: Text(l10n.languageEnglish),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setDialogState(() => selectedLang = v);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(false),
                  child: Text(l10n.cancelLabel),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(true),
                  child: Text(l10n.saveLabel),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved == true) {
      final newKey = keyController.text.trim();
      await widget.storageService.setGeminiApiKey(newKey);
      await widget.preferences.setLanguage(selectedLang);
      if (!mounted) return;
      setState(() {
        _hasApiKey = newKey.isNotEmpty;
        _lastReplyOffline = !_hasApiKey;
      });
    }
    keyController.dispose();
  }

  Future<void> _clearConversation() async {
    await widget.voiceService.stopSpeaking();
    await widget.storageService.clearChatHistory();
    if (!mounted) return;
    setState(() => _messages = []);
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
    final isOnlineActive = _hasApiKey && !_lastReplyOffline;

    final quickQuestions = [
      l10n.quickQ1,
      l10n.quickQ2,
      l10n.quickQ3,
      l10n.quickQ4,
      l10n.quickQ5,
      l10n.quickQ6,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.chatTitle),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: isOnlineActive
                  ? scheme.primary.withValues(alpha: 0.16)
                  : scheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isOnlineActive
                    ? scheme.primary
                    : Theme.of(context).dividerColor,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isOnlineActive ? scheme.primary : scheme.secondary,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  isOnlineActive ? l10n.onlineLabel : l10n.offlineLabel,
                  style: TextStyle(
                    color: isOnlineActive ? scheme.primary : scheme.secondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          AppBarControls(preferences: widget.preferences),
          if (_messages.isNotEmpty)
            IconButton(
              tooltip: l10n.clearChatTooltip,
              onPressed: _clearConversation,
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
          IconButton(
            tooltip: l10n.settingsTooltip,
            onPressed: () => _openSettingsDialog(l10n),
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_attachedDiagnosis != null) _buildAttachedBanner(l10n),
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              scrollDirection: Axis.horizontal,
              itemCount: quickQuestions.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final q = quickQuestions[index];
                return ActionChip(
                  label: Text(q, style: const TextStyle(fontSize: 13)),
                  onPressed: _isSending ? null : () => _sendMessage(q),
                );
              },
            ),
          ),
          Expanded(
            child: _messages.isEmpty
                ? _buildEmptyChatPrompt(l10n, scheme)
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                    itemCount: _messages.length + (_isSending ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _messages.length) {
                        return _buildTypingIndicator(l10n, scheme);
                      }
                      return _buildMessageBubble(_messages[index], l10n);
                    },
                  ),
          ),
          _buildComposer(l10n, scheme),
        ],
      ),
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

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 4, 14, 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Icon(
            AppTheme.diseaseIcon(diag.predictedClass),
            color: accent,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.attachedScanPrefix(diag.predictedClass, pct),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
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

  Widget _buildEmptyChatPrompt(AppLocalizations l10n, ColorScheme scheme) {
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
                Icons.support_agent_rounded,
                size: 40,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.emptyChatTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              _hasApiKey ? l10n.emptyChatWithKey : l10n.emptyChatNoKey,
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

  Widget _buildMessageBubble(ChatMessage msg, AppLocalizations l10n) {
    final isUser = msg.isUser;
    final scheme = Theme.of(context).colorScheme;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.85,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: isUser
              ? scheme.primary.withValues(alpha: 0.18)
              : scheme.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
          border: Border.all(
            color: isUser
                ? scheme.primary.withValues(alpha: 0.5)
                : Theme.of(context).dividerColor,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isUser)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      msg.source == ChatSource.gemini
                          ? l10n.geminiSourceLabel
                          : l10n.offlineSourceLabel,
                      style: TextStyle(
                        color: msg.source == ChatSource.gemini
                            ? scheme.primary
                            : scheme.secondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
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
            if (!isUser) const SizedBox(height: 6),
            SelectableText(
              msg.text,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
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
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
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
              children: [
                GestureDetector(
                  onTap: _isSending ? null : () => _toggleMic(l10n),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: listening
                          ? AppTheme.dangerRed
                          : scheme.secondary.withValues(alpha: 0.16),
                      border: Border.all(
                        color: listening
                            ? AppTheme.dangerRed
                            : scheme.secondary,
                        width: 1.8,
                      ),
                    ),
                    child: Icon(
                      listening ? Icons.mic_rounded : Icons.mic_none_rounded,
                      color: listening ? Colors.white : scheme.secondary,
                      size: 26,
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
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                    padding: const EdgeInsets.all(14),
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
