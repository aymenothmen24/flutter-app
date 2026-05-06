import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/app_theme.dart';
import 'text_analysis_screen.dart';
import 'camera_screen.dart';
import 'history_screen.dart';
import 'auth/login_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final firstName = user?.displayName?.split(' ').first ?? 'Utilisateur';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Top bar ──────────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bonjour, $firstName 👋',
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1A1A2E))),
                      const SizedBox(height: 2),
                      const Text('Comment vous sentez-vous ?',
                          style: TextStyle(
                              fontSize: 14, color: Color(0xFF888899))),
                    ],
                  ),
                  _AvatarMenu(
                    initial: user?.displayName?.characters.first ?? 'U',
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // ── Hero card ─────────────────────────────────────────────────
              _HeroCard(),
              const SizedBox(height: 28),

              // ── Section title ──────────────────────────────────────────────
              const Text('Choisir une analyse',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E))),
              const SizedBox(height: 16),

              // ── Mode cards ────────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: _ModeCard(
                      emoji: '📝',
                      title: 'Texte',
                      subtitle: 'Analysez vos messages',
                      gradient: const [Color(0xFF6C63FF), Color(0xFF9F6FFF)],
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(
                              builder: (_) => const TextAnalysisScreen())),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _ModeCard(
                      emoji: '📸',
                      title: 'Visage',
                      subtitle: 'Détectez vos expressions',
                      gradient: const [Color(0xFFFF6584), Color(0xFFFF9A9E)],
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(
                              builder: (_) => const CameraScreen())),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // ── Recent history ─────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Récent',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A2E))),
                  TextButton(
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(
                            builder: (_) => const HistoryScreen())),
                    child: const Text('Voir tout',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _RecentHistory(),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Hero Card ──────────────────────────────────────────────────────────────────
class _HeroCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6C63FF), Color(0xFFB06AB3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C63FF).withOpacity(0.3),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Découvrez vos\némotions',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Texte ou visage — l\'IA analyse\nvos émotions en temps réel.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          const Text('🧠', style: TextStyle(fontSize: 64)),
        ],
      ),
    );
  }
}

// ── Mode Card ─────────────────────────────────────────────────────────────────
class _ModeCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _ModeCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradient.first.withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 36)),
            const SizedBox(height: 12),
            Text(title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(subtitle,
                style: TextStyle(
                    color: Colors.white.withOpacity(0.75), fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

// ── Recent History Widget ──────────────────────────────────────────────────────
class _RecentHistory extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final firestoreService = context.watch<FirestoreService>();

    return StreamBuilder(
      stream: firestoreService.historyStream(limit: 3),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final results = snapshot.data ?? [];
        if (results.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Center(
              child: Column(
                children: [
                  Text('🔍', style: TextStyle(fontSize: 36)),
                  SizedBox(height: 8),
                  Text('Aucune analyse encore',
                      style: TextStyle(
                          color: Color(0xFF888899),
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          );
        }
        return Column(
          children: results.map((r) => _HistoryTile(result: r)).toList(),
        );
      },
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final dynamic result;
  const _HistoryTile({required this.result});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.emotionColor(result.dominantEmotion);
    final emoji = AppTheme.emotionEmoji(result.dominantEmotion);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 22))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.dominantEmotion.toUpperCase(),
                  style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  result.inputPreview == 'image'
                      ? '📸 Analyse faciale'
                      : result.inputPreview,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13, color: Color(0xFF888899)),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              result.confidencePercent,
              style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Avatar Menu ────────────────────────────────────────────────────────────────
class _AvatarMenu extends StatelessWidget {
  final String initial;
  const _AvatarMenu({required this.initial});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (value) async {
        if (value == 'history') {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const HistoryScreen()));
        } else if (value == 'logout') {
          await context.read<AuthService>().logout();
          if (context.mounted) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
            );
          }
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'history', child: Text('📊 Historique')),
        PopupMenuItem(value: 'logout', child: Text('🚪 Déconnexion')),
      ],
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6C63FF), Color(0xFFB06AB3)],
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: Text(
            initial.toUpperCase(),
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 18),
          ),
        ),
      ),
    );
  }
}