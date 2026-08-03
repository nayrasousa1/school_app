// ─────────────────────────────────────────────
//  MODELS — Desafio Escolar Caxiense
// ─────────────────────────────────────────────

// Matérias disponíveis
enum Subject {
  portugues,
  matematica,
  geografia,
}

extension SubjectExt on Subject {
  String get label {
    switch (this) {
      case Subject.portugues:
        return 'Português';
      case Subject.matematica:
        return 'Matemática';
      case Subject.geografia:
        return 'Geografia';
    }
  }

  String get emoji {
    switch (this) {
      case Subject.portugues:
        return '📚';
      case Subject.matematica:
        return '🔢';
      case Subject.geografia:
        return '🌍';
    }
  }

  String get id {
    switch (this) {
      case Subject.portugues:
        return 'port';
      case Subject.matematica:
        return 'math';
      case Subject.geografia:
        return 'geo';
    }
  }
}

// Níveis de dificuldade
enum Difficulty { facil, medio, dificil }

extension DifficultyExt on Difficulty {
  String get label {
    switch (this) {
      case Difficulty.facil:
        return 'Fácil';
      case Difficulty.medio:
        return 'Médio';
      case Difficulty.dificil:
        return 'Difícil';
    }
  }

  int get timerSeconds {
    switch (this) {
      case Difficulty.facil:
        return 20;
      case Difficulty.medio:
        return 15;
      case Difficulty.dificil:
        return 10;
    }
  }

  int get xpPerCorrect {
    switch (this) {
      case Difficulty.facil:
        return 10;
      case Difficulty.medio:
        return 20;
      case Difficulty.dificil:
        return 35;
    }
  }

  String get emoji {
    switch (this) {
      case Difficulty.facil:
        return '🌱';
      case Difficulty.medio:
        return '⚡';
      case Difficulty.dificil:
        return '🔥';
    }
  }
}

// ── Pergunta ──────────────────────────────────
class Question {
  final String id;
  final Subject subject;
  final Difficulty difficulty;
  final String text;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const Question({
    required this.id,
    required this.subject,
    required this.difficulty,
    required this.text,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  factory Question.fromMap(Map<String, dynamic> map) => Question(
        id: map['id'] as String? ?? '',
        subject: switch (map['subject']) {
          'port' => Subject.portugues,
          'math' => Subject.matematica,
          'geo' => Subject.geografia,
          _ => Subject.portugues,
        },
        difficulty: _parseDiff(map['difficulty'] as String?),
        text: map['text'] as String? ?? '',
        options: List<String>.from(map['options'] as List? ?? []),
        correctIndex: map['correctIndex'] as int? ?? 0,
        explanation: map['explanation'] as String? ?? '',
      );

  static Difficulty _parseDiff(String? d) {
    switch (d) {
      case 'facil':
        return Difficulty.facil;
      case 'dificil':
        return Difficulty.dificil;
      default:
        return Difficulty.medio;
    }
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'subject': subject.id,
        'difficulty': difficulty.name,
        'text': text,
        'options': options,
        'correctIndex': correctIndex,
        'explanation': explanation,
      };
}

// ── Resultado de uma rodada ───────────────────
class QuizResult {
  final Subject subject;
  final Difficulty difficulty;
  final int totalQuestions;
  final int correctAnswers;
  final int xpEarned;
  final DateTime completedAt;

  const QuizResult({
    required this.subject,
    required this.difficulty,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.xpEarned,
    required this.completedAt,
  });

  double get accuracy =>
      totalQuestions == 0 ? 0 : correctAnswers / totalQuestions;

  String get trophyEmoji {
    if (correctAnswers == totalQuestions) return '🏆';
    if (correctAnswers >= totalQuestions * 0.8) return '🥇';
    if (correctAnswers >= totalQuestions * 0.6) return '🥈';
    if (correctAnswers >= totalQuestions * 0.4) return '🥉';
    return '⭐';
  }

  String get title {
    if (correctAnswers == totalQuestions) return 'Perfeito!';
    if (correctAnswers >= totalQuestions * 0.8) return 'Incrível!';
    if (correctAnswers >= totalQuestions * 0.6) return 'Muito bom!';
    if (correctAnswers >= totalQuestions * 0.4) return 'Bom esforço!';
    return 'Continue assim!';
  }
}

// ── Usuário / Aluno ───────────────────────────
class AppUser {
  final String uid;
  final String name;
  final String school;
  final String classRoom;
  final int xp;
  final int level;
  final int streakDays;
  final int totalCorrect;
  final List<String> medalIds;
  final DateTime? lastPlayedAt;
  // Foto de perfil do aluno, salva como base64 (sem precisar de Firebase
  // Storage: o app já usa Firestore para tudo, então a imagem viaja junto
  // no mesmo documento do usuário).
  final String? photoBase64;

  const AppUser({
    required this.uid,
    required this.name,
    required this.school,
    required this.classRoom,
    this.xp = 0,
    this.level = 1,
    this.streakDays = 0,
    this.totalCorrect = 0,
    this.medalIds = const [],
    this.lastPlayedAt,
    this.photoBase64,
  });

  bool get hasPhoto => photoBase64 != null && photoBase64!.isNotEmpty;

  int get xpForNextLevel => level * 1000;
  double get xpProgress =>
      xpForNextLevel == 0 ? 0 : (xp % xpForNextLevel) / xpForNextLevel;

  AppUser copyWith({
    int? xp,
    int? level,
    int? streakDays,
    int? totalCorrect,
    List<String>? medalIds,
    DateTime? lastPlayedAt,
    String? name,
    String? school,
    String? classRoom,
    String? photoBase64,
  }) =>
      AppUser(
        uid: uid,
        name: name ?? this.name,
        school: school ?? this.school,
        classRoom: classRoom ?? this.classRoom,
        xp: xp ?? this.xp,
        level: level ?? this.level,
        streakDays: streakDays ?? this.streakDays,
        totalCorrect: totalCorrect ?? this.totalCorrect,
        medalIds: medalIds ?? this.medalIds,
        lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
        photoBase64: photoBase64 ?? this.photoBase64,
      );

  factory AppUser.fromMap(Map<String, dynamic> map, String uid) => AppUser(
        uid: uid,
        name: map['name'] as String? ?? '',
        school: map['school'] as String? ?? '',
        classRoom: map['turma'] as String? ?? '',
        xp: map['xp'] as int? ?? 0,
        level: map['level'] as int? ?? 1,
        streakDays: map['streakDays'] as int? ?? 0,
        totalCorrect: map['totalCorrect'] as int? ?? 0,
        medalIds: List<String>.from(map['medalIds'] as List? ?? []),
        lastPlayedAt: map['lastPlayedAt'] != null
            ? DateTime.tryParse(map['lastPlayedAt'] as String)
            : null,
        photoBase64: map['photoBase64'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'school': school,
        'turma': classRoom,
        'xp': xp,
        'level': level,
        'streakDays': streakDays,
        'totalCorrect': totalCorrect,
        'medalIds': medalIds,
        'lastPlayedAt': lastPlayedAt?.toIso8601String(),
        'photoBase64': photoBase64,
      };
}

// ── Medalha ───────────────────────────────────
class Medal {
  final String id;
  final String emoji;
  final String title;
  final String description;
  final bool isUnlocked;

  const Medal({
    required this.id,
    required this.emoji,
    required this.title,
    required this.description,
    this.isUnlocked = false,
  });

  static const List<Medal> allMedals = [
    Medal(
        id: 'first_quiz',
        emoji: '🎯',
        title: 'Primeiro Quiz!',
        description: 'Complete seu primeiro quiz'),
    Medal(
        id: 'perfect',
        emoji: '🌟',
        title: 'Quiz Perfeito!',
        description: 'Acerte 5/5 em um quiz'),
    Medal(
        id: 'streak_7',
        emoji: '🔥',
        title: 'Sequência 7 dias',
        description: 'Jogue por 7 dias seguidos'),
    Medal(
        id: 'streak_14',
        emoji: '💎',
        title: 'Sequência 14 dias',
        description: 'Jogue por 14 dias seguidos'),
    Medal(
        id: 'hard_winner',
        emoji: '🏆',
        title: 'Desafiante!',
        description: 'Acerte 4+ questões difíceis'),
    Medal(
        id: '100_correct',
        emoji: '💯',
        title: '100 Acertos!',
        description: 'Acumule 100 respostas certas'),
    Medal(
        id: 'port_master',
        emoji: '📖',
        title: 'Mestre do Português',
        description: 'Complete todas as trilhas de Português'),
    Medal(
        id: 'math_master',
        emoji: '🔢',
        title: 'Mestre da Matemática',
        description: 'Complete todas as trilhas de Matemática'),
    Medal(
      id: 'geo_master',
      emoji: '🌍',
      title: 'Mestre da Geografia',
      description: 'Complete todas as trilhas de Geografia',
    ),
  ];
}

// ── Ranking ───────────────────────────────────
class RankingEntry {
  final String schoolName;
  final int totalPoints;
  final int studentCount;
  final int position;

  const RankingEntry({
    required this.schoolName,
    required this.totalPoints,
    required this.studentCount,
    required this.position,
  });

  String get positionEmoji {
    switch (position) {
      case 1:
        return '🥇';
      case 2:
        return '🥈';
      case 3:
        return '🥉';
      default:
        return '$position°';
    }
  }
}
