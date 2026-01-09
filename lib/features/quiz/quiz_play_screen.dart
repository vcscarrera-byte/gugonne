import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'engine/quiz_models.dart';
import 'quiz_result_screen.dart';

class QuizPlayScreen extends StatefulWidget {
  final QuizData data;
  const QuizPlayScreen({super.key, required this.data});

  @override
  State<QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends State<QuizPlayScreen> {
  late QuizConfig cfg;
  late List<QuizQuestion> questions;

  int idx = 0;
  int score = 0;

  int secondsLeft = 0;
  Timer? timer;

  int? selectedIndex;
  bool locked = false;

  final List<Map<String, dynamic>> answers = [];

  @override
  void initState() {
    super.initState();
    cfg = widget.data.config;

    questions = List<QuizQuestion>.from(widget.data.questions);
    if (cfg.shuffleQuestions) {
      questions.shuffle(Random());
    }
    _startQuestion();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _startQuestion() {
    timer?.cancel();
    setState(() {
      selectedIndex = null;
      locked = false;
      secondsLeft = cfg.timeLimitSeconds;
    });

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (secondsLeft <= 1) {
        t.cancel();
        _lockAnswer(timeout: true);
      } else {
        setState(() => secondsLeft -= 1);
      }
    });
  }

  void _select(int i) {
    if (locked) return;
    setState(() => selectedIndex = i);
  }

  void _lockAnswer({bool timeout = false}) {
    if (locked) return;
    timer?.cancel();

    final q = questions[idx];
    final picked = selectedIndex;
    final isCorrect = (!timeout && picked != null && picked == q.correctIndex);

    if (isCorrect) {
      score += cfg.pointsPerCorrect;
    } else if (!timeout && picked != null) {
      score -= cfg.penaltyPerWrong;
      if (score < 0) score = 0;
    }

    answers.add({
      'id': q.id,
      'pickedIndex': picked,
      'correctIndex': q.correctIndex,
      'timeout': timeout,
      'isCorrect': isCorrect,
      'topic': q.topic,
      'difficulty': q.difficulty,
    });

    setState(() => locked = true);
  }

  void _next() {
    if (!locked) {
      _lockAnswer(timeout: false);
      return;
    }

    if (idx >= questions.length - 1) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => QuizResultScreen(
            title: cfg.title,
            score: score,
            total: questions.length * cfg.pointsPerCorrect,
            answers: answers,
            data: widget.data,
          ),
        ),
      );
      return;
    }

    setState(() => idx += 1);
    _startQuestion();
  }

  @override
  Widget build(BuildContext context) {
    final q = questions[idx];
    final totalSeconds = cfg.timeLimitSeconds == 0 ? 1 : cfg.timeLimitSeconds;
    final progress = secondsLeft / totalSeconds;

    final order = List.generate(q.options.length, (i) => i);
    if (cfg.shuffleOptions) {
      order.shuffle(Random(q.id.hashCode)); // shuffle estável por pergunta
    }

    final totalQ = questions.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF2F4F3),
        elevation: 0,
        title: const Text('Quiz'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Text('${idx + 1}/$totalQ',
                  style: const TextStyle(fontWeight: FontWeight.w900)),
            ),
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Row(
            children: [
              Text(
                'Pergunta ${idx + 1} de $totalQ',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                'Pontuação: $score',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: (idx + 1) / totalQ,
              minHeight: 6,
              backgroundColor: Colors.black12,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2F66FF)),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 54,
                    height: 54,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 6,
                      backgroundColor: Colors.black12,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        progress < 0.25
                            ? Colors.redAccent
                            : const Color(0xFF0B4D4C),
                      ),
                    ),
                  ),
                  Text(
                    '$secondsLeft',
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TopicChip(topic: q.topic),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (q.vignette.isNotEmpty) ...[
            _QuizCard(
              child: Text(
                q.vignette,
                style: TextStyle(color: Colors.black.withOpacity(0.75)),
              ),
            ),
            const SizedBox(height: 12),
          ],
          _QuizCard(
            child: Text(
              q.question,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: 12),
          ...order.map((origIdx) {
            final label = q.options[origIdx];
            final isPicked = selectedIndex == origIdx;
            final isCorrect = locked && origIdx == q.correctIndex;
            final isWrongPicked = locked && isPicked && origIdx != q.correctIndex;

            return _OptionTile(
              text: label,
              selected: isPicked,
              correct: isCorrect,
              wrong: isWrongPicked,
              locked: locked,
              onTap: () => _select(origIdx),
            );
          }),
          if (locked && cfg.showExplanation && q.explanation.isNotEmpty) ...[
            const SizedBox(height: 10),
            _QuizCard(
              child: Text(
                q.explanation,
                style: TextStyle(color: Colors.black.withOpacity(0.75)),
              ),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: _next,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0B4D4C),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(
                locked ? (idx == totalQ - 1 ? 'Ver resultado' : 'Próxima') : 'Confirmar',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Pontuação: $score',
            style: TextStyle(color: Colors.black.withOpacity(0.60)),
          ),
        ],
      ),
    );
  }
}

class _TopicChip extends StatelessWidget {
  final String topic;
  const _TopicChip({required this.topic});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE7EEEC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        children: [
          const Icon(Icons.local_offer_outlined, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              topic.isEmpty ? 'Tema' : topic,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizCard extends StatelessWidget {
  final Widget child;
  const _QuizCard({required this.child});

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
      child: child,
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String text;
  final bool selected;
  final bool correct;
  final bool wrong;
  final bool locked;
  final VoidCallback onTap;

  const _OptionTile({
    required this.text,
    required this.selected,
    required this.correct,
    required this.wrong,
    required this.locked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color border = Colors.black12;
    Color bg = Colors.white;

    if (selected) {
      border = const Color(0xFF0B4D4C);
      bg = const Color(0xFFDCEDEA);
    }
    if (correct) {
      border = Colors.green;
      bg = Colors.green.withOpacity(0.12);
    }
    if (wrong) {
      border = Colors.redAccent;
      bg = Colors.redAccent.withOpacity(0.12);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: locked ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(
                  correct
                      ? Icons.check_circle_rounded
                      : wrong
                          ? Icons.cancel_rounded
                          : selected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
