import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/emotion_result.dart';
import '../utils/app_theme.dart';

class ResultScreen extends StatefulWidget {
  final EmotionResult result;

  const ResultScreen({super.key, required this.result});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _scaleAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _ctrl, curve: const Interval(0, 0.5)));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  EmotionResult get r => widget.result;

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.emotionColor(r.dominantEmotion);
    final emoji = AppTheme.emotionEmoji(r.dominantEmotion);
    final emotionLabel = _emotionLabel(r.dominantEmotion);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.15), Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    ),
                    const Expanded(
                      child: Text('Résultat',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                    ),
                    IconButton(
                      onPressed: _shareResult,
                      icon: const Icon(Icons.share_outlined),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 8),
                  child: Column(
                    children: [
                      // ── Big emotion display ────────────────────────────
                      AnimatedBuilder(
                        animation: _ctrl,
                        builder: (_, child) => FadeTransition(
                          opacity: _fadeAnim,
                          child: ScaleTransition(
                            scale: _scaleAnim,
                            child: child,
                          ),
                        ),
                        child: Column(
                          children: [
                            const SizedBox(height: 12),
                            Text(emoji,
                                style: const TextStyle(fontSize: 88)),
                            const SizedBox(height: 8),
                            Text(
                              emotionLabel,
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: color,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Confiance : ${r.confidencePercent}',
                              style: const TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF888899),
                                  fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ── Confidence bar ─────────────────────────────────
                      _ConfidenceBar(
                          value: r.confidence, color: color),
                      const SizedBox(height: 24),

                      // ── All emotion scores chart ───────────────────────
                      _EmotionChart(scores: r.allScores),
                      const SizedBox(height: 20),

                      // ── Input preview ──────────────────────────────────
                      if (r.inputPreview != 'image')
                        _InputPreviewCard(text: r.inputPreview),

                      // ── Type badge ─────────────────────────────────────
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _Badge(
                            icon: r.type == AnalysisType.text
                                ? Icons.text_fields_rounded
                                : Icons.face_outlined,
                            label: r.type == AnalysisType.text
                                ? 'Analyse NLP'
                                : 'Analyse faciale',
                            color: color,
                          ),
                          const SizedBox(width: 8),
                          _Badge(
                            icon: Icons.cloud_done_outlined,
                            label: 'Sauvegardé',
                            color: Colors.green,
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),

              // ── Bottom buttons ────────────────────────────────────────
              Container(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(color: color, width: 2),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: Text('Nouvelle analyse',
                            style: TextStyle(
                                color: color, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: color,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: () =>
                            Navigator.of(context).popUntil((r) => r.isFirst),
                        child: const Text('Accueil'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _shareResult() {
    final emoji = AppTheme.emotionEmoji(r.dominantEmotion);
    final label = _emotionLabel(r.dominantEmotion);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            '$emoji Émotion détectée : $label (${r.confidencePercent})'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  String _emotionLabel(String emotion) {
    const labels = {
      'joy': 'Joie',
      'sadness': 'Tristesse',
      'anger': 'Colère',
      'surprise': 'Surprise',
      'fear': 'Peur',
      'disgust': 'Dégoût',
      'neutral': 'Neutre',
    };
    return labels[emotion.toLowerCase()] ?? emotion;
  }
}

// ── Confidence bar ─────────────────────────────────────────────────────────────
class _ConfidenceBar extends StatefulWidget {
  final double value;
  final Color color;

  const _ConfidenceBar({required this.value, required this.color});

  @override
  State<_ConfidenceBar> createState() => _ConfidenceBarState();
}

class _ConfidenceBarState extends State<_ConfidenceBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));
    _anim = Tween<double>(begin: 0, end: widget.value)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    Future.delayed(const Duration(milliseconds: 400), () => _ctrl.forward());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Score de confiance',
                  style: TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15)),
              AnimatedBuilder(
                animation: _anim,
                builder: (_, __) => Text(
                  '${(_anim.value * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                      color: widget.color,
                      fontWeight: FontWeight.w700,
                      fontSize: 15),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: _anim,
            builder: (_, __) => ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _anim.value,
                minHeight: 12,
                backgroundColor: Colors.grey.shade100,
                valueColor: AlwaysStoppedAnimation<Color>(widget.color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Emotion chart ──────────────────────────────────────────────────────────────
class _EmotionChart extends StatelessWidget {
  final List<EmotionScore> scores;

  const _EmotionChart({required this.scores});

  static const Map<String, String> _labels = {
    'joy': 'Joie', 'sadness': 'Tristesse', 'anger': 'Colère',
    'surprise': 'Surprise', 'fear': 'Peur', 'disgust': 'Dégoût',
    'neutral': 'Neutre',
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Toutes les émotions',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 16),
          ...scores.map((s) {
            final color = AppTheme.emotionColor(s.emotion);
            final emoji = AppTheme.emotionEmoji(s.emotion);
            final label = _labels[s.emotion] ?? s.emotion;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 26,
                    child: Text(emoji,
                        style: const TextStyle(fontSize: 18)),
                  ),
                  const SizedBox(width: 6),
                  SizedBox(
                    width: 70,
                    child: Text(label,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF444466))),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: s.score,
                        minHeight: 8,
                        backgroundColor: Colors.grey.shade100,
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${(s.score * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ── Input preview ──────────────────────────────────────────────────────────────
class _InputPreviewCard extends StatelessWidget {
  final String text;
  const _InputPreviewCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Texte analysé',
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: Color(0xFF888899))),
          const SizedBox(height: 8),
          Text(text,
              style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF444466),
                  height: 1.5)),
        ],
      ),
    );
  }
}

// ── Badge ──────────────────────────────────────────────────────────────────────
class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Badge(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}