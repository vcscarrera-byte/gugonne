import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:simposio_app/features/admin/admin_screen.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('content').doc('info').snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data();
        final title = (data?['eventTitle'] as String?) ?? _defaults.eventTitle;
        final sections = (data?['sections'] as Map?)?.cast<String, dynamic>() ?? {};
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              'Informações do Evento',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _InfoTile(
              title: 'Local',
              lines: _lines(sections['local']) ?? _defaults.local,
              icon: Icons.location_on_rounded,
              color: const Color(0xFFE7D9FF),
            ),
            const SizedBox(height: 10),
            _InfoTile(
              title: 'Data',
              lines: _lines(sections['data']) ?? _defaults.data,
              icon: Icons.calendar_month_rounded,
              color: const Color(0xFFE1F0FF),
            ),
            const SizedBox(height: 10),
            _InfoTile(
              title: 'Duração',
              lines: _lines(sections['duracao']) ?? _defaults.duracao,
              icon: Icons.schedule_rounded,
              color: const Color(0xFFDDF6E7),
            ),
            const SizedBox(height: 10),
            _InfoTile(
              title: 'Sobre o GONNE',
              lines: _lines(sections['sobre']) ?? _defaults.sobre,
              icon: Icons.groups_rounded,
              color: const Color(0xFFFFE7D5),
            ),
            const SizedBox(height: 10),
            _InfoTile(
              title: 'Realização',
              lines: _lines(sections['realizacao']) ?? _defaults.realizacao,
              icon: Icons.emoji_events_rounded,
              color: const Color(0xFFE7F3F2),
            ),
            const SizedBox(height: 10),
            _InfoTile(
              title: 'Patrocinadores',
              lines: _lines(sections['patrocinadores']) ?? _defaults.patrocinadores,
              icon: Icons.handshake_rounded,
              color: const Color(0xFFFFF2CC),
            ),
            const SizedBox(height: 10),
            _InfoTile(
              title: 'Contato',
              lines: _lines(sections['contato']) ?? _defaults.contato,
              icon: Icons.public_rounded,
              color: const Color(0xFFE8F1FF),
            ),
            const SizedBox(height: 18),
            Center(
              child: TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AdminScreen()),
                  );
                },
                child: const Text('Área admin'),
              ),
            ),
          ],
        );
      },
    );
  }
}

List<String>? _lines(Object? raw) {
  if (raw is List) {
    return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
  }
  return null;
}

const _defaults = _InfoDefaults(
  eventTitle: 'III Simpósio GU GONNE 2026',
  local: ['Wish Hotel da Bahia', 'Sala Principal'],
  data: ['Sexta-feira: 14h–18h', 'Sábado: 08h30–11h30'],
  duracao: [
    '2 dias de programação completa com',
    'palestras e debates sobre urologia e',
    'oncologia.',
  ],
  sobre: [
    'Grupo de Oncologia e Neuro‑Urologia',
    'do Nordeste, dedicado ao avanço da',
    'medicina e compartilhamento de',
    'conhecimento.',
  ],
  realizacao: ['Realizador: GONNE', 'Produção: GO+ Eventos'],
  patrocinadores: ['Janssen, Astellas, AstraZeneca,', 'Novartis, Pfizer'],
  contato: ['Site: www.gonne.com.br', 'Instagram: @grupogonne'],
);

class _InfoDefaults {
  final String eventTitle;
  final List<String> local;
  final List<String> data;
  final List<String> duracao;
  final List<String> sobre;
  final List<String> realizacao;
  final List<String> patrocinadores;
  final List<String> contato;

  const _InfoDefaults({
    required this.eventTitle,
    required this.local,
    required this.data,
    required this.duracao,
    required this.sobre,
    required this.realizacao,
    required this.patrocinadores,
    required this.contato,
  });
}

class _InfoTile extends StatelessWidget {
  final String title;
  final List<String> lines;
  final IconData icon;
  final Color color;

  const _InfoTile({
    required this.title,
    required this.lines,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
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
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 22, color: Colors.black87),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  ...lines.map(
                    (t) => Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(t, style: TextStyle(color: Colors.black.withOpacity(0.70))),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
