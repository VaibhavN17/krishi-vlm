/// Role of a message in the agronomist chat timeline.
enum ChatRole { user, assistant }

/// Backend source used to produce an assistant reply.
enum ChatSource { gemini, offline }

/// Single message in the sugarcane agronomist assistant conversation.
class ChatMessage {
  final String id;
  final String? userId;
  final ChatRole role;
  final String text;
  final DateTime timestamp;
  final ChatSource? source;
  final String? attachedDiagnosisId;
  final String? attachedDiagnosisLabel;
  final String? imagePath;
  final bool isError;
  final String syncStatus; // 'pending' | 'synced'
  final DateTime? syncedAt;

  const ChatMessage({
    required this.id,
    this.userId,
    required this.role,
    required this.text,
    required this.timestamp,
    this.source,
    this.attachedDiagnosisId,
    this.attachedDiagnosisLabel,
    this.imagePath,
    this.isError = false,
    this.syncStatus = 'pending',
    this.syncedAt,
  });

  bool get isUser => role == ChatRole.user;
  bool get isSynced => syncStatus == 'synced';
  bool get hasImage => imagePath != null && imagePath!.isNotEmpty;

  ChatMessage copyWith({
    String? id,
    String? userId,
    ChatRole? role,
    String? text,
    DateTime? timestamp,
    ChatSource? source,
    String? attachedDiagnosisId,
    String? attachedDiagnosisLabel,
    String? imagePath,
    bool? isError,
    String? syncStatus,
    DateTime? syncedAt,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      source: source ?? this.source,
      attachedDiagnosisId: attachedDiagnosisId ?? this.attachedDiagnosisId,
      attachedDiagnosisLabel:
          attachedDiagnosisLabel ?? this.attachedDiagnosisLabel,
      imagePath: imagePath ?? this.imagePath,
      isError: isError ?? this.isError,
      syncStatus: syncStatus ?? this.syncStatus,
      syncedAt: syncedAt ?? this.syncedAt,
    );
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final roleName = json['role'] as String? ?? 'user';
    final sourceName = json['source'] as String?;

    return ChatMessage(
      id: json['id'] as String,
      userId: json['user_id'] as String?,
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
      imagePath: json['image_path'] as String?,
      isError: json['is_error'] as bool? ?? false,
      syncStatus: json['sync_status'] as String? ?? 'pending',
      syncedAt: json['synced_at'] != null
          ? DateTime.tryParse(json['synced_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (userId != null) 'user_id': userId,
      'role': role.name,
      'text': text,
      'timestamp': timestamp.toIso8601String(),
      if (source != null) 'source': source!.name,
      if (attachedDiagnosisId != null)
        'attached_diagnosis_id': attachedDiagnosisId,
      if (attachedDiagnosisLabel != null)
        'attached_diagnosis_label': attachedDiagnosisLabel,
      if (imagePath != null) 'image_path': imagePath,
      'is_error': isError,
      'sync_status': syncStatus,
      if (syncedAt != null) 'synced_at': syncedAt!.toIso8601String(),
    };
  }

  Map<String, dynamic> toRemoteJson() {
    return {
      'id': id,
      'user_id': userId ?? 'guest',
      'role': role.name,
      'text': text,
      'timestamp': timestamp.toIso8601String(),
      if (source != null) 'source': source!.name,
      if (attachedDiagnosisId != null)
        'attached_diagnosis_id': attachedDiagnosisId,
      if (attachedDiagnosisLabel != null)
        'attached_diagnosis_label': attachedDiagnosisLabel,
      if (imagePath != null) 'image_path': imagePath,
    };
  }
}
