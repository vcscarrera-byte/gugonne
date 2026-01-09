import 'package:flutter/material.dart';
// Temporary workaround: header is provided by ShellScreen; this widget returns body only.
import 'package:firebase_auth/firebase_auth.dart';
import '../auth/user_auth_dialog.dart';
import 'engine/quiz_repo.dart';
import 'quiz_play_screen.dart';
import 'quiz_ranking_screen.dart';

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          _QuizHero(),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Como funciona',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '• Você pode jogar sem login.\n'
                    '• Ao final, você pode entrar para aparecer no ranking.\n'
                    '• 10 questões com tempo por questão.',
                    style: TextStyle(color: Colors.black.withOpacity(0.70)),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: () async {
                        final data = await QuizRepo().load();
                        if (!context.mounted) return;
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => QuizPlayScreen(data: data),
                          ),
                        );
                      },
                      child: const Text(
                        'Começar quiz',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () async {
                        final user = FirebaseAuth.instance.currentUser;
                        if (user == null) {
                          final logged = await showUserAuthDialog(context);
                          if (logged == null || !context.mounted) return;
                        }
                        if (!context.mounted) return;
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const QuizRankingScreen(),
                          ),
                        );
                      },
                      child: const Text('Ver ranking'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
    );
  }
}

class _QuizHero extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Teste seus conhecimentos',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Quiz rápido sobre os temas do simpósio.',
            style: TextStyle(color: Colors.black.withOpacity(0.68)),
          ),
        ],
      ),
    );
  }
}
