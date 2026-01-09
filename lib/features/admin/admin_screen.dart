import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with SingleTickerProviderStateMixin {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _loading = false;
  String? _error;
  String? _loginError;

  final _content = FirebaseFirestore.instance.collection('content');

  // Agenda state
  String _eventTitle = '';
  String _eventVenue = '';
  String _eventRoom = '';
  String _eventCity = '';
  String _eventTimezone = 'America/Bahia';
  List<String> _eventDates = [];
  final List<_AgendaBlockForm> _blocks = [];

  // Quiz state
  final _quizTitleCtrl = TextEditingController();
  final _quizTimeCtrl = TextEditingController(text: '40');
  bool _quizShuffleQuestions = true;
  bool _quizShuffleOptions = true;
  bool _quizShowExplanation = true;
  final List<_QuizQuestionForm> _questions = [];

  // Info state
  final _infoEventTitleCtrl = TextEditingController();
  final Map<String, TextEditingController> _infoSections = {
    'local': TextEditingController(),
    'data': TextEditingController(),
    'duracao': TextEditingController(),
    'sobre': TextEditingController(),
    'realizacao': TextEditingController(),
    'patrocinadores': TextEditingController(),
    'contato': TextEditingController(),
  };

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _quizTitleCtrl.dispose();
    _quizTimeCtrl.dispose();
    _infoEventTitleCtrl.dispose();
    for (final ctrl in _infoSections.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final agendaSnap = await _content.doc('agenda').get();
      final quizSnap = await _content.doc('quiz').get();
      final infoSnap = await _content.doc('info').get();

      final agendaData = agendaSnap.data()?['data'];
      if (agendaData is Map<String, dynamic>) {
        _applyAgendaData(agendaData);
      } else {
        await _loadAgendaFromAssets();
      }

      final quizData = quizSnap.data()?['data'];
      if (quizData is Map<String, dynamic>) {
        _applyQuizData(quizData);
      } else {
        await _loadQuizFromAssets();
      }

      final infoData = infoSnap.data();
      if (infoData is Map<String, dynamic>) {
        _applyInfoData(infoData);
      } else {
        _applyInfoDefaults();
      }
    } catch (e) {
      _error = 'Falha ao carregar dados: $e';
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loadAgendaFromAssets() async {
    final raw = await rootBundle.loadString('assets/schedule.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    _applyAgendaData(decoded);
  }

  Future<void> _loadQuizFromAssets() async {
    final raw = await rootBundle.loadString('assets/quiz.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    _applyQuizData(decoded);
  }

  void _applyAgendaData(Map<String, dynamic> data) {
    final event = (data['event'] as Map?)?.cast<String, dynamic>() ?? {};
    final blocks = (data['blocks'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    _eventTitle = event['name']?.toString() ?? '';
    _eventVenue = event['venue']?.toString() ?? '';
    _eventRoom = event['room']?.toString() ?? '';
    _eventCity = event['city']?.toString() ?? '';
    _eventTimezone = event['timezone']?.toString() ?? 'America/Bahia';
    _eventDates = (event['dates'] as List?)?.map((e) => e.toString()).toList() ?? [];

    _blocks
      ..clear()
      ..addAll(blocks.map(_AgendaBlockForm.fromJson));

    setState(() {});
  }

  void _applyQuizData(Map<String, dynamic> data) {
    final quiz = (data['quiz'] as Map?)?.cast<String, dynamic>() ?? {};
    final questions = (data['questions'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    _quizTitleCtrl.text = quiz['title']?.toString() ?? '';
    _quizTimeCtrl.text = (quiz['timeLimitSeconds'] as num?)?.toInt().toString() ?? '40';
    _quizShuffleQuestions = quiz['shuffleQuestions'] as bool? ?? true;
    _quizShuffleOptions = quiz['shuffleOptions'] as bool? ?? true;
    _quizShowExplanation = quiz['showExplanation'] as bool? ?? true;

    _questions
      ..clear()
      ..addAll(questions.map(_QuizQuestionForm.fromJson));

    setState(() {});
  }

  void _applyInfoDefaults() {
    _infoEventTitleCtrl.text = 'III Simpósio GU GONNE 2026';
    _infoSections['local']!.text = 'Wish Hotel da Bahia\nSala Principal';
    _infoSections['data']!.text = 'Sexta-feira: 14h–18h\nSábado: 08h30–11h30';
    _infoSections['duracao']!.text =
        '2 dias de programação completa com\npalestras e debates sobre urologia e\noncologia.';
    _infoSections['sobre']!.text =
        'Grupo de Oncologia e Neuro‑Urologia\ndo Nordeste, dedicado ao avanço da\nmedicina e compartilhamento de\nconhecimento.';
    _infoSections['realizacao']!.text = 'Realizador: GONNE\nProdução: GO+ Eventos';
    _infoSections['patrocinadores']!.text =
        'Janssen, Astellas, AstraZeneca,\nNovartis, Pfizer';
    _infoSections['contato']!.text = 'Site: www.gonne.com.br\nInstagram: @grupogonne';
  }

  void _applyInfoData(Map<String, dynamic> data) {
    _infoEventTitleCtrl.text = data['eventTitle']?.toString() ?? '';
    final sections = (data['sections'] as Map?)?.cast<String, dynamic>() ?? {};
    for (final entry in _infoSections.entries) {
      final raw = sections[entry.key];
      if (raw is List) {
        entry.value.text = raw.map((e) => e.toString()).join('\n');
      }
    }
    if (_infoEventTitleCtrl.text.isEmpty) {
      _applyInfoDefaults();
    }
  }

  Future<void> _saveAgenda() async {
    final payload = {
      'event': {
        'id': 'gu-gonne-2026',
        'name': _eventTitle.trim(),
        'venue': _eventVenue.trim(),
        'city': _eventCity.trim(),
        'dates': _eventDates.where((e) => e.trim().isNotEmpty).toList(),
        'room': _eventRoom.trim(),
        'timezone': _eventTimezone.trim(),
      },
      'blocks': _blocks.map((b) => b.toJson()).toList(),
    };
    await _content.doc('agenda').set({'data': payload});
    _show('Agenda salva com sucesso.');
  }

  Future<void> _saveQuiz() async {
    final payload = {
      'quiz': {
        'id': 'gu-gonne-2026',
        'title': _quizTitleCtrl.text.trim(),
        'timeLimitSeconds': int.tryParse(_quizTimeCtrl.text.trim()) ?? 40,
        'shuffleQuestions': _quizShuffleQuestions,
        'shuffleOptions': _quizShuffleOptions,
        'pointsPerCorrect': 10,
        'penaltyPerWrong': 0,
        'showExplanation': _quizShowExplanation,
      },
      'questions': _questions.map((q) => q.toJson()).toList(),
    };
    await _content.doc('quiz').set({'data': payload});
    _show('Quiz salvo com sucesso.');
  }

  Future<void> _saveInfo() async {
    final sections = <String, List<String>>{};
    for (final entry in _infoSections.entries) {
      sections[entry.key] = _lines(entry.value.text);
    }
    final payload = {
      'eventTitle': _infoEventTitleCtrl.text.trim(),
      'sections': sections,
    };
    await _content.doc('info').set(payload);
    _show('Info salva com sucesso.');
  }

  List<String> _lines(String raw) {
    return raw
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  void _addBlock() async {
    final created = await showDialog<_AgendaBlockForm>(
      context: context,
      builder: (_) => const _BlockDialog(),
    );
    if (created == null) return;
    setState(() => _blocks.add(created));
  }

  void _addSession(_AgendaBlockForm block) async {
    final created = await showDialog<_AgendaSessionForm>(
      context: context,
      builder: (_) => const _SessionDialog(),
    );
    if (created == null) return;
    setState(() => block.sessions.add(created));
  }

  void _removeBlock(_AgendaBlockForm block) {
    setState(() => _blocks.remove(block));
  }

  void _removeSession(_AgendaBlockForm block, _AgendaSessionForm session) {
    setState(() => block.sessions.remove(session));
  }

  void _show(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _login() async {
    setState(() => _loginError = null);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
    } catch (e) {
      setState(() => _loginError = 'Falha no login: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (user == null) {
          return _LoginForm(
            emailCtrl: _emailCtrl,
            passwordCtrl: _passwordCtrl,
            error: _loginError,
            onLogin: _login,
          );
        }

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            backgroundColor: const Color(0xFFF2F4F3),
            appBar: AppBar(
              title: const Text('Painel Admin'),
              bottom: const TabBar(
                tabs: [
                  Tab(text: 'Agenda'),
                  Tab(text: 'Quiz'),
                  Tab(text: 'Info'),
                ],
              ),
            ),
            body: _loading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    children: [
                      _AgendaTab(
                        eventTitle: _eventTitle,
                        eventVenue: _eventVenue,
                        eventRoom: _eventRoom,
                        eventCity: _eventCity,
                        eventTimezone: _eventTimezone,
                        eventDates: _eventDates,
                        blocks: _blocks,
                        onEventTitleChanged: (v) => setState(() => _eventTitle = v),
                        onEventVenueChanged: (v) => setState(() => _eventVenue = v),
                        onEventRoomChanged: (v) => setState(() => _eventRoom = v),
                        onEventCityChanged: (v) => setState(() => _eventCity = v),
                        onEventTimezoneChanged: (v) => setState(() => _eventTimezone = v),
                        onEventDatesChanged: (v) => setState(() => _eventDates = _lines(v)),
                        onAddBlock: _addBlock,
                        onRemoveBlock: _removeBlock,
                        onAddSession: _addSession,
                        onRemoveSession: _removeSession,
                        onLoadFromAssets: _loadAgendaFromAssets,
                        onSave: _saveAgenda,
                        error: _error,
                      ),
                      _QuizTab(
                        quizTitleCtrl: _quizTitleCtrl,
                        quizTimeCtrl: _quizTimeCtrl,
                        shuffleQuestions: _quizShuffleQuestions,
                        shuffleOptions: _quizShuffleOptions,
                        showExplanation: _quizShowExplanation,
                        questions: _questions,
                        onShuffleQuestionsChanged: (v) =>
                            setState(() => _quizShuffleQuestions = v),
                        onShuffleOptionsChanged: (v) =>
                            setState(() => _quizShuffleOptions = v),
                        onShowExplanationChanged: (v) =>
                            setState(() => _quizShowExplanation = v),
                        onAddQuestion: () {
                          setState(() => _questions.add(_QuizQuestionForm.empty()));
                        },
                        onRemoveQuestion: (q) {
                          setState(() => _questions.remove(q));
                        },
                        onLoadFromAssets: _loadQuizFromAssets,
                        onSave: _saveQuiz,
                      ),
                      _InfoTab(
                        eventTitleCtrl: _infoEventTitleCtrl,
                        sections: _infoSections,
                        onSave: _saveInfo,
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _AgendaTab extends StatelessWidget {
  final String eventTitle;
  final String eventVenue;
  final String eventRoom;
  final String eventCity;
  final String eventTimezone;
  final List<String> eventDates;
  final List<_AgendaBlockForm> blocks;
  final ValueChanged<String> onEventTitleChanged;
  final ValueChanged<String> onEventVenueChanged;
  final ValueChanged<String> onEventRoomChanged;
  final ValueChanged<String> onEventCityChanged;
  final ValueChanged<String> onEventTimezoneChanged;
  final ValueChanged<String> onEventDatesChanged;
  final VoidCallback onAddBlock;
  final ValueChanged<_AgendaBlockForm> onRemoveBlock;
  final void Function(_AgendaBlockForm) onAddSession;
  final void Function(_AgendaBlockForm, _AgendaSessionForm) onRemoveSession;
  final Future<void> Function() onLoadFromAssets;
  final Future<void> Function() onSave;
  final String? error;

  const _AgendaTab({
    required this.eventTitle,
    required this.eventVenue,
    required this.eventRoom,
    required this.eventCity,
    required this.eventTimezone,
    required this.eventDates,
    required this.blocks,
    required this.onEventTitleChanged,
    required this.onEventVenueChanged,
    required this.onEventRoomChanged,
    required this.onEventCityChanged,
    required this.onEventTimezoneChanged,
    required this.onEventDatesChanged,
    required this.onAddBlock,
    required this.onRemoveBlock,
    required this.onAddSession,
    required this.onRemoveSession,
    required this.onLoadFromAssets,
    required this.onSave,
    required this.error,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        if (error != null) ...[
          Text(error!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 12),
        ],
        _SectionCard(
          title: 'Evento',
          child: Column(
            children: [
              TextFormField(
                initialValue: eventTitle,
                onChanged: onEventTitleChanged,
                decoration: const InputDecoration(labelText: 'Título'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: eventVenue,
                onChanged: onEventVenueChanged,
                decoration: const InputDecoration(labelText: 'Local'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: eventRoom,
                onChanged: onEventRoomChanged,
                decoration: const InputDecoration(labelText: 'Sala'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: eventCity,
                onChanged: onEventCityChanged,
                decoration: const InputDecoration(labelText: 'Cidade'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: eventTimezone,
                onChanged: onEventTimezoneChanged,
                decoration: const InputDecoration(labelText: 'Timezone'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: eventDates.join('\n'),
                onChanged: onEventDatesChanged,
                minLines: 2,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Datas (uma por linha)',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Blocos',
          child: Column(
            children: [
              for (final block in blocks) ...[
                _BlockCard(
                  block: block,
                  onAddSession: () => onAddSession(block),
                  onRemoveBlock: () => onRemoveBlock(block),
                  onRemoveSession: (session) => onRemoveSession(block, session),
                ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: onAddBlock,
                  icon: const Icon(Icons.add),
                  label: const Text('Adicionar bloco'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onLoadFromAssets,
                child: const Text('Carregar base'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: onSave,
                child: const Text('Salvar agenda'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BlockCard extends StatelessWidget {
  final _AgendaBlockForm block;
  final VoidCallback onAddSession;
  final VoidCallback onRemoveBlock;
  final ValueChanged<_AgendaSessionForm> onRemoveSession;

  const _BlockCard({
    required this.block,
    required this.onAddSession,
    required this.onRemoveBlock,
    required this.onRemoveSession,
  });

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: block.label.isEmpty ? 'Bloco' : block.label,
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        onPressed: onRemoveBlock,
      ),
      child: Column(
        children: [
          TextFormField(
            initialValue: block.label,
            onChanged: (v) => block.label = v,
            decoration: const InputDecoration(labelText: 'Título do bloco'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: block.date,
                  onChanged: (v) => block.date = v,
                  decoration: const InputDecoration(labelText: 'Data (AAAA-MM-DD)'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  initialValue: block.start,
                  onChanged: (v) => block.start = v,
                  decoration: const InputDecoration(labelText: 'Início'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  initialValue: block.end,
                  onChanged: (v) => block.end = v,
                  decoration: const InputDecoration(labelText: 'Fim'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: block.dayTitle,
            onChanged: (v) => block.dayTitle = v,
            decoration: const InputDecoration(labelText: 'Título do dia'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: block.coordinator,
                  onChanged: (v) => block.coordinator = v,
                  decoration: const InputDecoration(labelText: 'Coordenador'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  initialValue: block.moderator,
                  onChanged: (v) => block.moderator = v,
                  decoration: const InputDecoration(labelText: 'Moderador'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: block.notes,
            onChanged: (v) => block.notes = v,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Observações'),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Text('Sessões', style: Theme.of(context).textTheme.titleMedium),
          ),
          const SizedBox(height: 8),
          for (final session in block.sessions) ...[
            _SessionCard(
              session: session,
              onRemove: () => onRemoveSession(session),
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              onPressed: onAddSession,
              icon: const Icon(Icons.add),
              label: const Text('Adicionar sessão'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final _AgendaSessionForm session;
  final VoidCallback onRemove;

  const _SessionCard({
    required this.session,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: session.title,
                  onChanged: (v) => session.title = v,
                  decoration: const InputDecoration(labelText: 'Título'),
                ),
              ),
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: session.start,
                  onChanged: (v) => session.start = v,
                  decoration: const InputDecoration(labelText: 'Início'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  initialValue: session.end,
                  onChanged: (v) => session.end = v,
                  decoration: const InputDecoration(labelText: 'Fim'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  initialValue: session.durationMin.toString(),
                  onChanged: (v) => session.durationMin = int.tryParse(v) ?? 0,
                  decoration: const InputDecoration(labelText: 'Duração'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: session.type,
            onChanged: (v) => session.type = v,
            decoration: const InputDecoration(labelText: 'Tipo'),
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: session.speakers.join(', '),
            onChanged: (v) => session.speakers = v
                .split(',')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList(),
            decoration: const InputDecoration(labelText: 'Palestrantes (separados por vírgula)'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Checkbox(
                value: session.sponsor,
                onChanged: (v) => session.sponsor = v ?? false,
              ),
              const Text('Patrocinada'),
            ],
          ),
          const SizedBox(height: 4),
          TextFormField(
            initialValue: session.notes,
            onChanged: (v) => session.notes = v,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Observações'),
          ),
        ],
      ),
    );
  }
}

class _QuizTab extends StatelessWidget {
  final TextEditingController quizTitleCtrl;
  final TextEditingController quizTimeCtrl;
  final bool shuffleQuestions;
  final bool shuffleOptions;
  final bool showExplanation;
  final List<_QuizQuestionForm> questions;
  final ValueChanged<bool> onShuffleQuestionsChanged;
  final ValueChanged<bool> onShuffleOptionsChanged;
  final ValueChanged<bool> onShowExplanationChanged;
  final VoidCallback onAddQuestion;
  final ValueChanged<_QuizQuestionForm> onRemoveQuestion;
  final Future<void> Function() onLoadFromAssets;
  final Future<void> Function() onSave;

  const _QuizTab({
    required this.quizTitleCtrl,
    required this.quizTimeCtrl,
    required this.shuffleQuestions,
    required this.shuffleOptions,
    required this.showExplanation,
    required this.questions,
    required this.onShuffleQuestionsChanged,
    required this.onShuffleOptionsChanged,
    required this.onShowExplanationChanged,
    required this.onAddQuestion,
    required this.onRemoveQuestion,
    required this.onLoadFromAssets,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        _SectionCard(
          title: 'Configuração',
          child: Column(
            children: [
              TextField(
                controller: quizTitleCtrl,
                decoration: const InputDecoration(labelText: 'Título do quiz'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: quizTimeCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Tempo por pergunta (segundos)'),
              ),
              SwitchListTile(
                value: shuffleQuestions,
                onChanged: onShuffleQuestionsChanged,
                title: const Text('Embaralhar perguntas'),
              ),
              SwitchListTile(
                value: shuffleOptions,
                onChanged: onShuffleOptionsChanged,
                title: const Text('Embaralhar opções'),
              ),
              SwitchListTile(
                value: showExplanation,
                onChanged: onShowExplanationChanged,
                title: const Text('Mostrar explicação'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Perguntas',
          child: Column(
            children: [
              for (final q in questions) ...[
                _QuizQuestionCard(
                  question: q,
                  onRemove: () => onRemoveQuestion(q),
                ),
                const SizedBox(height: 10),
              ],
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: onAddQuestion,
                  icon: const Icon(Icons.add),
                  label: const Text('Adicionar pergunta'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onLoadFromAssets,
                child: const Text('Carregar base'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: onSave,
                child: const Text('Salvar quiz'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuizQuestionCard extends StatelessWidget {
  final _QuizQuestionForm question;
  final VoidCallback onRemove;

  const _QuizQuestionCard({
    required this.question,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    if (question.options.isEmpty) {
      question.options = ['Opção 1', 'Opção 2'];
      question.correctIndex = 0;
    }
    return _SectionCard(
      title: question.question.isEmpty ? 'Pergunta' : question.question,
      trailing: IconButton(
        onPressed: onRemove,
        icon: const Icon(Icons.delete_outline),
      ),
      child: Column(
        children: [
          TextFormField(
            initialValue: question.question,
            onChanged: (v) => question.question = v,
            decoration: const InputDecoration(labelText: 'Enunciado'),
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: question.topic,
            onChanged: (v) => question.topic = v,
            decoration: const InputDecoration(labelText: 'Tema'),
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: question.difficulty,
            onChanged: (v) => question.difficulty = v,
            decoration: const InputDecoration(labelText: 'Dificuldade'),
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: question.vignette,
            onChanged: (v) => question.vignette = v,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Vignette'),
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: question.options.join('\n'),
            onChanged: (v) {
              question.options = v
                  .split('\n')
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList();
              if (question.correctIndex >= question.options.length) {
                question.correctIndex = 0;
              }
            },
            minLines: 2,
            maxLines: 6,
            decoration: const InputDecoration(labelText: 'Opções (uma por linha)'),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            value: question.correctIndex,
            items: List.generate(
              question.options.length,
              (i) => DropdownMenuItem(
                value: i,
                child: Text('Opção ${i + 1}'),
              ),
            ),
            onChanged: (v) => question.correctIndex = v ?? 0,
            decoration: const InputDecoration(labelText: 'Resposta correta'),
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: question.explanation,
            onChanged: (v) => question.explanation = v,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Explicação'),
          ),
        ],
      ),
    );
  }
}

class _InfoTab extends StatelessWidget {
  final TextEditingController eventTitleCtrl;
  final Map<String, TextEditingController> sections;
  final Future<void> Function() onSave;

  const _InfoTab({
    required this.eventTitleCtrl,
    required this.sections,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        _SectionCard(
          title: 'Info',
          child: Column(
            children: [
              TextField(
                controller: eventTitleCtrl,
                decoration: const InputDecoration(labelText: 'Título do evento'),
              ),
              const SizedBox(height: 8),
              _MultiLineField(
                label: 'Local (uma linha por item)',
                controller: sections['local']!,
              ),
              const SizedBox(height: 8),
              _MultiLineField(
                label: 'Data (uma linha por item)',
                controller: sections['data']!,
              ),
              const SizedBox(height: 8),
              _MultiLineField(
                label: 'Duração (uma linha por item)',
                controller: sections['duracao']!,
              ),
              const SizedBox(height: 8),
              _MultiLineField(
                label: 'Sobre o GONNE (uma linha por item)',
                controller: sections['sobre']!,
              ),
              const SizedBox(height: 8),
              _MultiLineField(
                label: 'Realização (uma linha por item)',
                controller: sections['realizacao']!,
              ),
              const SizedBox(height: 8),
              _MultiLineField(
                label: 'Patrocinadores (uma linha por item)',
                controller: sections['patrocinadores']!,
              ),
              const SizedBox(height: 8),
              _MultiLineField(
                label: 'Contato (uma linha por item)',
                controller: sections['contato']!,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton(
            onPressed: onSave,
            child: const Text('Salvar info'),
          ),
        ),
      ],
    );
  }
}

class _MultiLineField extends StatelessWidget {
  final String label;
  final TextEditingController controller;

  const _MultiLineField({
    required this.label,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      minLines: 2,
      maxLines: 5,
      decoration: InputDecoration(labelText: label),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailing;

  const _SectionCard({
    required this.title,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

class _LoginForm extends StatelessWidget {
  final TextEditingController emailCtrl;
  final TextEditingController passwordCtrl;
  final String? error;
  final VoidCallback onLogin;

  const _LoginForm({
    required this.emailCtrl,
    required this.passwordCtrl,
    required this.error,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F3),
      appBar: AppBar(title: const Text('Admin Login')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          TextField(
            controller: emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'E-mail'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: passwordCtrl,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Senha'),
          ),
          if (error != null) ...[
            const SizedBox(height: 10),
            Text(error!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: onLogin,
              child: const Text('Entrar'),
            ),
          ),
        ],
      ),
    );
  }
}

class _AgendaBlockForm {
  String id;
  String label;
  String date;
  String start;
  String end;
  String dayTitle;
  String coordinator;
  String moderator;
  String notes;
  List<_AgendaSessionForm> sessions;

  _AgendaBlockForm({
    required this.id,
    required this.label,
    required this.date,
    required this.start,
    required this.end,
    required this.dayTitle,
    required this.coordinator,
    required this.moderator,
    required this.notes,
    required this.sessions,
  });

  factory _AgendaBlockForm.fromJson(Map<String, dynamic> json) {
    final sessions = (json['sessions'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    return _AgendaBlockForm(
      id: json['id']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      start: json['start']?.toString() ?? '',
      end: json['end']?.toString() ?? '',
      dayTitle: json['dayTitle']?.toString() ?? '',
      coordinator: json['coordinator']?.toString() ?? '',
      moderator: json['moderator']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
      sessions: sessions.map(_AgendaSessionForm.fromJson).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id.trim(),
      'label': label.trim(),
      'date': date.trim(),
      'start': start.trim(),
      'end': end.trim(),
      'dayTitle': dayTitle.trim(),
      'coordinator': coordinator.trim(),
      'moderator': moderator.trim(),
      'notes': notes.trim(),
      'sessions': sessions.map((s) => s.toJson()).toList(),
    };
  }
}

class _AgendaSessionForm {
  String id;
  String start;
  String end;
  int durationMin;
  String type;
  String title;
  List<String> speakers;
  bool sponsor;
  String notes;

  _AgendaSessionForm({
    required this.id,
    required this.start,
    required this.end,
    required this.durationMin,
    required this.type,
    required this.title,
    required this.speakers,
    required this.sponsor,
    required this.notes,
  });

  factory _AgendaSessionForm.fromJson(Map<String, dynamic> json) {
    return _AgendaSessionForm(
      id: json['id']?.toString() ?? '',
      start: json['start']?.toString() ?? '',
      end: json['end']?.toString() ?? '',
      durationMin: (json['durationMin'] as num?)?.toInt() ?? 0,
      type: json['type']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      speakers: (json['speakers'] as List?)?.map((e) => e.toString()).toList() ?? [],
      sponsor: json['sponsor'] as bool? ?? false,
      notes: json['notes']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id.trim(),
      'start': start.trim(),
      'end': end.trim(),
      'durationMin': durationMin,
      'type': type.trim(),
      'title': title.trim(),
      'speakers': speakers,
      'sponsor': sponsor,
      'notes': notes.trim(),
    };
  }
}

class _QuizQuestionForm {
  String id;
  String topic;
  String difficulty;
  String vignette;
  String question;
  List<String> options;
  int correctIndex;
  String explanation;

  _QuizQuestionForm({
    required this.id,
    required this.topic,
    required this.difficulty,
    required this.vignette,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  factory _QuizQuestionForm.fromJson(Map<String, dynamic> json) {
    return _QuizQuestionForm(
      id: json['id']?.toString() ?? '',
      topic: json['topic']?.toString() ?? '',
      difficulty: json['difficulty']?.toString() ?? 'medium',
      vignette: json['vignette']?.toString() ?? '',
      question: json['question']?.toString() ?? '',
      options: (json['options'] as List?)?.map((e) => e.toString()).toList() ?? [],
      correctIndex: (json['correctIndex'] as num?)?.toInt() ?? 0,
      explanation: json['explanation']?.toString() ?? '',
    );
  }

  factory _QuizQuestionForm.empty() {
    return _QuizQuestionForm(
      id: 'q${DateTime.now().millisecondsSinceEpoch}',
      topic: '',
      difficulty: 'medium',
      vignette: '',
      question: '',
      options: ['Opção 1', 'Opção 2'],
      correctIndex: 0,
      explanation: '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id.trim(),
      'topic': topic.trim(),
      'difficulty': difficulty.trim(),
      'vignette': vignette.trim(),
      'question': question.trim(),
      'options': options,
      'correctIndex': correctIndex,
      'explanation': explanation.trim(),
    };
  }
}

class _BlockDialog extends StatefulWidget {
  const _BlockDialog();

  @override
  State<_BlockDialog> createState() => _BlockDialogState();
}

class _BlockDialogState extends State<_BlockDialog> {
  final _labelCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _startCtrl = TextEditingController();
  final _endCtrl = TextEditingController();

  @override
  void dispose() {
    _labelCtrl.dispose();
    _dateCtrl.dispose();
    _startCtrl.dispose();
    _endCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Novo bloco'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _labelCtrl,
            decoration: const InputDecoration(labelText: 'Título'),
          ),
          TextField(
            controller: _dateCtrl,
            decoration: const InputDecoration(labelText: 'Data (AAAA-MM-DD)'),
          ),
          TextField(
            controller: _startCtrl,
            decoration: const InputDecoration(labelText: 'Início'),
          ),
          TextField(
            controller: _endCtrl,
            decoration: const InputDecoration(labelText: 'Fim'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            final block = _AgendaBlockForm(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              label: _labelCtrl.text.trim(),
              date: _dateCtrl.text.trim(),
              start: _startCtrl.text.trim(),
              end: _endCtrl.text.trim(),
              dayTitle: '',
              coordinator: '',
              moderator: '',
              notes: '',
              sessions: [],
            );
            Navigator.of(context).pop(block);
          },
          child: const Text('Adicionar'),
        ),
      ],
    );
  }
}

class _SessionDialog extends StatefulWidget {
  const _SessionDialog();

  @override
  State<_SessionDialog> createState() => _SessionDialogState();
}

class _SessionDialogState extends State<_SessionDialog> {
  final _titleCtrl = TextEditingController();
  final _startCtrl = TextEditingController();
  final _endCtrl = TextEditingController();
  final _durationCtrl = TextEditingController(text: '10');

  @override
  void dispose() {
    _titleCtrl.dispose();
    _startCtrl.dispose();
    _endCtrl.dispose();
    _durationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nova sessão'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(labelText: 'Título'),
          ),
          TextField(
            controller: _startCtrl,
            decoration: const InputDecoration(labelText: 'Início'),
          ),
          TextField(
            controller: _endCtrl,
            decoration: const InputDecoration(labelText: 'Fim'),
          ),
          TextField(
            controller: _durationCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Duração (min)'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            final session = _AgendaSessionForm(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              start: _startCtrl.text.trim(),
              end: _endCtrl.text.trim(),
              durationMin: int.tryParse(_durationCtrl.text.trim()) ?? 0,
              type: '',
              title: _titleCtrl.text.trim(),
              speakers: [],
              sponsor: false,
              notes: '',
            );
            Navigator.of(context).pop(session);
          },
          child: const Text('Adicionar'),
        ),
      ],
    );
  }
}
