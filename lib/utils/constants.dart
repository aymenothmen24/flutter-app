// ── lib/utils/constants.dart ──────────────────────────────────────────────────

class AppConstants {
  AppConstants._();

  // ── App Info ───────────────────────────────────────────────────────────────
  static const String appName = 'EmotiSense';
  static const String appVersion = '1.0.0';

  // ── Emotion labels (French) ────────────────────────────────────────────────
  static const Map<String, String> emotionLabels = {
    'joy': 'Joie',
    'sadness': 'Tristesse',
    'anger': 'Colère',
    'surprise': 'Surprise',
    'fear': 'Peur',
    'disgust': 'Dégoût',
    'neutral': 'Neutre',
  };

  // ── Emotion descriptions (French) ─────────────────────────────────────────
  static const Map<String, String> emotionDescriptions = {
    'joy':
    'Vous ressentez de la joie et de la positivité. Profitez de ce moment !',
    'sadness':
    'Vous semblez triste. C\'est normal de ressentir cela. Prenez soin de vous.',
    'anger':
    'Vous ressentez de la colère. Essayez de prendre une grande respiration.',
    'surprise':
    'Quelque chose vous a surpris ! Bonne ou mauvaise surprise ?',
    'fear':
    'Vous ressentez de la peur ou de l\'anxiété. Vous n\'êtes pas seul.',
    'disgust':
    'Quelque chose vous déplaît fortement en ce moment.',
    'neutral':
    'Votre état émotionnel est calme et équilibré.',
  };

  // ── Optional Python API (leave empty to use local analysis only) ───────────
  // Set this to your backend URL if you deploy a Python emotion API
  // e.g. "https://your-api.com/analyse"
  static const String pythonApiUrl = '';

  // ── Firestore Collection names ─────────────────────────────────────────────
  static const String usersCollection = 'users';
  static const String historySubcollection = 'history';

  // ── Limits ─────────────────────────────────────────────────────────────────
  static const int maxTextLength = 500;
  static const int historyLimit = 100;
  static const int recentHistoryLimit = 5;

  // ── Image settings ──────────────────────────────────────────────────────────
  static const int imageQuality = 85;
  static const double maxImageWidth = 1024;
}