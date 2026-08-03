import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/widgets.dart';
import '../models/models.dart';
import '../core/theme/app_theme.dart';
import '../providers/providers.dart';
import '../services/sound_service.dart';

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
      // CORREÇÃO — quando o tempo se esgota, tickTimer() marca
      // answered = true (sem resposta selecionada), mas nada disparava o
      // modal de feedback: as opções ficavam desabilitadas e a tela
      // travava sem explicação nem botão para avançar. Agora, assim que o
      // tempo acaba, o mesmo fluxo de feedback usado ao responder é
      // acionado.
      final updated = ref.read(quizProvider);
      if (updated != null && updated.answered && !_feedbackVisible) {
        _timer?.cancel();
        _scheduleFeedback();
      }
    });
  }

  // CORREÇÃO — antes o modal de feedback (quase opaco, cobre a tela toda)
  // aparecia no mesmo frame em que a opção era marcada como certa/errada.
  // Resultado: o usuário nunca chegava a ver o verde/vermelho nas opções,
  // só o ✅/❌ genérico do modal — daí a sensação de "muito rápido".
  // Agora há uma pequena pausa (options ficam visíveis e coloridas) antes
  // do modal subir.
  static const _revealDelay = Duration(milliseconds: 1500);

  void _onAnswer(int index) {
    _timer?.cancel();
    final correctIndex = ref.read(quizProvider)!.currentQuestion.correctIndex;
    SoundService.instance
        .tocar(index == correctIndex ? SomTipo.acerto : SomTipo.erro);
    ref.read(quizProvider.notifier).selectAnswer(index);
    _scheduleFeedback();
  }

  void _scheduleFeedback() {
    Future.delayed(_revealDelay, () {
      if (!mounted) return;
      _showFeedback();
    });
  }

  void _showFeedback() {
    if (!mounted) return;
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
                              onTap: quizState.answered
                                  ? null
                                  : () => _onAnswer(i),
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
                            explanation: quizState.currentQuestion.explanation,
                            correctAnswerLabel:
                                quizState.currentQuestion.options[
                                    quizState.currentQuestion.correctIndex],
                            timedOut: quizState.selectedAnswer == -1,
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
  final String correctAnswerLabel;
  final bool timedOut;
  final int xpGained;
  final VoidCallback onNext;

  const _FeedbackPanel({
    required this.isCorrect,
    required this.explanation,
    required this.correctAnswerLabel,
    required this.timedOut,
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
            isCorrect
                ? 'Correto!'
                : (timedOut ? 'Tempo esgotado!' : 'Quase lá!'),
            style: AppText.heading2.copyWith(
              color: isCorrect ? AppTheme.success : AppTheme.error,
            ),
          ),
          // CORREÇÃO — quando o usuário errava (ou o tempo acabava), o
          // modal só mostrava a explicação genérica da pergunta, sem
          // repetir qual era a resposta certa. Como o modal cobre a lista
          // de opções, isso deixava a informação mais importante escondida.
          // Agora a resposta correta aparece de forma explícita aqui.
          if (!isCorrect) ...[
            const SizedBox(height: 6),
            Text(
              'Resposta certa: $correctAnswerLabel',
              style: AppText.body.copyWith(
                color: AppTheme.success,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 8),
          Text(
            explanation,
            style: AppText.bodyMuted,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          if (isCorrect)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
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
              onPressed: () {
                SoundService.instance.tocar(SomTipo.clique);
                onNext();
              },
              child: const Text('Próxima →'),
            ),
          ),
        ],
      ),
    );
  }
}
