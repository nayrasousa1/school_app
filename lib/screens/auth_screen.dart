import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../widgets/social_login_button.dart';
import '../widgets/widgets.dart';
import '../core/theme/app_theme.dart';
import '../providers/providers.dart';
import '../controllers/auth_controller.dart';
import '../services/local_profile_service.dart';

// ─────────────────────────────────────────────
//  TELA DE LOGIN
// ─────────────────────────────────────────────
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  bool _obscure = true;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  // A conta de teste é local (SharedPreferences), não existe no Firebase
  // Auth. Por isso ela não pode mais passar por _login() (que agora fala
  // com o Firebase) — ela entra direto pelo LocalProfileService e seta o
  // usuário no mesmo provider usado pelo restante do app.
  Future<void> _fillTest() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final user = await ref.read(localProfileServiceProvider).login(
            username: LocalProfileService.testUsername,
            password: LocalProfileService.testPassword,
          );
      if (mounted) {
        ref.read(currentUserProvider.notifier).setUser(user);
        Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _login() async {
    if (_userCtrl.text.trim().isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _error = 'Preencha usuário e senha.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    // CORREÇÃO — antes este método chamava localProfileServiceProvider
    // (login local via SharedPreferences), que nunca tem conhecimento dos
    // usuários criados no Firebase Auth/Firestore. Por isso o cadastro e o
    // login com Google funcionavam (ambos passam pelo Firebase), mas o
    // login manual sempre retornava "Usuário não encontrado. Cadastre-se
    // primeiro." — o e-mail digitado nunca existia no armazenamento local.
    // Agora o login manual usa o mesmo AuthController/AuthService (Firebase)
    // usado pelo cadastro e pelo Google.
    final error = await ref
        .read(currentUserProvider.notifier)
        .loginWithEmail(_userCtrl.text.trim(), _passCtrl.text);
    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
    } else {
      Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false);
    }
    setState(() => _loading = false);
  }

  Future<void> _loginGoogle() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final error =
        await ref.read(currentUserProvider.notifier).loginWithGoogle();
    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
    } else {
      // CORREÇÃO — o login com Google cria o usuário no Firestore sem
      // escola/turma (esses dados não existem na conta Google). Sem a
      // escola preenchida, o rankingProvider ignora esse aluno por
      // completo (veja providers.dart: "if (escola.isEmpty) continue"),
      // então o ranking de escolas ficava sempre vazio para quem entrava
      // só pelo Google. Agora, se faltar escola, manda o aluno completar
      // o perfil antes de liberar a Home.
      final user = ref.read(currentUserProvider).value;
      if (user != null && user.school.isEmpty) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/edit-profile',
          (_) => false,
          arguments: {'completeProfile': true},
        );
      } else {
        Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
      }
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              children: [
                const Spacer(flex: 2),
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppTheme.bgCard,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.purple.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text('🏆', style: TextStyle(fontSize: 42)),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Desafio Escolar', style: AppText.heading1),
                Text('Caxiense',
                    style: AppText.heading1.copyWith(color: AppTheme.accent)),
                const SizedBox(height: 8),
                Text('Aprenda e divirta-se!', style: AppText.bodyMuted),
                const Spacer(flex: 2),

                TextField(
                  controller: _userCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Seu e-mail',
                    prefixIcon:
                        Icon(Icons.email_outlined, color: AppTheme.textMuted),
                  ),
                  style: AppText.body,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    hintText: 'Senha',
                    prefixIcon: const Icon(Icons.lock_outline,
                        color: AppTheme.textMuted),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppTheme.textMuted,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  style: AppText.body,
                  onSubmitted: (_) => _login(),
                ),

                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: AppTheme.error, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(_error!,
                            style: AppText.bodyMuted
                                .copyWith(color: AppTheme.error)),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 20),
                AppButton(
                  label: _loading ? 'Entrando...' : 'Entrar',
                  onTap: _loading ? null : _login,
                  icon: Icons.rocket_launch_outlined,
                ),

                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                        child: Divider(
                            color: AppTheme.textMuted.withOpacity(0.3))),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text('ou entre com', style: AppText.label),
                    ),
                    Expanded(
                        child: Divider(
                            color: AppTheme.textMuted.withOpacity(0.3))),
                  ],
                ),
                const SizedBox(height: 16),

// Google
                SocialLoginButton(
                  icon: Icons.account_circle,
                  label: 'Continuar com Google',
                  color: const Color(0xFFDB4437),
                  onTap: _loading ? null : _loginGoogle,
                ),
                const SizedBox(height: 10),

// Telefone
                SocialLoginButton(
                  icon: Icons.phone_android,
                  label: 'Entrar com telefone',
                  color: const Color(0xFF25D366),
                  onTap: _loading
                      ? null
                      : () => Navigator.pushNamed(context, '/phone-login'),
                ),

                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.of(context).pushNamed('/register'),
                  child: Text('Não tem conta? Cadastre-se!',
                      style: AppText.accentStyle),
                ),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: _loading ? null : _fillTest,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppTheme.textMuted.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    // CORREÇÃO — antes esse Row tinha 3 textos em largura
                    // fixa (emoji + rótulo + credenciais) sem nenhum
                    // Flexible/Expanded. Em telas menores a soma da
                    // largura intrínseca dos textos passava da largura do
                    // botão e o Flutter estourava um RenderFlex overflow
                    // (as listras amarelo/preto — a "quebra de
                    // visualização" relatada). Agora o texto principal fica
                    // em uma coluna própria com Flexible/ellipsis, evitando
                    // o estouro em qualquer largura de tela.
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🧪', style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Entrar como conta de teste',
                                style: AppText.bodyMuted
                                    .copyWith(fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '(aluno_teste / 123456)',
                                style: AppText.label,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CONSTANTES DE ESCOLA / TURMA
// ─────────────────────────────────────────────
const _schools = [
  'E. M. Gonçalves Dias',
  'E. M. João Lisboa',
  'E. M. Marly Sarney',
  'E. M. Castro Alves',
  'E. M. Tiradentes',
  'E. E. Dep. José Sarney',
  'E. M. Coelho Neto',
  'E. M. Viriato Corrêa',
  'Outra escola',
];

const _turmas = [
  '1º A',
  '1º B',
  '2º A',
  '2º B',
  '3º A',
  '3º B',
  '4º A',
  '4º B',
  '5º A',
  '5º B',
  '6º A',
  '6º B',
  '7º A',
  '7º B',
  '8º A',
  '8º B',
  '9º A',
  '9º B',
];

// ─────────────────────────────────────────────
//  MODELO VIACEP
// ─────────────────────────────────────────────
class _ViaCepResult {
  final String cep;
  final String logradouro;
  final String bairro;
  final String localidade;
  final String uf;

  const _ViaCepResult({
    required this.cep,
    required this.logradouro,
    required this.bairro,
    required this.localidade,
    required this.uf,
  });

  factory _ViaCepResult.fromJson(Map<String, dynamic> json) => _ViaCepResult(
        cep: (json['cep'] as String? ?? '').replaceAll('-', ''),
        logradouro: json['logradouro'] as String? ?? '',
        bairro: json['bairro'] as String? ?? '',
        localidade: json['localidade'] as String? ?? '',
        uf: json['uf'] as String? ?? '',
      );
}

// ─────────────────────────────────────────────
//  TELA DE CADASTRO
// ─────────────────────────────────────────────
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  // Dados de acesso
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  // Escola / turma
  String? _school;
  String? _turma;

  // Endereço — todos editáveis pelo usuário após o preenchimento automático
  final _cepCtrl = TextEditingController();
  final _ruaCtrl = TextEditingController();
  final _bairroCtrl = TextEditingController();
  final _cidadeCtrl = TextEditingController();
  final _estadoCtrl = TextEditingController();
  final _numCtrl = TextEditingController();
  final _complCtrl = TextEditingController();

  // Estado do CEP
  bool _loadingCep = false;
  String? _cepError;
  bool _cepOk = false; // flag para exibir ícone de sucesso no campo

  // Estado geral
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    _cepCtrl.dispose();
    _ruaCtrl.dispose();
    _bairroCtrl.dispose();
    _cidadeCtrl.dispose();
    _estadoCtrl.dispose();
    _numCtrl.dispose();
    _complCtrl.dispose();
    super.dispose();
  }

  // ── API ViaCEP ───────────────────────────────
  Future<void> _buscarCep(String raw) async {
    final cep = raw.replaceAll(RegExp(r'\D'), '');
    if (cep.length != 8) return;

    setState(() {
      _loadingCep = true;
      _cepError = null;
      _cepOk = false;
    });

    // Limpa os campos antes de preencher
    _ruaCtrl.clear();
    _bairroCtrl.clear();
    _cidadeCtrl.clear();
    _estadoCtrl.clear();

    try {
      final uri = Uri.parse('https://viacep.com.br/ws/$cep/json/');
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (!mounted) return;

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;

        if (body.containsKey('erro') && body['erro'] == true) {
          setState(() =>
              _cepError = 'CEP não encontrado. Verifique e tente novamente.');
          return;
        }

        final result = _ViaCepResult.fromJson(body);

        // Preenche automaticamente os campos editáveis
        _ruaCtrl.text = result.logradouro;
        _bairroCtrl.text = result.bairro;
        _cidadeCtrl.text = result.localidade;
        _estadoCtrl.text = result.uf;

        setState(() => _cepOk = true);

        // Foca automaticamente no campo número após preencher
        FocusScope.of(context).nextFocus();
      } else {
        setState(() => _cepError =
            'Erro na consulta (${response.statusCode}). Tente novamente.');
      }
    } on Exception {
      if (mounted)
        setState(() => _cepError =
            'Sem conexão. Verifique sua internet e tente novamente.');
    } finally {
      if (mounted) setState(() => _loadingCep = false);
    }
  }

  // ── Cadastro ─────────────────────────────────
  // CORREÇÃO — antes, este método só chamava `localProfileServiceProvider`
  // (SharedPreferences), o mesmo sistema local usado pela conta de teste.
  // Por isso o cadastro pelo formulário nunca criava um usuário no Firebase
  // Authentication nem um documento no Firestore — eram dois sistemas de
  // login completamente separados. Agora o formulário chama o mesmo
  // AuthController usado pelo login com Google.
  Future<void> _register() async {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;

    if (name.isEmpty ||
        email.isEmpty ||
        pass.isEmpty ||
        _school == null ||
        _turma == null) {
      setState(() => _error = 'Preencha nome, email, senha, escola e turma.');
      return;
    }
    if (pass.length < 6) {
      setState(() => _error = 'A senha deve ter pelo menos 6 caracteres.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final error = await ref.read(currentUserProvider.notifier).registerWithEmail(
          email,
          pass,
          name,
          school: _school!,
          classRoom: _turma!,
        );

    if (!mounted) return;

    if (error != null) {
      setState(() {
        _error = error;
        _loading = false;
      });
      return;
    }

    Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false);
  }

  // ─────────────────────────────────────────────
  //  BUILD
  // ─────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Cabeçalho ──────────────────────────────
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios,
                      color: AppTheme.textMuted),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                ),
                const SizedBox(height: 8),
                Text('Criar conta', style: AppText.heading1),
                Text('Junte-se ao desafio!', style: AppText.bodyMuted),
                const SizedBox(height: 28),

                // ── Seção 1: Dados de acesso ───────────────
                _sectionLabel('Dados de acesso', Icons.person_outline),
                const SizedBox(height: 12),
                _field(_nameCtrl, 'Nome completo', Icons.badge_outlined),
                const SizedBox(height: 12),
                _field(_emailCtrl, 'Email', Icons.email_outlined),
                const SizedBox(height: 12),
                _field(_userCtrl, 'Nome de usuário', Icons.alternate_email),
                const SizedBox(height: 12),
                _field(
                    _passCtrl, 'Senha (mín. 6 caracteres)', Icons.lock_outline,
                    obscure: true),

                const SizedBox(height: 24),

                // ── Seção 2: Escola e turma ────────────────
                _sectionLabel('Escola e turma', Icons.school_outlined),
                const SizedBox(height: 12),
                _dropdown<String>(
                  hint: 'Selecione sua escola',
                  value: _school,
                  items: _schools,
                  icon: Icons.account_balance_outlined,
                  onChanged: (v) => setState(() => _school = v),
                ),
                const SizedBox(height: 12),
                _dropdown<String>(
                  hint: 'Selecione sua turma',
                  value: _turma,
                  items: _turmas,
                  icon: Icons.group_outlined,
                  onChanged: (v) => setState(() => _turma = v),
                ),

                const SizedBox(height: 24),

                // ── Seção 3: Endereço ──────────────────────
                _sectionLabel('Endereço', Icons.location_on_outlined),
                const SizedBox(height: 4),
                Text(
                  'Digite o CEP para preencher automaticamente',
                  style: AppText.bodyMuted.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 12),

                // Campo CEP + botão buscar
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _cepCtrl,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(8),
                        ],
                        decoration: InputDecoration(
                          hintText: 'CEP (somente números)',
                          prefixIcon: const Icon(Icons.location_searching,
                              color: AppTheme.textMuted),
                          suffixIcon: _loadingCep
                              ? const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: AppTheme.accent),
                                  ),
                                )
                              : _cepOk
                                  ? const Icon(Icons.check_circle,
                                      color: AppTheme.success, size: 20)
                                  : null,
                        ),
                        style: AppText.body,
                        onChanged: (v) {
                          // Dispara automaticamente ao completar 8 dígitos
                          if (v.length == 8) _buscarCep(v);
                          if (v.isEmpty) {
                            setState(() {
                              _cepOk = false;
                              _cepError = null;
                            });
                            _ruaCtrl.clear();
                            _bairroCtrl.clear();
                            _cidadeCtrl.clear();
                            _estadoCtrl.clear();
                          }
                        },
                        onSubmitted: _buscarCep,
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: _loadingCep
                            ? null
                            : () => _buscarCep(_cepCtrl.text),
                        icon: const Icon(Icons.search, size: 18),
                        label: const Text('Buscar'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                  ],
                ),

                // Mensagem de erro do CEP
                if (_cepError != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.errorBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            color: AppTheme.error, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(_cepError!,
                              style: AppText.bodyMuted.copyWith(
                                  color: AppTheme.error, fontSize: 12)),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 12),

                // Rua (preenchida pelo CEP, editável)
                _field(_ruaCtrl, 'Rua / Logradouro', Icons.signpost_outlined),
                const SizedBox(height: 12),

                // Número + Complemento (linha dividida)
                Row(
                  children: [
                    SizedBox(
                      width: 110,
                      child: _field(_numCtrl, 'Número', Icons.tag,
                          keyboardType: TextInputType.number),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _field(
                          _complCtrl, 'Complemento', Icons.apartment_outlined),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Bairro (preenchido pelo CEP, editável)
                _field(_bairroCtrl, 'Bairro', Icons.home_work_outlined),
                const SizedBox(height: 12),

                // Cidade + Estado (linha dividida, preenchidos pelo CEP)
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: _field(
                          _cidadeCtrl, 'Cidade', Icons.location_city_outlined),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 80,
                      child: _field(_estadoCtrl, 'UF', Icons.map_outlined,
                          maxLength: 2,
                          textCapitalization: TextCapitalization.characters),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ── Erro geral ─────────────────────────────
                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppTheme.errorBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline,
                            color: AppTheme.error, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(_error!,
                              style:
                                  AppText.body.copyWith(color: AppTheme.error)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // ── Botão cadastrar ────────────────────────
                AppButton(
                  label: _loading ? 'Cadastrando...' : 'Criar conta',
                  onTap: _loading ? null : _register,
                  icon: Icons.check_circle_outline,
                ),
                const SizedBox(height: 14),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Já tenho conta', style: AppText.accentStyle),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  HELPERS DE UI
  // ─────────────────────────────────────────────
  Widget _sectionLabel(String label, IconData icon) => Row(
        children: [
          Icon(icon, size: 15, color: AppTheme.accent),
          const SizedBox(width: 6),
          Text(
            label.toUpperCase(),
            style: AppText.label.copyWith(
              color: AppTheme.accent,
              fontSize: 11,
              letterSpacing: 1.2,
            ),
          ),
        ],
      );

  Widget _field(
    TextEditingController ctrl,
    String hint,
    IconData icon, {
    bool obscure = false,
    TextInputType? keyboardType,
    int? maxLength,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) =>
      TextField(
        controller: ctrl,
        obscureText: obscure,
        keyboardType: keyboardType,
        maxLength: maxLength,
        textCapitalization: textCapitalization,
        decoration: InputDecoration(
          hintText: hint,
          counterText: '', // esconde o contador de maxLength
          prefixIcon: Icon(icon, color: AppTheme.textMuted),
        ),
        style: AppText.body,
        textInputAction: TextInputAction.next,
        autocorrect: false,
      );

  Widget _dropdown<T>({
    required String hint,
    required T? value,
    required List<T> items,
    required void Function(T?) onChanged,
    IconData? icon,
  }) =>
      DropdownButtonFormField<T>(
        value: value,
        hint: Text(hint, style: AppText.bodyMuted),
        style: AppText.body,
        dropdownColor: AppTheme.bgCard,
        decoration: InputDecoration(
          filled: true,
          fillColor: AppTheme.bgCard,
          prefixIcon:
              icon != null ? Icon(icon, color: AppTheme.textMuted) : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
        items: items
            .map((e) => DropdownMenuItem(
                  value: e,
                  child: Text(e.toString()),
                ))
            .toList(),
        onChanged: onChanged,
      );
}
