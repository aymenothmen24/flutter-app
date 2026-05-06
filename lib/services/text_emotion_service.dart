import 'dart:math';
import '../models/emotion_result.dart';

/// Analyse le texte pour détecter les émotions via une approche de lexique pondéré.
/// Supporte le Français et l'Anglais.
class TextEmotionService {
  // ── Lexique des mots-clés ──────────────────────────────────────────────────
  // Format : émotion → { mot : poids } (un poids plus élevé = signal plus fort)

  static const Map<String, Map<String, double>> _lexicon = {
    'joy': {
      // English
      'happy': 1.0, 'happiness': 1.0, 'joy': 1.2, 'joyful': 1.2,
      'great': 0.8, 'wonderful': 1.0, 'excellent': 0.9, 'amazing': 1.0,
      'fantastic': 1.1, 'awesome': 1.0, 'love': 0.9, 'loving': 0.8,
      'excited': 1.0, 'exciting': 0.9, 'cheerful': 1.0, 'delighted': 1.1,
      'glad': 0.8, 'pleased': 0.7, 'thrilled': 1.1, 'ecstatic': 1.3,
      'smile': 0.7, 'laugh': 0.8, 'fun': 0.7, 'enjoy': 0.8,
      'celebrate': 0.9, 'blessed': 0.9, 'grateful': 0.8, 'thankful': 0.8,
      'haha': 0.7, 'lol': 0.6, 'hehe': 0.6,
      // French
      'heureux': 1.0, 'heureuse': 1.0, 'joie': 1.2, 'content': 0.8,
      'contente': 0.8, 'merveilleux': 1.0, 'formidable': 1.0, 'super': 0.8,
      'magnifique': 1.0, 'fantastique': 1.1, 'incroyable': 0.9, 'ravi': 1.0,
      'ravie': 1.0, 'enchanté': 1.0, 'enchantée': 1.0, 'exalté': 1.0,
      'sourire': 0.7, 'rire': 0.8, 'amusant': 0.7, 'agréable': 0.7,
      'génial': 1.0, 'parfait': 0.9, 'bravo': 0.9,
      'félicitations': 0.9, 'chanceux': 0.8, 'chanceuse': 0.8,
    },
    'sadness': {
      // English
      'sad': 1.0, 'sadness': 1.2, 'unhappy': 1.0, 'depressed': 1.3,
      'depression': 1.3, 'crying': 1.1, 'cry': 0.9, 'tears': 0.9,
      'heartbroken': 1.3, 'lonely': 1.1, 'alone': 0.7, 'lost': 0.7,
      'hopeless': 1.3, 'miserable': 1.2, 'grief': 1.2, 'grieve': 1.1,
      'mourning': 1.2, 'sorrow': 1.2, 'sorrowful': 1.2, 'pain': 0.8,
      'hurt': 0.8, 'broken': 0.8, 'disappointed': 0.9, 'regret': 0.9,
      'miss': 0.7, 'missing': 0.7, 'empty': 0.8, 'numb': 0.9,
      // French
      'triste': 1.0, 'tristesse': 1.2, 'déprimé': 1.3, 'déprimée': 1.3,
      'dépression': 1.3, 'pleurer': 1.1, 'pleurs': 1.0, 'larmes': 0.9,
      'coeur brisé': 1.3, 'solitaire': 1.1, 'seul': 0.7, 'seule': 0.7,
      'sans espoir': 1.3, 'misérable': 1.2, 'deuil': 1.2, 'chagrin': 1.2,
      'peine': 0.9, 'souffrance': 1.1, 'souffrir': 1.0, 'douleur': 0.9,
      'blessé': 0.8, 'blessée': 0.8, 'déçu': 0.9, 'déçue': 0.9,
      'manque': 0.7, 'vide': 0.8,
    },
    'anger': {
      // English
      'angry': 1.2, 'anger': 1.2, 'furious': 1.4, 'rage': 1.4,
      'hate': 1.2, 'hatred': 1.3, 'annoyed': 0.9, 'annoying': 0.8,
      'frustrated': 1.0, 'frustration': 1.0, 'irritated': 0.9, 'mad': 1.0,
      'livid': 1.3, 'outraged': 1.3, 'enraged': 1.4, 'hostile': 1.2,
      'aggressive': 1.1, 'violent': 1.2, 'damn': 0.7, 'hell': 0.6,
      'stupid': 0.8, 'idiot': 0.9, 'ridiculous': 0.8, 'disgusting': 0.9,
      // French
      'en colère': 1.2, 'colère': 1.2, 'furieux': 1.4, 'furieuse': 1.4,
       'haine': 1.2, 'haïr': 1.2, 'énervé': 0.9,
      'énervée': 0.9, 'frustré': 1.0, 'frustrée': 1.0, 'irrité': 0.9,
      'irritée': 0.9, 'fou': 0.9, 'folle': 0.9, 'enragé': 1.4,
      'agressif': 1.1, 'stupide': 0.8,
      'nul': 0.7, 'nulle': 0.7, 'horrible': 0.9, 'détester': 1.1,
    },
    'surprise': {
      // English
      'surprised': 1.2, 'surprise': 1.2, 'shocked': 1.3, 'shock': 1.1,
      'amazed': 1.1, 'astonished': 1.3, 'astonishing': 1.1,
      'unexpected': 1.0, 'unbelievable': 1.1, 'incredible': 1.0,
      'wow': 1.0, 'omg': 0.9, 'whoa': 1.0, 'suddenly': 0.7,
      'cannot believe': 1.2, 'mind blown': 1.2,
      // French
      'surpris': 1.2, 'choqué': 1.3, 'choquée': 1.3,
      'stupéfait': 1.3, 'stupéfaite': 1.3, 'étonné': 1.1, 'étonnée': 1.1,
      'inattendu': 1.0, 'inattendue': 1.0, 'incroyable': 1.0,
      'waouh': 1.0, 'waou': 1.0, 'soudain': 0.7, 'soudainement': 0.7,
      'n\'en reviens pas': 1.2,
    },
    'fear': {
      // English
      'scared': 1.2, 'afraid': 1.2, 'fear': 1.2, 'fearful': 1.2,
      'terrified': 1.4, 'terror': 1.4, 'anxious': 1.0, 'anxiety': 1.1,
      'worried': 0.9, 'worry': 0.9, 'nervous': 0.9, 'panic': 1.3,
      'nightmare': 1.2, 'phobia': 1.2, 'dread': 1.1, 'horror': 1.3,
      'threatening': 1.0, 'dangerous': 0.9, 'unsafe': 1.0, 'risk': 0.7,
      // French
      'peur': 1.2, 'effrayé': 1.2, 'effrayée': 1.2, 'terrorisé': 1.4,
      'terrorisée': 1.4, 'anxieux': 1.0, 'anxieuse': 1.0, 'angoissé': 1.1,
      'angoissée': 1.1, 'inquiet': 0.9, 'inquiète': 0.9, 'nerveux': 0.9,
      'nerveuse': 0.9, 'panique': 1.3, 'cauchemar': 1.2, 'horreur': 1.3,
      'dangereux': 0.9, 'dangereuse': 0.9, 'risque': 0.7, 'craindre': 1.0,
    },
    'disgust': {
      // English
      'disgusting': 1.2, 'disgusted': 1.2, 'disgust': 1.2, 'gross': 1.0,
      'nasty': 1.0, 'revolting': 1.3, 'repulsive': 1.3, 'sick': 0.9,
      'vomit': 1.1, 'awful': 0.9, 'terrible': 0.8, 'filthy': 1.1,
      'contaminated': 1.0, 'rotten': 1.1, 'stinky': 0.9,
      // French
      'dégoûtant': 1.2, 'dégoûtante': 1.2, 'dégoût': 1.2, 'répugnant': 1.3,
      'répugnante': 1.3, 'affreux': 0.9, 'affreuse': 0.9, 'horrible': 0.9,
      'sale': 0.8, 'immonde': 1.2, 'nauséabond': 1.2, 'pourri': 1.0,
      'pourrie': 1.0, 'infect': 1.1, 'infecte': 1.1,
    },
  };

  static const List<String> _negations = [
    'not', 'no', 'never', 'neither', 'without', "don't", "doesn't", "won't",
    "can't", "isn't", "aren't", "wasn't", "weren't",
    'ne', 'pas', 'jamais', 'aucun', 'aucune', 'ni', 'sans',
  ];

  static const Map<String, double> _intensifiers = {
    'very': 1.3, 'extremely': 1.5, 'so': 1.2, 'really': 1.3,
    'absolutely': 1.5, 'totally': 1.4, 'completely': 1.4,
    'très': 1.3, 'extrêmement': 1.5, 'vraiment': 1.3, 'tellement': 1.4,
    'absolument': 1.5, 'totalement': 1.4, 'complètement': 1.4,
  };

  EmotionResult analyseText({
    required String text,
    required String userId,
    String? resultId,
  }) {
    final scores = _computeScores(text);
    final dominant = scores.entries.reduce((a, b) => a.value > b.value ? a : b);

    final total = scores.values.fold(0.0, (a, b) => a + b);
    final normalized = total > 0
        ? scores.map((k, v) => MapEntry(k, v / total))
        : scores.map((k, v) => MapEntry(k, 1.0 / scores.length));

    final allScores = normalized.entries
        .map((e) => EmotionScore(emotion: e.key, score: e.value))
        .toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    final confidence = total > 0 ? (dominant.value / total).clamp(0.0, 1.0) : 0.5;

    return EmotionResult(
      id: resultId ?? '',
      type: AnalysisType.text,
      dominantEmotion: dominant.key,
      confidence: confidence,
      allScores: allScores,
      inputPreview: text.length > 120 ? '${text.substring(0, 120)}…' : text,
      timestamp: DateTime.now(),
      userId: userId,
    );
  }

  Map<String, double> _computeScores(String text) {
    final lower = text.toLowerCase();
    final tokens = lower.split(RegExp(r'[\s,\.!?;:\"]+'));

        final scores = <String, double>{
          'joy': 0.1, 'sadness': 0.1, 'anger': 0.1,
          'surprise': 0.1, 'fear': 0.1, 'disgust': 0.1, 'neutral': 0.3,
        };

        double intensifierMul = 1.0;
        bool negation = false;

        for (int i = 0; i < tokens.length; i++) {
    final token = tokens[i];
    if (token.isEmpty) continue;

    if (_negations.contains(token)) {
    negation = true;
    continue;
    }

    if (_intensifiers.containsKey(token)) {
    intensifierMul = _intensifiers[token]!;
    continue;
    }

    for (final entry in _lexicon.entries) {
    final emotion = entry.key;
    final keywords = entry.value;

    double weight = 0.0;

    if (keywords.containsKey(token)) {
    weight = keywords[token]!;
    } else {
    for (final kw in keywords.keys) {
    if (kw.contains(' ') && lower.contains(kw)) {
    weight = max(weight, keywords[kw]!);
    }
    }
    }

    if (weight > 0) {
    weight *= intensifierMul;
    if (negation) {
    scores['neutral'] = (scores['neutral'] ?? 0) + weight * 0.5;
    scores[emotion] = max(0.0, (scores[emotion] ?? 0) - weight * 0.3);
    } else {
    scores[emotion] = (scores[emotion] ?? 0) + weight;
    scores['neutral'] = max(0.1, (scores['neutral'] ?? 0) - weight * 0.2);
    }
    intensifierMul = 1.0;
    negation = false;
    }
    }
    }

        return scores.map((k, v) => MapEntry(k, max(0.0, v)));
  }
}