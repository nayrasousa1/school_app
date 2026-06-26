import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../data/question_bank.dart';

// ─────────────────────────────────────────────
//  USER MODEL (local, sem Firebase)
// ─────────────────────────────────────────────
class AuthService {
  static const _keyName      = 'user_name';
  static const _keySchool    = 'user_school';
  static const _keyTurma     = 'user_turma';
  static const _keyUsername  = 'user_username';
  static const _keyXp        = 'user_xp';
  static const _keyLevel     = 'user_level';
  static const _keyStreak    = 'user_streak';
  static const _keyCorrect   = 'user_totalCorrect';
  static const _keyMedals    = 'user_medals';
  static const _keyLastPlay  = 'user_lastPlay';

  Future<void> register({
    required String name,
    required String school,
    required String turma,
    required String username,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyName,     name);
    await prefs.setString(_keySchool,   school);
    await prefs.setString(_keyTurma,    turma);
    await prefs.setString(_keyUsername, username);
    await prefs.setInt(_keyXp,          0);
    await prefs.setInt(_keyLevel,       1);
    await prefs.setInt(_keyStreak,      0);
    await prefs.setInt(_keyCorrect,     0);
    await prefs.setStringList(_keyMedals, []);
  }

  // ── Conta de teste embutida ──────────────────
  static const String testUsername = 'aluno_teste';
  static const String testPassword = '123456';

  /// Garante que a conta de teste existe no SharedPreferences.
  Future<void> seedTestAccount() async {
    final prefs = await SharedPreferences.getInstance();
    // Só cria se ainda não há nenhum usuário salvo
    if (prefs.getString(_keyUsername) != null) return;
    await prefs.setString(_keyName,     'Aluno Teste');
    await prefs.setString(_keySchool,   'E. M. Gonçalves Dias');
    await prefs.setString(_keyTurma,    '6º A');
    await prefs.setString(_keyUsername, testUsername);
    await prefs.setInt(_keyXp,          320);
    await prefs.setInt(_keyLevel,       1);
    await prefs.setInt(_keyStreak,      3);
    await prefs.setInt(_keyCorrect,     24);
    await prefs.setStringList(_keyMedals, ['first_quiz']);
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    // Aceita sempre as credenciais de teste
    if (username == testUsername && password == testPassword) {
      await seedTestAccount();
      return;
    }
    // Login local: verifica se o usuário salvo bate com o digitado
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_keyUsername);
    if (saved == null || saved != username) {
      throw Exception('Usuário não encontrado. Cadastre-se primeiro.');
    }
    // Senha não é validada em modo offline (sem backend)
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyName);
    await prefs.remove(_keySchool);
    await prefs.remove(_keyTurma);
    await prefs.remove(_keyUsername);
    await prefs.remove(_keyXp);
    await prefs.remove(_keyLevel);
    await prefs.remove(_keyStreak);
    await prefs.remove(_keyCorrect);
    await prefs.remove(_keyMedals);
    await prefs.remove(_keyLastPlay);
  }

  Future<AppUser?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_keyName);
    if (name == null) return null;

    return AppUser(
      uid: prefs.getString(_keyUsername) ?? 'local',
      name: name,
      school: prefs.getString(_keySchool)  ?? '',
      turma:  prefs.getString(_keyTurma)   ?? '',
      xp:     prefs.getInt(_keyXp)         ?? 0,
      level:  prefs.getInt(_keyLevel)      ?? 1,
      streakDays: prefs.getInt(_keyStreak) ?? 0,
      totalCorrect: prefs.getInt(_keyCorrect) ?? 0,
      medalIds: prefs.getStringList(_keyMedals) ?? [],
      lastPlayedAt: prefs.getString(_keyLastPlay) != null
          ? DateTime.tryParse(prefs.getString(_keyLastPlay)!)
          : null,
    );
  }

  Future<AppUser> saveQuizResult({
    required AppUser user,
    required QuizResult result,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final now = DateTime.now();
    final last = user.lastPlayedAt;
    int newStreak = user.streakDays;
    if (last != null) {
      final diff = now.difference(last).inHours;
      if (diff >= 24 && diff < 48) {
        newStreak += 1;
      } else if (diff >= 48) {
        newStreak = 1;
      }
    } else {
      newStreak = 1;
    }

    int newXp      = user.xp + result.xpEarned;
    int newCorrect = user.totalCorrect + result.correctAnswers;
    int newLevel   = user.level;
    while (newXp >= newLevel * 1000) {
      newXp   -= newLevel * 1000;
      newLevel += 1;
    }

    // Medalhas
    final medals = Set<String>.from(user.medalIds);
    if (!medals.contains('first_quiz')) medals.add('first_quiz');
    if (result.correctAnswers == result.totalQuestions) medals.add('perfect');
    if (newStreak >= 7)  medals.add('streak_7');
    if (newStreak >= 14) medals.add('streak_14');
    if (result.difficulty == Difficulty.dificil &&
        result.correctAnswers >= 4)   medals.add('hard_winner');
    if (newCorrect >= 100)            medals.add('100_correct');

    await prefs.setInt(_keyXp,        newXp);
    await prefs.setInt(_keyLevel,     newLevel);
    await prefs.setInt(_keyStreak,    newStreak);
    await prefs.setInt(_keyCorrect,   newCorrect);
    await prefs.setStringList(_keyMedals, medals.toList());
    await prefs.setString(_keyLastPlay, now.toIso8601String());

    return user.copyWith(
      xp: newXp,
      level: newLevel,
      streakDays: newStreak,
      totalCorrect: newCorrect,
      medalIds: medals.toList(),
      lastPlayedAt: now,
    );
  }
}

// ─────────────────────────────────────────────
//  PROVIDERS DE AUTH
// ─────────────────────────────────────────────
final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final currentUserProvider = FutureProvider<AppUser?>((ref) async {
  return ref.read(authServiceProvider).getCurrentUser();
});

// ─────────────────────────────────────────────
//  RANKING (local/mock sem Firebase)
// ─────────────────────────────────────────────
final rankingProvider = FutureProvider<List<RankingEntry>>((ref) async {
  // Ranking mockado com escolas locais de Caxias-MA
  return const [
    RankingEntry(schoolName: 'E. M. Gonçalves Dias',  totalPoints: 3240, studentCount: 28, position: 1),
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
      questions: questions,
      currentIndex:   currentIndex   ?? this.currentIndex,
      selectedAnswer: selectedAnswer ?? this.selectedAnswer,
      answered:       answered       ?? this.answered,
      timerSeconds:   timerSeconds   ?? this.timerSeconds,
      correctCount:   correctCount   ?? this.correctCount,
    );
  }
}

class QuizNotifier extends StateNotifier<QuizState?> {
  Subject? _subject;
  Difficulty? _difficulty;

  QuizNotifier() : super(null);

  void startQuiz(Subject subject, Difficulty difficulty) {
    _subject    = subject;
    _difficulty = difficulty;
    final questions = QuestionBank.forSubjectAndDifficulty(subject, difficulty);
    final limited   = questions.take(5).toList();
    state = QuizState(
      questions:    limited,
      currentIndex: 0,
      timerSeconds: difficulty.timerSeconds,
    );
  }

  void tickTimer() {
    final s = state;
    if (s == null || s.answered) return;
    if (s.timerSeconds <= 1) {
      // Tempo esgotado — conta como erro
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
