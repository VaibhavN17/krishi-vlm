/// Role of a message in the agronomist chat timeline.
enum ChatRole { user, assistant }

/// Backend source used to produce an assistant reply.
enum ChatSource { gemini, offline }

/// Single message in the sugarcane agronomist assistant conversation.
class ChatMessage {
  final String id;
  final ChatRole role;
  final String text;
  final DateTime timestamp;
  final ChatSource? source;
  final String? attachedDiagnosisId;
  final String? attachedDiagnosisLabel;
  final bool isError;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.timestamp,
    this.source,
    this.attachedDiagnosisId,
    this.attachedDiagnosisLabel,
    this.isError = false,
  });

  bool get isUser => role == ChatRole.user;

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final roleName = json['role'] as String? ?? 'user';
    final sourceName = json['source'] as String?;

    return ChatMessage(
      id: json['id'] as String,
      role: ChatRole.values.firstWhere(
        (r) => r.name == roleName,
        orElse: () => ChatRole.user,
      ),
      text: json['text'] as String? ?? '',
      timestamp: DateTime.parse(json['timestamp'] as String),
      source: sourceName == null
          ? null
          : ChatSource.values.firstWhere(
              (s) => s.name == sourceName,
              orElse: () => ChatSource.offline,
            ),
      attachedDiagnosisId: json['attached_diagnosis_id'] as String?,
      attachedDiagnosisLabel: json['attached_diagnosis_label'] as String?,
      isError: json['is_error'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'role': role.name,
      'text': text,
      'timestamp': timestamp.toIso8601String(),
      if (source != null) 'source': source!.name,
      if (attachedDiagnosisId != null)
        'attached_diagnosis_id': attachedDiagnosisId,
      if (attachedDiagnosisLabel != null)
        'attached_diagnosis_label': attachedDiagnosisLabel,
      'is_error': isError,
    };
  }
}
