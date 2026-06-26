import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/widgets.dart';
import '../core/theme/app_theme.dart';
import '../providers/providers.dart';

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
  bool _loading  = false;
  String? _error;
  bool _obscure  = true;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _fillTest() {
    _userCtrl.text = AuthService.testUsername;
    _passCtrl.text = AuthService.testPassword;
    _login();
  }

  Future<void> _login() async {
    if (_userCtrl.text.trim().isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _error = 'Preencha usuário e senha.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authServiceProvider).login(
        username: _userCtrl.text.trim(),
        password: _passCtrl.text,
      );
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false);
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
                // Logo
                Container(
                  width: 88, height: 88,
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
                  child: const Center(child: Text('🏆', style: TextStyle(fontSize: 42))),
                ),
                const SizedBox(height: 20),
                Text('Desafio Escolar', style: AppText.heading1),
                Text('Caxiense', style: AppText.heading1.copyWith(color: AppTheme.accent)),
                const SizedBox(height: 8),
                Text('Aprenda e divirta-se!', style: AppText.bodyMuted),
                const Spacer(flex: 2),

                TextField(
                  controller: _userCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Seu usuário',
                    prefixIcon: Icon(Icons.person_outline, color: AppTheme.textMuted),
                  ),
                  style: AppText.body,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    hintText: 'Senha',
                    prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.textMuted),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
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
                      const Icon(Icons.error_outline, color: AppTheme.error, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(_error!,
                            style: AppText.bodyMuted.copyWith(color: AppTheme.error)),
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
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.of(context).pushNamed('/register'),
                  child: Text('Não tem conta? Cadastre-se!', style: AppText.accentStyle),
                ),
                const SizedBox(height: 4),
                // ── Acesso rápido para testes ──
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
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🧪', style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 8),
                        Text(
                          'Entrar como conta de teste',
                          style: AppText.bodyMuted.copyWith(fontSize: 12),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '(aluno_teste / 123456)',
                          style: AppText.label,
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
//  TELA DE CADASTRO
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
  '1º A', '1º B', '2º A', '2º B', '3º A', '3º B',
  '4º A', '4º B', '5º A', '5º B', '6º A', '6º B',
  '7º A', '7º B', '8º A', '8º B', '9º A', '9º B',
];

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String? _school;
  String? _turma;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_nameCtrl.text.trim().isEmpty ||
        _userCtrl.text.trim().isEmpty  ||
        _passCtrl.text.isEmpty         ||
        _school == null                 ||
        _turma  == null) {
      setState(() => _error = 'Preencha todos os campos.');
      return;
    }
    if (_passCtrl.text.length < 6) {
      setState(() => _error = 'A senha deve ter pelo menos 6 caracteres.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authServiceProvider).register(
        name:     _nameCtrl.text.trim(),
        school:   _school!,
        turma:    _turma!,
        username: _userCtrl.text.trim(),
        password: _passCtrl.text,
      );
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false);
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Erro ao cadastrar. Tente novamente.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _dropdown<T>({
    required String hint,
    required T? value,
    required List<T> items,
    required void Function(T?) onChanged,
  }) => DropdownButtonFormField<T>(
    value: value,
    hint: Text(hint, style: AppText.bodyMuted),
    style: AppText.body,
    dropdownColor: AppTheme.bgCard,
    decoration: InputDecoration(
      filled: true,
      fillColor: AppTheme.bgCard,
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
        .map((e) => DropdownMenuItem(value: e, child: Text(e.toString())))
        .toList(),
    onChanged: onChanged,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: AppTheme.textMuted),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                ),
                const SizedBox(height: 12),
                Text('Criar conta', style: AppText.heading1),
                Text('Junte-se ao desafio!', style: AppText.bodyMuted),
                const SizedBox(height: 28),
                _field(_nameCtrl, 'Seu nome completo',            Icons.badge_outlined),
                const SizedBox(height: 12),
                _field(_userCtrl, 'Escolha um usuário',           Icons.person_outline),
                const SizedBox(height: 12),
                _field(_passCtrl, 'Crie uma senha (mín. 6 chars)', Icons.lock_outline, obscure: true),
                const SizedBox(height: 12),
                _dropdown<String>(
                  hint: 'Selecione sua escola',
                  value: _school,
                  items: _schools,
                  onChanged: (v) => setState(() => _school = v),
                ),
                const SizedBox(height: 12),
                _dropdown<String>(
                  hint: 'Selecione sua turma',
                  value: _turma,
                  items: _turmas,
                  onChanged: (v) => setState(() => _turma = v),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.error_outline, color: AppTheme.error, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(_error!,
                            style: AppText.bodyMuted.copyWith(color: AppTheme.error)),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 24),
                AppButton(
                  label: _loading ? 'Cadastrando...' : 'Criar conta',
                  onTap: _loading ? null : _register,
                  icon: Icons.check_circle_outline,
                ),
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Já tenho conta', style: AppText.accentStyle),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String hint,
    IconData icon, {
    bool obscure = false,
  }) => TextField(
    controller: ctrl,
    obscureText: obscure,
    decoration: InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppTheme.textMuted),
    ),
    style: AppText.body,
    textInputAction: TextInputAction.next,
    autocorrect: false,
  );
}
