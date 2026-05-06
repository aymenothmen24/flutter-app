// ── lib/services/api_emotion_service.dart ────────────────────────────────────
// Optional: calls your Python backend for advanced NLP emotion detection.
// Set AppConstants.pythonApiUrl to your server URL to enable this.
//
// Example Python Flask endpoint (deploy to Railway / Render / VPS):
//
//   from flask import Flask, request, jsonify
//   from transformers import pipeline
//
//   app = Flask(__name__)
//   classifier = pipeline("text-classification",
//       model="j-hartmann/emotion-english-distilroberta-base",
//       return_all_scores=True)
//
//   @app.route('/analyse', methods=['POST'])
//   def analyse():
//       text = request.json.get('text', '')
//       results = classifier(text)[0]
//       return jsonify({'scores': results})
//
//   if __name__ == '__main__':
//       app.run(host='0.0.0.0', port=5000)

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import '../models/emotion_result.dart';
import '../utils/constants.dart';

class ApiEmotionService {
  static const _uuid = Uuid();

  static const Map<String, String> _labelMap = {
    // HuggingFace model labels → our internal labels
    'joy': 'joy',
    'sadness': 'sadness',
    'anger': 'anger',
    'surprise': 'surprise',
    'fear': 'fear',
    'disgust': 'disgust',
    'neutral': 'neutral',
    'love': 'joy',
    'optimism': 'joy',
    'pessimism': 'sadness',
  };

  /// Returns null if [AppConstants.pythonApiUrl] is empty or request fails.
  Future<EmotionResult?> analyseText({
    required String text,
    required String userId,
  }) async {
    final url = AppConstants.pythonApiUrl;
    if (url.isEmpty) return null;

    try {
      final response = await http
          .post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'text': text}),
      )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final rawScores = (json['scores'] as List<dynamic>);

      final scores = rawScores
          .map((s) => MapEntry(
        _labelMap[s['label'] as String] ?? 'neutral',
        (s['score'] as num).toDouble(),
      ))
          .toList();

      // Merge duplicate labels (e.g. 'love' → 'joy' may already exist)
      final merged = <String, double>{};
      for (final entry in scores) {
        merged[entry.key] = (merged[entry.key] ?? 0) + entry.value;
      }

      final sorted = merged.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      final dominant = sorted.first;
      final allScores = sorted
          .map((e) => EmotionScore(emotion: e.key, score: e.value))
          .toList();

      return EmotionResult(
        id: _uuid.v4(),
        type: AnalysisType.text,
        dominantEmotion: dominant.key,
        confidence: dominant.value.clamp(0.0, 1.0),
        allScores: allScores,
        inputPreview:
        text.length > 120 ? '${text.substring(0, 120)}…' : text,
        timestamp: DateTime.now(),
        userId: userId,
      );
    } catch (e) {
      // Network error, timeout, etc. → fall back to local analysis
      return null;
    }
  }
}