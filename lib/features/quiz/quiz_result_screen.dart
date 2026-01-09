import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../auth/user_auth_dialog.dart';
import 'engine/quiz_models.dart';
import 'quiz_play_screen.dart';
import 'quiz_ranking_screen.dart';

class QuizResultScreen extends StatefulWidget {
  final String title;
  final int score;
  final int total;
  final List<Map<String, dynamic>> answers;
  final QuizData data;

  const QuizResultScreen({
    super.key,
    required this.title,
    required this.score,
    required this.total,
    required this.answers,
    required this.data,
  });

  @override
  State<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends State<QuizResultScreen> {
  bool _saving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _maybeSave();
  }

  Future<void> _maybeSave() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await _saveRanking(user);
  }

  Future<void> _saveRanking(User user) async {
    setState(() {
      _saving = true;
      _saveError = null;
    });
    final correct = widget.answers.where((a) => a['isCorrect'] == true).length;
    final ref = FirebaseFirestore.instance.collection('ranking').doc(user.uid);
    try {
      await FirebaseFirestore.instance.runTransaction((tx) async {
        final snap = await tx.get(ref);
        final currentBest = (snap.data()?['bestScore'] as num?)?.toInt() ?? 0;
        final bestScore = widget.score > currentBest ? widget.score : currentBest;
        tx.set(ref, {
          'uid': user.uid,
          'email': user.email,
          'displayName': user.displayName ?? '',
          'bestScore': bestScore,
          'lastScore': widget.score,
          'total': widget.total,
          'correct': correct,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _saveError = 'Falha ao salvar ranking: $e');
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _loginAndSave() async {
    final user = await showUserAuthDialog(context);
    if (user == null) return;
    await _saveRanking(user);
  }

  Future<void> _openRanking() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      final logged = await showUserAuthDialog(context);
      if (logged == null) return;
    }
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const QuizRankingScreen()),
    );
  }

  void _retry() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => QuizPlayScreen(data: widget.data),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.total;
    final score = widget.score;
    final pct = total == 0 ? 0 : ((score / total) * 100).round();
    final correct = widget.answers.where((a) => a['isCorrect'] == true).length;
    final wrong = widget.answers.length - correct;
    final title = pct == 100
        ? 'Parabéns'
        : pct > 70
            ? 'Bom trabalho!'
            : pct >= 50
                ? 'Nada mal'
                : 'Continue praticando';
    final bg = const Color(0xFFEEF3FF);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        title: const Text('Resultado'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          const SizedBox(height: 8),
          Center(
            child: Icon(
              Icons.emoji_events_rounded,
              size: 72,
              color: const Color(0xFFF0B000),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              '$pct%',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                color: Color(0xFF2F66FF),
              ),
            ),
          ),
          Center(
            child: Text(
              'Você acertou $correct de ${widget.answers.length}',
              style: TextStyle(color: Colors.black.withOpacity(0.70)),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _StatItem(
                  label: 'Corretas',
                  value: correct.toString(),
                  color: Colors.green,
                ),
                _StatItem(
                  label: 'Incorretas',
                  value: wrong.toString(),
                  color: Colors.redAccent,
                ),
                _StatItem(
                  label: 'Total',
                  value: widget.answers.length.toString(),
                  color: const Color(0xFF2F66FF),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: _retry,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2F66FF),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Tentar Novamente'),
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: _saving ? null : _openRanking,
            child: const Text('Ver ranking'),
          ),
          if (_saveError != null) ...[
            const SizedBox(height: 6),
            Text(_saveError!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 6),
          Text(
            _saving ? 'Salvando resultado no ranking...' : 'Resultado salvo no ranking.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black.withOpacity(0.55)),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: color),
        ),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: Colors.black.withOpacity(0.60))),
      ],
    );
  }
}
