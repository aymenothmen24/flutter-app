import 'package:cloud_firestore/cloud_firestore.dart';

enum AnalysisType { text, image }

class EmotionScore {
  final String emotion;
  final double score; // 0.0 – 1.0

  const EmotionScore({required this.emotion, required this.score});

  Map<String, dynamic> toMap() => {'emotion': emotion, 'score': score};

  factory EmotionScore.fromMap(Map<String, dynamic> map) =>
      EmotionScore(emotion: map['emotion'], score: (map['score'] as num).toDouble());
}

class EmotionResult {
  final String id;
  final AnalysisType type;
  final String dominantEmotion;
  final double confidence;      // 0.0 – 1.0
  final List<EmotionScore> allScores;
  final String inputPreview;    // first 100 chars of text OR 'image'
  final DateTime timestamp;
  final String userId;

  const EmotionResult({
    required this.id,
    required this.type,
    required this.dominantEmotion,
    required this.confidence,
    required this.allScores,
    required this.inputPreview,
    required this.timestamp,
    required this.userId,
  });

  // ── Firestore serialization ───────────────────────────────────────────────

  Map<String, dynamic> toMap() => {
    'type': type.name,
    'dominantEmotion': dominantEmotion,
    'confidence': confidence,
    'allScores': allScores.map((s) => s.toMap()).toList(),
    'inputPreview': inputPreview,
    'timestamp': Timestamp.fromDate(timestamp),
    'userId': userId,
  };

  factory EmotionResult.fromMap(String id, Map<String, dynamic> map) {
    return EmotionResult(
      id: id,
      type: AnalysisType.values.firstWhere(
            (t) => t.name == map['type'],
        orElse: () => AnalysisType.text,
      ),
      dominantEmotion: map['dominantEmotion'] ?? 'neutral',
      confidence: (map['confidence'] as num?)?.toDouble() ?? 0.0,
      allScores: (map['allScores'] as List<dynamic>? ?? [])
          .map((s) => EmotionScore.fromMap(s as Map<String, dynamic>))
          .toList(),
      inputPreview: map['inputPreview'] ?? '',
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      userId: map['userId'] ?? '',
    );
  }

  // ── Convenience ───────────────────────────────────────────────────────────

  String get confidencePercent => '${(confidence * 100).toStringAsFixed(1)}%';

  EmotionResult copyWith({
    String? id,
    AnalysisType? type,
    String? dominantEmotion,
    double? confidence,
    List<EmotionScore>? allScores,
    String? inputPreview,
    DateTime? timestamp,
    String? userId,
  }) {
    return EmotionResult(
      id: id ?? this.id,
      type: type ?? this.type,
      dominantEmotion: dominantEmotion ?? this.dominantEmotion,
      confidence: confidence ?? this.confidence,
      allScores: allScores ?? this.allScores,
      inputPreview: inputPreview ?? this.inputPreview,
      timestamp: timestamp ?? this.timestamp,
      userId: userId ?? this.userId,
    );
  }
}