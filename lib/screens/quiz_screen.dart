import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/widgets.dart';
import '../models/models.dart';
import '../core/theme/app_theme.dart';
import '../providers/providers.dart';

class QuizScreen extends ConsumerStatefulWidget {
  final Subject subject;
  final Difficulty difficulty;

  const QuizScreen({
    super.key,
    required this.subject,
    required this.difficulty,
  });

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  late AnimationController _feedbackController;
  late Animation<double> _feedbackAnim;
  bool _feedbackVisible = false;

  @override
  void initState() {
    super.initState();
    _feedbackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _feedbackAnim = CurvedAnimation(
      parent: _feedbackController,
      curve: Curves.easeOutBack,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(quizProvider.notifier)
          .startQuiz(widget.subject, widget.difficulty);
      _startTimer();
    });
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final state = ref.read(quizProvider);
      if (state == null || state.answered) return;
      ref.read(quizProvider.notifier).tickTimer();
    });
  }

  void _onAnswer(int index) {
    _timer?.cancel();
    ref.read(quizProvider.notifier).selectAnswer(index);
    _showFeedback();
  }

  void _showFeedback() {
    setState(() => _feedbackVisible = true);
    _feedbackController.forward(from: 0);
  }

  void _hideFeedback() {
    _feedbackController.reverse().then((_) {
      if (!mounted) return;
      setState(() => _feedbackVisible = false);
      final state = ref.read(quizProvider);
      if (state?.finished == true) {
        final result = ref.read(quizProvider.notifier).buildResult();
        if (result != null) {
          Navigator.of(context)
              .pushReplacementNamed('/result', arguments: result);
        }
      } else {
        ref.read(quizProvider.notifier).nextQuestion();
        _startTimer();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(quizProvider);

    if (quizState == null) {
      return const Scaffold(
        backgroundColor: AppTheme.bgDeep,
        body: Center(child: CircularProgressIndicator(color: AppTheme.accent)),
      );
    }

    final q = quizState.currentQuestion;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: progresso + timer
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Pergunta ${quizState.currentIndex + 1} de ${quizState.totalQuestions}',
                          style: AppText.bodyMuted,
                        ),
                        QuizTimerWidget(
                          seconds: quizState.timerSeconds,
                          maxSeconds: widget.difficulty.timerSeconds,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Barra de progresso
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: quizState.progress,
                        backgroundColor: AppTheme.bgCard,
                        valueColor:
                            const AlwaysStoppedAnimation(AppTheme.purple),
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Card da pergunta
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.bgCard,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${q.subject.label} • ${q.difficulty.label}',
                            style: AppText.label,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            q.text,
                            style: AppText.heading3
                                .copyWith(fontSize: 17, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Opções
                    Expanded(
                      child: ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: q.options.length,
                        itemBuilder: (_, i) {
                          OptionState optState = OptionState.idle;
                          if (quizState.answered) {
                            if (i == q.correctIndex) {
                              optState = OptionState.correct;
                            } else if (i == quizState.selectedAnswer) {
                              optState = OptionState.wrong;
                            } else {
                              optState = OptionState.disabled;
                            }
                          }
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: OptionButton(
                              label: q.options[i],
                              index: i,
                              state: optState,
                              onTap: quizState.answered ? null : () => _onAnswer(i),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // ── Overlay de feedback ──────────────────────────────
              if (_feedbackVisible)
                Positioned.fill(
                  child: GestureDetector(
                    onTap: _hideFeedback,
                    child: Container(
                      color: const Color(0xDD0A0632),
                      child: Center(
                        child: ScaleTransition(
                          scale: _feedbackAnim,
                          child: _FeedbackPanel(
                            isCorrect: quizState.selectedAnswer ==
                                quizState.currentQuestion.correctIndex,
                            explanation:
                                quizState.currentQuestion.explanation,
                            xpGained: quizState.selectedAnswer ==
                                    quizState.currentQuestion.correctIndex
                                ? widget.difficulty.xpPerCorrect
                                : 0,
                            onNext: _hideFeedback,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedbackPanel extends StatelessWidget {
  final bool isCorrect;
  final String explanation;
  final int xpGained;
  final VoidCallback onNext;

  const _FeedbackPanel({
    required this.isCorrect,
    required this.explanation,
    required this.xpGained,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 28),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isCorrect
              ? AppTheme.success.withOpacity(0.5)
              : AppTheme.error.withOpacity(0.5),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(isCorrect ? '✅' : '❌', style: const TextStyle(fontSize: 56)),
          const SizedBox(height: 10),
          Text(
            isCorrect ? 'Correto!' : 'Quase lá!',
            style: AppText.heading2.copyWith(
              color: isCorrect ? AppTheme.success : AppTheme.error,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            explanation,
            style: AppText.bodyMuted,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          if (isCorrect)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.accent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '+$xpGained XP',
                style: AppText.heading3.copyWith(color: AppTheme.accent),
              ),
            ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onNext,
              child: const Text('Próxima →'),
            ),
          ),
        ],
      ),
    );
  }
}
