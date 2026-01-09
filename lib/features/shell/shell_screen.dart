import 'package:flutter/material.dart';
import 'package:simposio_app/app/widgets/brand_header.dart';

import '../agenda/agenda_screen.dart';
import '../quiz/quiz_screen.dart';
import '../info/info_screen.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _index = 0;

  final _screens = const [
    AgendaScreen(),
    QuizScreen(),
    InfoScreen(),
  ];

  static const _subtitles = [
    ' ',
    'Quiz científico',
    'Informações',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BrandHeader(
        title: 'III Simpósio GU GONNE 2026',
        subtitle: _subtitles[_index],
      ),
      body: _screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.event_note_rounded), label: 'Agenda'),
          NavigationDestination(icon: Icon(Icons.quiz_rounded), label: 'Quiz'),
          NavigationDestination(icon: Icon(Icons.info_outline_rounded), label: 'Info'),
        ],
      ),
    );
  }
}
