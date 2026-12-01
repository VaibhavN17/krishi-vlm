/// Result produced by on-device sugarcane leaf disease classification.
class DiagnosisResult {
  static const double confidenceThreshold = 0.70;

  final String id;
  final String imagePath;
  final String predictedClass;
  final double confidence;
  final String status;
  final Map<String, double> probabilities;
  final DateTime timestamp;
  final List<List<double>>? occlusionHeatmap;

  const DiagnosisResult({
    required this.id,
    required this.imagePath,
    required this.predictedClass,
    required this.confidence,
    required this.status,
    required this.probabilities,
    required this.timestamp,
    this.occlusionHeatmap,
  });

  bool get isUncertain => status == 'uncertain';
  bool get isHealthy => !isUncertain && predictedClass == 'Healthy';

  /// Returns class probabilities sorted from highest to lowest.
  List<MapEntry<String, double>> get sortedProbabilities {
    final entries = probabilities.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  DiagnosisResult copyWith({
    String? id,
    String? imagePath,
    String? predictedClass,
    double? confidence,
    String? status,
    Map<String, double>? probabilities,
    DateTime? timestamp,
    List<List<double>>? occlusionHeatmap,
  }) {
    return DiagnosisResult(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      predictedClass: predictedClass ?? this.predictedClass,
      confidence: confidence ?? this.confidence,
      status: status ?? this.status,
      probabilities: probabilities ?? this.probabilities,
      timestamp: timestamp ?? this.timestamp,
      occlusionHeatmap: occlusionHeatmap ?? this.occlusionHeatmap,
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
      imagePath: json['image_path'] as String,
      predictedClass: json['predicted_class'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      status: (json['status'] as String?) ?? 'confident',
      probabilities: probs,
      timestamp: DateTime.parse(json['timestamp'] as String),
      occlusionHeatmap: heatmap,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image_path': imagePath,
      'predicted_class': predictedClass,
      'confidence': confidence,
      'status': status,
      'probabilities': probabilities,
      'timestamp': timestamp.toIso8601String(),
      if (occlusionHeatmap != null) 'occlusion_heatmap': occlusionHeatmap,
    };
  }
}
