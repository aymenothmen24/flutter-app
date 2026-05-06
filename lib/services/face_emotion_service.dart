import 'dart:io';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:uuid/uuid.dart';
import '../models/emotion_result.dart';

/// Uses ML Kit Face Detection to infer facial emotion from landmark geometry.
/// ML Kit provides smile probability and eye open/closed state,
/// which we combine with head pose angles to classify emotions.
class FaceEmotionService {
  static final _uuid = Uuid();

  late final FaceDetector _detector;

  FaceEmotionService() {
    _detector = FaceDetector(
      options: FaceDetectorOptions(
        enableLandmarks: true,
        enableClassification: true,   // provides smileProbability, eyeOpenProbability
        enableContours: true,
        enableTracking: true,
        performanceMode: FaceDetectorMode.accurate,
        minFaceSize: 0.15,
      ),
    );
  }

  /// Analyse [imageFile] and return an [EmotionResult].
  Future<EmotionResult?> analyseImage({
    required File imageFile,
    required String userId,
  }) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final faces = await _detector.processImage(inputImage);

      if (faces.isEmpty) return null;

      // Use the largest detected face
      final face = faces.reduce((a, b) =>
      a.boundingBox.width > b.boundingBox.width ? a : b);

      return _classifyFace(face, userId);
    } catch (e) {
      return null;
    }
  }

  EmotionResult _classifyFace(Face face, String userId) {
    final smile = face.smilingProbability ?? 0.0;
    final leftEye = face.leftEyeOpenProbability ?? 0.5;
    final rightEye = face.rightEyeOpenProbability ?? 0.5;
    final avgEye = (leftEye + rightEye) / 2;

    // Head pose
    final headTilt = (face.headEulerAngleZ ?? 0.0).abs();
    final headYaw = (face.headEulerAngleY ?? 0.0).abs();

    // ── Heuristic scoring ──────────────────────────────────────────────────
    final scores = <String, double>{
      'joy': 0.1,
      'sadness': 0.1,
      'anger': 0.1,
      'surprise': 0.1,
      'fear': 0.1,
      'neutral': 0.3,
    };

    // Smile → joy
    if (smile > 0.7) {
      scores['joy'] = scores['joy']! + smile * 1.5;
      scores['neutral'] = scores['neutral']! - 0.1;
    }

    // Eyes wide open + low smile → surprise
    if (avgEye > 0.85 && smile < 0.4) {
      scores['surprise'] = scores['surprise']! + avgEye * 1.2;
    }

    // Eyes wide + smile → joy
    if (avgEye > 0.8 && smile > 0.6) {
      scores['joy'] = scores['joy']! + 0.4;
    }

    // Eyes closed / squinted → sadness or anger
    if (avgEye < 0.3) {
      if (smile < 0.3) {
        scores['sadness'] = scores['sadness']! + 0.8;
        scores['anger'] = scores['anger']! + 0.4;
      }
    }

    // Low smile, normal eyes → neutral
    if (smile < 0.3 && avgEye > 0.5 && avgEye < 0.85) {
      scores['neutral'] = scores['neutral']! + 0.5;
    }

    // Head tilt → surprise or curiosity
    if (headTilt > 15) {
      scores['surprise'] = scores['surprise']! + 0.3;
    }

    // Head yaw → uncertainty / neutral
    if (headYaw > 20) {
      scores['neutral'] = scores['neutral']! + 0.3;
    }

    // Very low smile + squinted eyes → anger
    if (smile < 0.2 && avgEye < 0.4) {
      scores['anger'] = scores['anger']! + 0.6;
    }

    // Landmark geometry: mouth open wide → surprise
    final mouthBottom = face.landmarks[FaceLandmarkType.bottomMouth];
    final mouthLeft = face.landmarks[FaceLandmarkType.leftMouth];
    final mouthRight = face.landmarks[FaceLandmarkType.rightMouth];
    final noseBase = face.landmarks[FaceLandmarkType.noseBase];

    if (mouthBottom != null && noseBase != null) {
      final mouthOpenDist = (mouthBottom.position.y - noseBase.position.y).abs();
      final faceHeight = face.boundingBox.height;
      final openRatio = mouthOpenDist / faceHeight;
      if (openRatio > 0.2) {
        scores['surprise'] = scores['surprise']! + openRatio * 1.5;
      }
    }

    // Mouth width (wide smile)
    if (mouthLeft != null && mouthRight != null) {
      final mouthWidth =
      (mouthRight.position.x - mouthLeft.position.x).abs();
      final faceWidth = face.boundingBox.width;
      final widthRatio = mouthWidth / faceWidth;
      if (widthRatio > 0.45 && smile > 0.5) {
        scores['joy'] = scores['joy']! + widthRatio * 0.8;
      }
    }

    // Clamp and normalize
    final clamped = scores.map((k, v) => MapEntry(k, v.clamp(0.0, 10.0)));
    final total = clamped.values.fold(0.0, (a, b) => a + b);
    final normalized = total > 0
        ? clamped.map((k, v) => MapEntry(k, v / total))
        : clamped.map((k, v) => MapEntry(k, 1.0 / clamped.length));

    final sorted = normalized.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final dominant = sorted.first;

    return EmotionResult(
      id: _uuid.v4(),
      type: AnalysisType.image,
      dominantEmotion: dominant.key,
      confidence: dominant.value.clamp(0.0, 1.0),
      allScores: sorted
          .map((e) => EmotionScore(emotion: e.key, score: e.value))
          .toList(),
      inputPreview: 'image',
      timestamp: DateTime.now(),
      userId: userId,
    );
  }

  void dispose() => _detector.close();
}