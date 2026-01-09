import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../auth/user_auth_dialog.dart';

class QuizRankingScreen extends StatelessWidget {
  const QuizRankingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF2F4F3),
        appBar: AppBar(title: const Text('Ranking')),
        body: Center(
          child: SizedBox(
            width: 220,
            height: 48,
            child: FilledButton(
              onPressed: () async {
                final logged = await showUserAuthDialog(context);
                if (logged != null && context.mounted) {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const QuizRankingScreen()),
                  );
                }
              },
              child: const Text('Entrar para ver ranking'),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F3),
      appBar: AppBar(title: const Text('Ranking')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('ranking')
            .orderBy('bestScore', descending: true)
            .limit(50)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erro ao carregar ranking: ${snapshot.error}'));
          }
          final docs = snapshot.data?.docs ?? const [];
          if (docs.isEmpty) {
            return const Center(child: Text('Ainda não há ranking.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final data = docs[index].data();
              final name = (data['displayName'] as String?)?.trim();
              final email = (data['email'] as String?)?.trim();
              final label = (name != null && name.isNotEmpty) ? name : (email ?? 'Participante');
              final score = (data['bestScore'] as num?)?.toInt() ?? 0;
              final initial = label.isNotEmpty ? label.trim().characters.first : '?';
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ListTile(
                  leading: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        backgroundColor: const Color(0xFFE7EEEC),
                        child: Text(
                          initial.toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      CircleAvatar(
                        radius: 10,
                        backgroundColor: const Color(0xFF2F66FF),
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: Text(
                    '$score pts',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
