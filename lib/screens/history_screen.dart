import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';
import '../models/emotion_result.dart';
import '../utils/app_theme.dart';
import 'result_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  AnalysisType? _filter; // null = all

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _tabCtrl.addListener(() {
      setState(() {
        _filter = switch (_tabCtrl.index) {
          1 => AnalysisType.text,
          2 => AnalysisType.image,
          _ => null,
        };
      });
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final firestoreService = context.watch<FirestoreService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique'),
        leading: const BackButton(),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Tout effacer',
            onPressed: _confirmClear,
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: const [
            Tab(text: 'Tout'),
            Tab(text: '📝 Texte'),
            Tab(text: '📸 Visage'),
          ],
        ),
      ),
      body: Column(
        children: [
          // ── Stats banner ──────────────────────────────────────────────
          _StatsBanner(),
          const Divider(height: 1),

          // ── List ─────────────────────────────────────────────────────
          Expanded(
            child: StreamBuilder<List<EmotionResult>>(
              stream: firestoreService.historyStream(limit: 100),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final all = snap.data ?? [];
                final filtered = _filter == null
                    ? all
                    : all.where((r) => r.type == _filter).toList();

                if (filtered.isEmpty) {
                  return _EmptyState(type: _filter);
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => _HistoryItem(
                    result: filtered[i],
                    onDelete: () async {
                      await firestoreService.deleteResult(filtered[i].id);
                    },
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ResultScreen(result: filtered[i]),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _confirmClear() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Effacer l\'historique'),
        content: const Text(
            'Voulez-vous supprimer tout l\'historique ? Cette action est irréversible.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              context.read<FirestoreService>().clearHistory();
              Navigator.pop(context);
            },
            child: const Text('Supprimer tout'),
          ),
        ],
      ),
    );
  }
}

// ── Stats Banner ──────────────────────────────────────────────────────────────
class _StatsBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, int>>(
      future: context.read<FirestoreService>().getEmotionStats(),
      builder: (_, snap) {
        if (!snap.hasData || snap.data!.isEmpty) return const SizedBox.shrink();
        final stats = snap.data!;
        final total = stats.values.fold(0, (a, b) => a + b);
        final top = stats.entries.reduce((a, b) => a.value > b.value ? a : b);
        return Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: _StatBox(
                    label: 'Total',
                    value: '$total',
                    icon: Icons.bar_chart_rounded),
              ),
              Expanded(
                child: _StatBox(
                  label: 'Dominante',
                  value: AppTheme.emotionEmoji(top.key),
                  icon: Icons.emoji_emotions_outlined,
                ),
              ),
              Expanded(
                child: _StatBox(
                    label: 'Émotion',
                    value: _frenchLabel(top.key),
                    icon: Icons.insights_rounded),
              ),
            ],
          ),
        );
      },
    );
  }

  String _frenchLabel(String e) {
    const m = {
      'joy': 'Joie', 'sadness': 'Tristesse', 'anger': 'Colère',
      'surprise': 'Surprise', 'fear': 'Peur', 'disgust': 'Dégoût',
      'neutral': 'Neutre',
    };
    return m[e] ?? e;
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatBox(
      {required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.w800,
                color: Color(0xFF1A1A2E))),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(
                fontSize: 12, color: Color(0xFF888899))),
      ],
    );
  }
}

// ── History Item ──────────────────────────────────────────────────────────────
class _HistoryItem extends StatelessWidget {
  final EmotionResult result;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const _HistoryItem({
    required this.result,
    required this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.emotionColor(result.dominantEmotion);
    final emoji = AppTheme.emotionEmoji(result.dominantEmotion);
    final dateStr = DateFormat('dd/MM/yyyy • HH:mm').format(result.timestamp);

    return Dismissible(
      key: Key(result.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade100,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(Icons.delete_outlined, color: Colors.red),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withOpacity(0.2), width: 1.5),
          ),
          child: Row(
            children: [
              // Emoji badge
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                    child: Text(emoji,
                        style: const TextStyle(fontSize: 26))),
              ),
              const SizedBox(width: 14),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          _frenchLabel(result.dominantEmotion),
                          style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w700,
                              fontSize: 15),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(result.confidencePercent,
                              style: TextStyle(
                                  color: color,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      result.inputPreview == 'image'
                          ? '📸 Analyse faciale'
                          : result.inputPreview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, color: Color(0xFF888899)),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          result.type == AnalysisType.text
                              ? Icons.text_fields_rounded
                              : Icons.face_outlined,
                          size: 12,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(width: 4),
                        Text(dateStr,
                            style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade400)),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: Color(0xFFCCCCDD)),
            ],
          ),
        ),
      ),
    );
  }

  String _frenchLabel(String e) {
    const m = {
      'joy': 'Joie', 'sadness': 'Tristesse', 'anger': 'Colère',
      'surprise': 'Surprise', 'fear': 'Peur', 'disgust': 'Dégoût',
      'neutral': 'Neutre',
    };
    return m[e] ?? e;
  }
}

// ── Empty state ────────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final AnalysisType? type;
  const _EmptyState({required this.type});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            type == AnalysisType.text ? '📝' : type == AnalysisType.image ? '📸' : '🔍',
            style: const TextStyle(fontSize: 60),
          ),
          const SizedBox(height: 16),
          const Text('Aucune analyse',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A2E))),
          const SizedBox(height: 8),
          Text(
            'Vos analyses apparaîtront ici.',
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}