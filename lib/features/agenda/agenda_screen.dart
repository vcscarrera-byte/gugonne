import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
// Temporary workaround: header is provided by ShellScreen; this widget returns body only.
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key});

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  Map<String, dynamic>? data;
  String? selectedBlockId;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _agendaSub;

  @override
  void initState() {
    super.initState();
    _load();
    _listenRemote();
  }

  @override
  void dispose() {
    _agendaSub?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final raw = await rootBundle.loadString('assets/schedule.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final blocks = (decoded['blocks'] as List).cast<Map<String, dynamic>>();
    setState(() {
      data = decoded;
      selectedBlockId = blocks.isNotEmpty ? blocks.first['id'] as String : null;
    });
  }

  void _listenRemote() {
    _agendaSub = FirebaseFirestore.instance
        .collection('content')
        .doc('agenda')
        .snapshots()
        .listen((snap) {
      final raw = snap.data()?['data'];
      if (raw is! Map<String, dynamic>) return;
      final blocks = (raw['blocks'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
      setState(() {
        data = raw;
        if (blocks.isEmpty) {
          selectedBlockId = null;
          return;
        }
        final stillExists = blocks.any((b) => b['id'] == selectedBlockId);
        selectedBlockId = stillExists ? selectedBlockId : blocks.first['id'] as String?;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final d = data;
    if (d == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final event = d['event'] as Map<String, dynamic>;
    final blocks = (d['blocks'] as List).cast<Map<String, dynamic>>();
    final selected = blocks.firstWhere(
      (b) => b['id'] == selectedBlockId,
      orElse: () => blocks.first,
    );
    final sessions = (selected['sessions'] as List).cast<Map<String, dynamic>>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        _HeroCard(
          venue: event['venue'] as String,
          room: event['room'] as String,
        ),
        const SizedBox(height: 14),
        _BlockChips(
          blocks: blocks,
          selectedId: selectedBlockId,
          onSelect: (id) => setState(() => selectedBlockId = id),
        ),
        const SizedBox(height: 12),
        Text('Sessões', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        if (sessions.isEmpty)
          Text(
            'Adicione sessões em assets/schedule.json',
            style: TextStyle(color: Colors.black.withOpacity(0.60)),
          ),
        ...sessions.map((s) => _SessionCard(session: s)),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  final String venue;
  final String room;

  const _HeroCard({required this.venue, required this.room});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              'Programação',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Local: $venue',
            style: TextStyle(color: Colors.black.withOpacity(0.68)),
          ),
          const SizedBox(height: 2),
          Text(
            'Sala: $room',
            style: TextStyle(color: Colors.black.withOpacity(0.68)),
          ),
        ],
      ),
    );
  }
}

class _BlockChips extends StatelessWidget {
  final List<Map<String, dynamic>> blocks;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  const _BlockChips({
    required this.blocks,
    required this.selectedId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: blocks.map((b) {
        final id = b['id'] as String;
        final label = b['label'] as String;
        final selected = id == selectedId;

        return ChoiceChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) => onSelect(id),
          selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.18),
          backgroundColor: Colors.white,
          labelStyle: TextStyle(
            color: selected ? Theme.of(context).colorScheme.primary : Colors.black87,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        );
      }).toList(),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final Map<String, dynamic> session;
  const _SessionCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final start = (session['start'] as String?) ?? '';
    final end = (session['end'] as String?) ?? '';
    final title = (session['title'] as String?) ?? '';
    final type = (session['type'] as String?) ?? '';
    final speakers = (session['speakers'] as List?)?.cast<String>() ?? const [];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (start.isNotEmpty || end.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: Text('$start–$end', style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                if (type.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  Text(type, style: TextStyle(color: Colors.black.withOpacity(0.65))),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            if (speakers.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                speakers.join(' • '),
                style: TextStyle(color: Colors.black.withOpacity(0.70)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
