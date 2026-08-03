import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../data/question_bank.dart';
import '../services/local_profile_service.dart';

// ─────────────────────────────────────────────
//  PROVIDERS
//  A classe de serviço (LocalProfileService, cadastro/progresso local em
//  SharedPreferences) mora em services/local_profile_service.dart. Ela era
//  antes chamada "AuthService" e definida aqui mesmo, com o mesmo nome da
//  classe AuthService de services/auth_service.dart (login via Firebase) —
//  duas responsabilidades diferentes disputando o mesmo nome em arquivos
//  diferentes. Foi renomeada e movida para eliminar a ambiguidade.
// ─────────────────────────────────────────────
final localProfileServiceProvider =
    Provider<LocalProfileService>((ref) => LocalProfileService());

// ─────────────────────────────────────────────
//  RANKING — keepAlive para não reler entre telas
// ─────────────────────────────────────────────
final rankingProvider = FutureProvider<List<RankingEntry>>((ref) async {
  ref.keepAlive();

  final snapshot = await FirebaseFirestore.instance.collection('users').get();

  final Map<String, int> escolaXP = {};
  final Map<String, int> escolaAlunos = {};

  for (final doc in snapshot.docs) {
    final data = doc.data();

    final escola = (data['school'] ?? '').toString().trim();

    if (escola.isEmpty) continue;

    final xp = (data['xp'] ?? 0) as int;

    escolaXP[escola] = (escolaXP[escola] ?? 0) + xp;
    escolaAlunos[escola] = (escolaAlunos[escola] ?? 0) + 1;
  }

  final ranking = escolaXP.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  return List.generate(
    ranking.length,
    (index) {
      final escola = ranking[index].key;

      return RankingEntry(
        schoolName: escola,
        totalPoints: ranking[index].value,
        studentCount: escolaAlunos[escola] ?? 0,
        position: index + 1,
      );
    },
  );
});

// ─────────────────────────────────────────────
//  QUIZ STATE
// ─────────────────────────────────────────────
class QuizState {
  final List<Question> questions;
  final int currentIndex;
  final int? selectedAnswer;
  final bool answered;
  final int timerSeconds;
  final int correctCount;

  const QuizState({
    required this.questions,
    required this.currentIndex,
    this.selectedAnswer,
    this.answered = false,
    required this.timerSeconds,
    this.correctCount = 0,
  });

  Question get currentQuestion => questions[currentIndex];
  int get totalQuestions => questions.length;
  double get progress =>
      totalQuestions == 0 ? 0 : currentIndex / totalQuestions;
  bool get finished => answered && currentIndex >= totalQuestions - 1;

  QuizState copyWith({
    int? currentIndex,
    int? selectedAnswer,
    bool? answered,
    int? timerSeconds,
    int? correctCount,
  }) {
    return QuizState(
      questions: questions,
      currentIndex: currentIndex ?? this.currentIndex,
      selectedAnswer: selectedAnswer ?? this.selectedAnswer,
      answered: answered ?? this.answered,
      timerSeconds: timerSeconds ?? this.timerSeconds,
      correctCount: correctCount ?? this.correctCount,
    );
  }
}

class QuizNotifier extends StateNotifier<QuizState?> {
  Subject? _subject;
  Difficulty? _difficulty;

  QuizNotifier() : super(null);

  void startQuiz(Subject subject, Difficulty difficulty) {
    _subject = subject;
    _difficulty = difficulty;
    final questions = QuestionBank.forSubjectAndDifficulty(subject, difficulty);
    state = QuizState(
      questions: questions.take(5).toList(),
      currentIndex: 0,
      timerSeconds: difficulty.timerSeconds,
    );
  }

  void tickTimer() {
    final s = state;
    if (s == null || s.answered) return;
    if (s.timerSeconds <= 1) {
      state = s.copyWith(answered: true, selectedAnswer: -1);
    } else {
      state = s.copyWith(timerSeconds: s.timerSeconds - 1);
    }
  }

  void selectAnswer(int index) {
    final s = state;
    if (s == null || s.answered) return;
    final isCorrect = index == s.currentQuestion.correctIndex;
    state = s.copyWith(
      answered: true,
      selectedAnswer: index,
      correctCount: s.correctCount + (isCorrect ? 1 : 0),
    );
  }

  void nextQuestion() {
    final s = state;
    if (s == null) return;
    state = QuizState(
      questions: s.questions,
      currentIndex: s.currentIndex + 1,
      timerSeconds: _difficulty!.timerSeconds,
      correctCount: s.correctCount,
    );
  }

  QuizResult? buildResult() {
    final s = state;
    if (s == null || _subject == null || _difficulty == null) return null;
    return QuizResult(
      subject: _subject!,
      difficulty: _difficulty!,
      totalQuestions: s.totalQuestions,
      correctAnswers: s.correctCount,
      xpEarned: s.correctCount * _difficulty!.xpPerCorrect,
      completedAt: DateTime.now(),
    );
  }
}

final quizProvider = StateNotifierProvider<QuizNotifier, QuizState?>((ref) {
  return QuizNotifier();
});
