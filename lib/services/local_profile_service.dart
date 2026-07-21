import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

// ─────────────────────────────────────────────
//  LocalProfileService
//  ANTES: essa classe se chamava "AuthService" e vivia dentro de
//  providers/providers.dart, com o MESMO NOME da classe AuthService de
//  services/auth_service.dart (a que fala com o Firebase). São duas coisas
//  completamente diferentes:
//    - Esta aqui: cadastro local (usuário/senha) e progresso do aluno
//      (XP, nível, medalhas) salvos em SharedPreferences.
//    - services/auth_service.dart: login real via Firebase Auth / Google.
//  Ter duas classes com o mesmo nome em arquivos diferentes não quebra a
//  compilação sozinho, mas é uma armadilha: basta um import errado (ou um
//  "AuthService" digitado no arquivo errado) para o app chamar o serviço
//  errado silenciosamente. Renomear para LocalProfileService remove essa
//  ambiguidade e deixa a arquitetura auto-explicativa.
// ─────────────────────────────────────────────
class LocalProfileService {
  static const _keyName       = 'user_name';
  static const _keySchool     = 'user_school';
  static const _keyTurma      = 'user_turma';
  static const _keyUsername   = 'user_username';
  static const _keyXp         = 'user_xp';
  static const _keyLevel      = 'user_level';
  static const _keyStreak     = 'user_streak';
  static const _keyCorrect    = 'user_totalCorrect';
  static const _keyMedals     = 'user_medals';
  static const _keyLastPlay   = 'user_lastPlay';
  static const _keyCep        = 'user_cep';
  static const _keyCidade     = 'user_cidade';
  static const _keyEstado     = 'user_estado';
  static const _keyBairro     = 'user_bairro';
  static const _keyLogradouro = 'user_logradouro';
  static const _keyNumero     = 'user_numero';
  static const _keyCompl      = 'user_complemento';

  // Instância cacheada: o disco é aberto uma única vez em toda a vida do
  // app. Todas as chamadas reutilizam a mesma instância.
  SharedPreferences? _prefs;
  Future<SharedPreferences> get _p async =>
      _prefs ??= await SharedPreferences.getInstance();

  // ── Conta de teste ───────────────────────────
  static const String testUsername = 'aluno_teste';
  static const String testPassword = '123456';

  Future<void> seedTestAccount() async {
    final prefs = await _p;
    if (prefs.getString(_keyUsername) != null) return;

    // Future.wait: escritas em paralelo em vez de sequencial.
    // Tempo cai para o da operação mais lenta, não a soma de todas.
    await Future.wait([
      prefs.setString(_keyName,     'Aluno Teste'),
      prefs.setString(_keySchool,   'E. M. Gonçalves Dias'),
      prefs.setString(_keyTurma,    '6º A'),
      prefs.setString(_keyUsername, testUsername),
      prefs.setInt(_keyXp,          320),
      prefs.setInt(_keyLevel,       1),
      prefs.setInt(_keyStreak,      3),
      prefs.setInt(_keyCorrect,     24),
      prefs.setStringList(_keyMedals, ['first_quiz']),
    ]);
  }

  Future<AppUser> login({
    required String username,
    required String password,
  }) async {
    if (username == testUsername && password == testPassword) {
      await seedTestAccount();
      // Retorna o AppUser diretamente do login, sem precisar reler o disco
      // depois. A HomeScreen usa esse objeto na hora.
      return _buildUserFromPrefs(await _p);
    }

    final prefs = await _p;
    final saved = prefs.getString(_keyUsername);
    if (saved == null || saved != username) {
      throw Exception('Usuário não encontrado. Cadastre-se primeiro.');
    }
    return _buildUserFromPrefs(prefs);
  }

  Future<void> register({
    required String name,
    required String school,
    required String turma,
    required String username,
    required String password,
    String cep         = '',
    String cidade      = '',
    String estado      = '',
    String bairro      = '',
    String logradouro  = '',
    String numero      = '',
    String complemento = '',
  }) async {
    final prefs = await _p;
    await Future.wait([
      prefs.setString(_keyName,       name),
      prefs.setString(_keySchool,     school),
      prefs.setString(_keyTurma,      turma),
      prefs.setString(_keyUsername,   username),
      prefs.setInt(_keyXp,            0),
      prefs.setInt(_keyLevel,         1),
      prefs.setInt(_keyStreak,        0),
      prefs.setInt(_keyCorrect,       0),
      prefs.setStringList(_keyMedals, []),
      prefs.setString(_keyCep,        cep),
      prefs.setString(_keyCidade,     cidade),
      prefs.setString(_keyEstado,     estado),
      prefs.setString(_keyBairro,     bairro),
      prefs.setString(_keyLogradouro, logradouro),
      prefs.setString(_keyNumero,     numero),
      prefs.setString(_keyCompl,      complemento),
    ]);
  }

  Future<void> logout() async {
    final prefs = await _p;
    // prefs.clear() no lugar de N remove() sequenciais: uma única chamada
    // de I/O para limpar tudo.
    await prefs.clear();
    // Descarta o cache em memória para a próxima sessão buscar do zero.
    _prefs = null;
  }

  Future<AppUser?> getCurrentUser() async {
    final prefs = await _p;
    final name = prefs.getString(_keyName);
    if (name == null) return null;
    return _buildUserFromPrefs(prefs);
  }

  // Helper interno: constrói AppUser a partir de uma instância já aberta.
  // Evita abrir getInstance() de novo dentro de outros métodos.
  AppUser _buildUserFromPrefs(SharedPreferences prefs) {
    return AppUser(
      uid:          prefs.getString(_keyUsername) ?? 'local',
      name:         prefs.getString(_keyName)     ?? '',
      school:       prefs.getString(_keySchool)   ?? '',
      classRoom:    prefs.getString(_keyTurma)    ?? '',
      xp:           prefs.getInt(_keyXp)          ?? 0,
      level:        prefs.getInt(_keyLevel)       ?? 1,
      streakDays:   prefs.getInt(_keyStreak)      ?? 0,
      totalCorrect: prefs.getInt(_keyCorrect)     ?? 0,
      medalIds:     prefs.getStringList(_keyMedals) ?? [],
      lastPlayedAt: prefs.getString(_keyLastPlay) != null
          ? DateTime.tryParse(prefs.getString(_keyLastPlay)!)
          : null,
    );
  }

  Future<AppUser> saveQuizResult({
    required AppUser user,
    required QuizResult result,
  }) async {
    final prefs = await _p;

    final now  = DateTime.now();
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

    final medals = Set<String>.from(user.medalIds);
    if (!medals.contains('first_quiz'))                           medals.add('first_quiz');
    if (result.correctAnswers == result.totalQuestions)           medals.add('perfect');
    if (newStreak >= 7)                                           medals.add('streak_7');
    if (newStreak >= 14)                                          medals.add('streak_14');
    if (result.difficulty == Difficulty.dificil &&
        result.correctAnswers >= 4)                               medals.add('hard_winner');
    if (newCorrect >= 100)                                        medals.add('100_correct');

    // Future.wait: escritas em paralelo.
    await Future.wait([
      prefs.setInt(_keyXp,          newXp),
      prefs.setInt(_keyLevel,       newLevel),
      prefs.setInt(_keyStreak,      newStreak),
      prefs.setInt(_keyCorrect,     newCorrect),
      prefs.setStringList(_keyMedals, medals.toList()),
      prefs.setString(_keyLastPlay, now.toIso8601String()),
    ]);

    return user.copyWith(
      xp:          newXp,
      level:       newLevel,
      streakDays:  newStreak,
      totalCorrect: newCorrect,
      medalIds:    medals.toList(),
      lastPlayedAt: now,
    );
  }
}
