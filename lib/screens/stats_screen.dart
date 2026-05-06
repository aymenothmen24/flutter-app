import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/firestore_service.dart';
import '../models/emotion_result.dart';
import '../utils/app_theme.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  Map<String, int> _stats = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final stats =
    await context.read<FirestoreService>().getEmotionStats();
    setState(() {
      _stats = stats;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques'),
        leading: const BackButton(),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _stats.isEmpty
          ? _empty()
          : SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _totalCard(),
            const SizedBox(height: 24),
            const Text('Répartition des émotions',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            _pieChart(),
            const SizedBox(height: 24),
            const Text('Détail par émotion',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            _barList(),
          ],
        ),
      ),
    );
  }

  Widget _empty() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('📊', style: TextStyle(fontSize: 60)),
          SizedBox(height: 16),
          Text('Aucune statistique pour le moment.',
              style:
              TextStyle(fontSize: 16, color: Color(0xFF888899))),
        ],
      ),
    );
  }

  Widget _totalCard() {
    final total = _stats.values.fold(0, (a, b) => a + b);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6C63FF), Color(0xFFB06AB3)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          const Text('📊', style: TextStyle(fontSize: 44)),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$total',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w800)),
              const Text('analyses au total',
                  style:
                  TextStyle(color: Colors.white70, fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pieChart() {
    final total = _stats.values.fold(0, (a, b) => a + b);
    if (total == 0) return const SizedBox.shrink();

    final sections = _stats.entries.map((e) {
      final color = AppTheme.emotionColor(e.key);
      final pct = e.value / total;
      return PieChartSectionData(
        value: e.value.toDouble(),
        color: color,
        title: '${(pct * 100).toStringAsFixed(0)}%',
        radius: 80,
        titleStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Colors.white),
      );
    }).toList();

    return SizedBox(
      height: 240,
      child: PieChart(
        PieChartData(
          sections: sections,
          centerSpaceRadius: 40,
          sectionsSpace: 3,
          pieTouchData: PieTouchData(enabled: true),
        ),
      ),
    );
  }

  Widget _barList() {
    final total = _stats.values.fold(0, (a, b) => a + b);
    final sorted = _stats.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      children: sorted.map((e) {
        final color = AppTheme.emotionColor(e.key);
        final emoji = AppTheme.emotionEmoji(e.key);
        final pct = total > 0 ? e.value / total : 0.0;
        final label = _label(e.key);
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              SizedBox(
                width: 80,
                child: Text(label,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14)),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: pct,
                    minHeight: 10,
                    backgroundColor: Colors.grey.shade100,
                    valueColor:
                    AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text('${e.value}',
                  style: TextStyle(
                      color: color, fontWeight: FontWeight.w700)),
            ],
          ),
        );
      }).toList(),
    );
  }

  String _label(String e) {
    const m = {
      'joy': 'Joie', 'sadness': 'Tristesse', 'anger': 'Colère',
      'surprise': 'Surprise', 'fear': 'Peur', 'disgust': 'Dégoût',
      'neutral': 'Neutre',
    };
    return m[e] ?? e;
  }
}