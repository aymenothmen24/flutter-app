import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../services/text_emotion_service.dart';
import '../services/firestore_service.dart';
import '../models/emotion_result.dart';
import '../utils/app_theme.dart';
import 'result_screen.dart';

class TextAnalysisScreen extends StatefulWidget {
  const TextAnalysisScreen({super.key});

  @override
  State<TextAnalysisScreen> createState() => _TextAnalysisScreenState();
}

class _TextAnalysisScreenState extends State<TextAnalysisScreen> {
  final _ctrl = TextEditingController();
  final _uuid = const Uuid();
  bool _loading = false;
  int _charCount = 0;

  // Quick example texts (French)
  static const List<String> _examples = [
    "Je suis tellement heureux aujourd'hui, tout se passe bien !",
    "Je me sens vraiment triste et seul en ce moment...",
    "C'est incroyable ! Je n'en reviens pas, c'est la meilleure nouvelle !",
    "Je suis énervé, cette situation est complètement ridicule !",
    "J'ai un peu peur de ce qui va se passer demain.",
  ];

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() => setState(() => _charCount = _ctrl.text.length));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _analyse() async {
    if (_ctrl.text.trim().isEmpty) return;
    setState(() => _loading = true);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final service = context.read<TextEmotionService>();
    final firestoreService = context.read<FirestoreService>();

    // Analyse locally
    final result = service.analyseText(
      text: _ctrl.text.trim(),
      userId: user.uid,
      resultId: _uuid.v4(),
    );

    // Save to Firestore
    final savedId = await firestoreService.saveResult(result);
    final savedResult = result.copyWith(id: savedId ?? result.id);

    setState(() => _loading = false);

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(result: savedResult),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analyse de texte'),
        leading: const BackButton(),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF).withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Text('📝',
                              style: TextStyle(fontSize: 40)),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Analyse NLP',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16)),
                                const SizedBox(height: 4),
                                Text(
                                  'Saisissez un texte en français ou anglais.',
                                  style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Text input
                    const Text('Votre texte',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _ctrl,
                      maxLines: 7,
                      minLines: 5,
                      maxLength: 500,
                      decoration: const InputDecoration(
                        hintText:
                        'Écrivez ici ce que vous ressentez…\n\nEx: "Je suis tellement content d\'avoir réussi mon examen !"',
                        counterText: '',
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          '$_charCount / 500',
                          style: TextStyle(
                              fontSize: 12,
                              color: _charCount > 450
                                  ? Colors.red
                                  : Colors.grey.shade500),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Quick examples
                    const Text('Exemples rapides',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _examples.map((ex) {
                        final emotion = _guessEmotion(ex);
                        return GestureDetector(
                          onTap: () => _ctrl.text = ex,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppTheme.emotionColor(emotion)
                                  .withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppTheme.emotionColor(emotion)
                                    .withOpacity(0.4),
                              ),
                            ),
                            child: Text(
                              '${AppTheme.emotionEmoji(emotion)} ${emotion.toUpperCase()}',
                              style: TextStyle(
                                  color: AppTheme.emotionColor(emotion),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            // ── Analyse button ────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: (_loading || _charCount == 0) ? null : _analyse,
                  child: _loading
                      ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5),
                      ),
                      SizedBox(width: 12),
                      Text('Analyse en cours…'),
                    ],
                  )
                      : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.psychology_outlined),
                      SizedBox(width: 10),
                      Text('Analyser l\'émotion'),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _guessEmotion(String text) {
    final t = text.toLowerCase();
    if (t.contains('heureux') || t.contains('content') || t.contains('réussi')) {
      return 'joy';
    }
    if (t.contains('triste') || t.contains('seul')) return 'sadness';
    if (t.contains('incroyable') || t.contains('n\'en reviens')) return 'surprise';
    if (t.contains('énervé') || t.contains('ridicule')) return 'anger';
    if (t.contains('peur')) return 'fear';
    return 'neutral';
  }
}