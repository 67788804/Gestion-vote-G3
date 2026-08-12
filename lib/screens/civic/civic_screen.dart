import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/app_provider.dart';
import '../../models/models.dart';

class CivicScreen extends StatelessWidget {
  const CivicScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final lessons = p.lessons;
    final completed = p.lessonsCompleted;
    final totalPoints = p.civicPoints;

    return Scaffold(
      backgroundColor: AppColors.fond,
      appBar: AppBar(
        title: const Text('Éducation civique'),
        backgroundColor: AppColors.vert,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.gradientVert,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                const Icon(Icons.school, color: Colors.white, size: 36),
                const SizedBox(height: 8),
                const Text(
                  'Devenez un citoyen éclairé',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$totalPoints points · ${completed.length}/${lessons.length} leçons',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: lessons.isEmpty
                        ? 0
                        : completed.length / lessons.length,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Modules d\'apprentissage'),
          const SizedBox(height: 10),
          ...lessons.map((l) {
            final done = completed.contains(l.id);
            return _LessonCard(
              lesson: l,
              done: done,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => LessonDetailScreen(lesson: l),
                ),
              ),
            );
          }),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  final CivicLesson lesson;
  final bool done;
  final VoidCallback onTap;

  const _LessonCard({
    required this.lesson,
    required this.done,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: done
              ? Border.all(color: AppColors.vert.withValues(alpha: 0.4))
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: done ? AppColors.vertClair : AppColors.rougeClair,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                done ? Icons.menu_book : Icons.menu_book_outlined,
                color: done ? AppColors.vert : AppColors.rouge,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lesson.titre,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      _Tag(lesson.categorie, AppColors.vert),
                      const SizedBox(width: 6),
                      Text('${lesson.dureeMinutes} min',
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.grisFonce)),
                      const SizedBox(width: 6),
                      Text('+${lesson.points} pts',
                          style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.or,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              done ? Icons.check_circle : Icons.play_circle_outline,
              color: done ? AppColors.vert : AppColors.rouge,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  const _Tag(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 10, color: color, fontWeight: FontWeight.w700)),
    );
  }
}

class LessonDetailScreen extends StatefulWidget {
  final CivicLesson lesson;
  const LessonDetailScreen({super.key, required this.lesson});

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  int _quizIndex = -1;
  final Map<int, int> _answers = {};
  bool _submitted = false;

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final p = context.watch<AppProvider>();
    final done = p.lessonsCompleted.contains(lesson.id);

    return Scaffold(
      backgroundColor: AppColors.fond,
      appBar: AppBar(
        title: Text(lesson.titre),
        backgroundColor: AppColors.vert,
      ),
      body: _quizIndex < 0
          ? _buildContent(lesson, done)
          : _buildQuiz(lesson, p),
    );
  }

  Widget _buildContent(CivicLesson lesson, bool done) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.vertClair,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.menu_book, color: AppColors.vert),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lesson.titre,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  Text(
                    '${lesson.categorie} · ${lesson.dureeMinutes} min · ${lesson.points} points',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.grisFonce),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          lesson.contenu,
          style: const TextStyle(
            fontSize: 15,
            height: 1.6,
            color: AppColors.grisTexte,
          ),
        ),
        const SizedBox(height: 28),
        if (lesson.quiz.isNotEmpty && !done)
          NationalButton(
            label: 'Passer le quiz (+${lesson.points} pts)',
            icon: Icons.quiz,
            isGreen: true,
            onPressed: () => setState(() => _quizIndex = 0),
          )
        else if (done)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.vertClair,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.emoji_events, color: AppColors.vert, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Leçon terminée. Points déjà attribués.',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, color: AppColors.vert),
                  ),
                ),
              ],
            ),
          )
        else
          NationalButton(
            label: 'Marquer comme lu',
            icon: Icons.check,
            isGreen: true,
            onPressed: () {
              context
                  .read<AppProvider>()
                  .completeLesson(lesson.id, lesson.points);
              Navigator.pop(context);
            },
          ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildQuiz(CivicLesson lesson, AppProvider p) {
    if (_submitted) {
      int correct = 0;
      for (var i = 0; i < lesson.quiz.length; i++) {
        if (_answers[i] == lesson.quiz[i].bonneReponse) correct++;
      }
      final score = correct / lesson.quiz.length;
      final passed = score >= 0.5;

      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                passed ? Icons.check_circle : Icons.refresh,
                size: 64,
                color: passed ? AppColors.vert : AppColors.rouge,
              ),
              const SizedBox(height: 16),
              Text(
                passed ? 'Bravo !' : 'Continuez à apprendre',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: passed ? AppColors.vert : AppColors.rouge,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$correct / ${lesson.quiz.length} bonnes réponses',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              NationalButton(
                label: passed
                    ? 'Réclamer ${lesson.points} points'
                    : 'Relire la leçon',
                isGreen: passed,
                onPressed: () {
                  if (passed) {
                    p.completeLesson(lesson.id, lesson.points);
                  }
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      );
    }

    final q = lesson.quiz[_quizIndex];
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Question ${_quizIndex + 1}/${lesson.quiz.length}',
            style: const TextStyle(
                color: AppColors.vert,
                fontWeight: FontWeight.w700,
                fontSize: 13),
          ),
          const SizedBox(height: 12),
          Text(
            q.question,
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.w700, height: 1.3),
          ),
          const SizedBox(height: 24),
          ...q.options.asMap().entries.map((e) {
            final selected = _answers[_quizIndex] == e.key;
            return GestureDetector(
              onTap: () => setState(() => _answers[_quizIndex] = e.key),
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: selected ? AppColors.vertClair : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected ? AppColors.vert : Colors.grey.shade300,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: selected ? AppColors.vert : AppColors.grisFonce,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(e.value,
                          style: TextStyle(
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          )),
                    ),
                  ],
                ),
              ),
            );
          }),
          const Spacer(),
          NationalButton(
            label: _quizIndex < lesson.quiz.length - 1
                ? 'Question suivante'
                : 'Voir les résultats',
            isGreen: true,
            onPressed: _answers[_quizIndex] == null
                ? null
                : () {
                    if (_quizIndex < lesson.quiz.length - 1) {
                      setState(() => _quizIndex++);
                    } else {
                      setState(() => _submitted = true);
                    }
                  },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
