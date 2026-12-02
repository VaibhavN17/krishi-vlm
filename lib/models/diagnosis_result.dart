/// Result produced by on-device sugarcane leaf disease classification.
class DiagnosisResult {
  static const double confidenceThreshold = 0.70;

  final String id;
  final String? userId;
  final String imagePath;
  final String predictedClass;
  final double confidence;
  final String status;
  final Map<String, double> probabilities;
  final DateTime timestamp;
  final List<List<double>>? occlusionHeatmap;
  final String syncStatus; // 'pending' | 'synced'
  final DateTime? syncedAt;

  const DiagnosisResult({
    required this.id,
    this.userId,
    required this.imagePath,
    required this.predictedClass,
    required this.confidence,
    required this.status,
    required this.probabilities,
    required this.timestamp,
    this.occlusionHeatmap,
    this.syncStatus = 'pending',
    this.syncedAt,
  });

  bool get isUncertain => status == 'uncertain';
  bool get isHealthy => !isUncertain && predictedClass == 'Healthy';
  bool get isSynced => syncStatus == 'synced';

  /// Returns class probabilities sorted from highest to lowest.
  List<MapEntry<String, double>> get sortedProbabilities {
    final entries = probabilities.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  DiagnosisResult copyWith({
    String? id,
    String? userId,
    String? imagePath,
    String? predictedClass,
    double? confidence,
    String? status,
    Map<String, double>? probabilities,
    DateTime? timestamp,
    List<List<double>>? occlusionHeatmap,
    String? syncStatus,
    DateTime? syncedAt,
  }) {
    return DiagnosisResult(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      imagePath: imagePath ?? this.imagePath,
      predictedClass: predictedClass ?? this.predictedClass,
      confidence: confidence ?? this.confidence,
      status: status ?? this.status,
      probabilities: probabilities ?? this.probabilities,
      timestamp: timestamp ?? this.timestamp,
      occlusionHeatmap: occlusionHeatmap ?? this.occlusionHeatmap,
      syncStatus: syncStatus ?? this.syncStatus,
      syncedAt: syncedAt ?? this.syncedAt,
    );
  }

  factory DiagnosisResult.fromJson(Map<String, dynamic> json) {
    final rawProbs = json['probabilities'] as Map<String, dynamic>? ?? {};
    final probs = <String, double>{
      for (final entry in rawProbs.entries)
        entry.key: (entry.value as num).toDouble(),
    };

    List<List<double>>? heatmap;
    final rawHeatmap = json['occlusion_heatmap'];
    if (rawHeatmap is List) {
      heatmap = rawHeatmap
          .whereType<List>()
          .map((row) => row.map((v) => (v as num).toDouble()).toList())
          .toList();
    }

    return DiagnosisResult(
      id: json['id'] as String,
      userId: json['user_id'] as String?,
      imagePath: json['image_path'] as String,
      predictedClass: json['predicted_class'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      status: (json['status'] as String?) ?? 'confident',
      probabilities: probs,
      timestamp: DateTime.parse(json['timestamp'] as String),
      occlusionHeatmap: heatmap,
      syncStatus: (json['sync_status'] as String?) ?? 'pending',
      syncedAt: json['synced_at'] != null
          ? DateTime.tryParse(json['synced_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (userId != null) 'user_id': userId,
      'image_path': imagePath,
      'predicted_class': predictedClass,
      'confidence': confidence,
      'status': status,
      'probabilities': probabilities,
      'timestamp': timestamp.toIso8601String(),
      if (occlusionHeatmap != null) 'occlusion_heatmap': occlusionHeatmap,
      'sync_status': syncStatus,
      if (syncedAt != null) 'synced_at': syncedAt!.toIso8601String(),
    };
  }

  Map<String, dynamic> toRemoteJson() {
    return {
      'id': id,
      'user_id': userId ?? 'guest',
      'predicted_class': predictedClass,
      'confidence': confidence,
      'status': status,
      'probabilities': probabilities,
      'timestamp': timestamp.toIso8601String(),
      'image_path': imagePath,
    };
  }
}
