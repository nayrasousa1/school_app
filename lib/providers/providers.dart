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
  ref.keepAlive(); // mantém o cache ao navegar entre HomeScreen e RankingScreen
  return const [
    RankingEntry(schoolName: 'E. M. Gonçalves Dias',   totalPoints: 3240, studentCount: 28, position: 1),
    RankingEntry(schoolName: 'E. E. Dep. José Sarney', totalPoints: 2980, studentCount: 24, position: 2),
    RankingEntry(schoolName: 'E. M. João Lisboa',      totalPoints: 2510, studentCount: 21, position: 3),
    RankingEntry(schoolName: 'E. M. Marly Sarney',     totalPoints: 1990, studentCount: 18, position: 4),
    RankingEntry(schoolName: 'E. M. Castro Alves',     totalPoints: 1740, studentCount: 16, position: 5),
    RankingEntry(schoolName: 'E. M. Tiradentes',       totalPoints: 1320, studentCount: 14, position: 6),
    RankingEntry(schoolName: 'E. M. Coelho Neto',      totalPoints:  980, studentCount: 11, position: 7),
    RankingEntry(schoolName: 'E. M. Viriato Corrêa',   totalPoints:  760, studentCount:  9, position: 8),
  ];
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
  double get progress => totalQuestions == 0 ? 0 : currentIndex / totalQuestions;
  bool get finished => answered && currentIndex >= totalQuestions - 1;

  QuizState copyWith({
    int? currentIndex,
    int? selectedAnswer,
    bool? answered,
    int? timerSeconds,
    int? correctCount,
  }) {
    return QuizState(
      questions:      questions,
      currentIndex:   currentIndex   ?? this.currentIndex,
      selectedAnswer: selectedAnswer ?? this.selectedAnswer,
      answered:       answered       ?? this.answered,
      timerSeconds:   timerSeconds   ?? this.timerSeconds,
      correctCount:   correctCount   ?? this.correctCount,
    );
  }
}

class QuizNotifier extends StateNotifier<QuizState?> {
  Subject?    _subject;
  Difficulty? _difficulty;

  QuizNotifier() : super(null);

  void startQuiz(Subject subject, Difficulty difficulty) {
    _subject    = subject;
    _difficulty = difficulty;
    final questions = QuestionBank.forSubjectAndDifficulty(subject, difficulty);
    state = QuizState(
      questions:    questions.take(5).toList(),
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
      answered:       true,
      selectedAnswer: index,
      correctCount:   s.correctCount + (isCorrect ? 1 : 0),
    );
  }

  void nextQuestion() {
    final s = state;
    if (s == null) return;
    state = QuizState(
      questions:    s.questions,
      currentIndex: s.currentIndex + 1,
      timerSeconds: _difficulty!.timerSeconds,
      correctCount: s.correctCount,
    );
  }

  QuizResult? buildResult() {
    final s = state;
    if (s == null || _subject == null || _difficulty == null) return null;
    return QuizResult(
      subject:        _subject!,
      difficulty:     _difficulty!,
      totalQuestions: s.totalQuestions,
      correctAnswers: s.correctCount,
      xpEarned:       s.correctCount * _difficulty!.xpPerCorrect,
      completedAt:    DateTime.now(),
    );
  }
}

final quizProvider = StateNotifierProvider<QuizNotifier, QuizState?>((ref) {
  return QuizNotifier();
});
