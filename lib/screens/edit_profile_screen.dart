import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/auth_controller.dart';
import '../core/theme/app_theme.dart';
import '../models/models.dart';
import '../widgets/user_avatar.dart';

// ─────────────────────────────────────────────
//  Escolas e turmas disponíveis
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
//  TELA DE EDIÇÃO DE PERFIL
// ─────────────────────────────────────────────
class EditProfileScreen extends ConsumerStatefulWidget {
  // Quando true, esta tela está sendo usada como etapa obrigatória de
  // "complete seu perfil" logo após o login com Google (que não traz
  // escola/turma da conta Google). Sem escola preenchida o aluno nunca
  // aparece no ranking de escolas (rankingProvider ignora quem tem
  // school vazio), então aqui exigimos o preenchimento antes de liberar
  // a Home, em vez de deixar o campo como opcional.
  final bool completeProfile;
  const EditProfileScreen({super.key, this.completeProfile = false});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _cepCtrl = TextEditingController();
  final _ruaCtrl = TextEditingController();
  final _bairroCtrl = TextEditingController();
  final _cidadeCtrl = TextEditingController();
  final _estadoCtrl = TextEditingController();
  final _numCtrl = TextEditingController();
  final _complCtrl = TextEditingController();

  String? _school;
  String? _turma;

  // Foto de perfil escolhida nesta sessão de edição (base64). Começa com a
  // foto que o aluno já tinha salva, se houver.
  String? _photoBase64;
  bool _pickingPhoto = false;

  bool _loading = false;
  bool _loadingCep = false;
  bool _cepOk = false;
  String? _cepError;
  String? _error;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _prefillFromUser();
  }

  void _prefillFromUser() {
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    _nameCtrl.text = user.name;
    if (user.school.isNotEmpty) _school = user.school;
    if (user.classRoom.isNotEmpty) _turma = user.classRoom;
    _photoBase64 = user.photoBase64;

    // Campos de endereço salvos no Firestore (carregados abaixo)
    _loadAddress(user.uid);
  }

  Future<void> _loadAddress(String uid) async {
    try {
      final snap =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (!mounted || snap.data() == null) return;
      final data = snap.data()!;
      setState(() {
        _cepCtrl.text = data['cep'] as String? ?? '';
        _ruaCtrl.text = data['rua'] as String? ?? '';
        _bairroCtrl.text = data['bairro'] as String? ?? '';
        _cidadeCtrl.text = data['cidade'] as String? ?? '';
        _estadoCtrl.text = data['estado'] as String? ?? '';
        _numCtrl.text = data['numero'] as String? ?? '';
        _complCtrl.text = data['complemento'] as String? ?? '';
        _cepOk = _cepCtrl.text.length == 8;
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cepCtrl.dispose();
    _ruaCtrl.dispose();
    _bairroCtrl.dispose();
    _cidadeCtrl.dispose();
    _estadoCtrl.dispose();
    _numCtrl.dispose();
    _complCtrl.dispose();
    super.dispose();
  }

  // ── ViaCEP ───────────────────────────────────
  Future<void> _buscarCep(String raw) async {
    final cep = raw.replaceAll(RegExp(r'\D'), '');
    if (cep.length != 8) return;

    setState(() {
      _loadingCep = true;
      _cepError = null;
      _cepOk = false;
    });
    _ruaCtrl.clear();
    _bairroCtrl.clear();
    _cidadeCtrl.clear();
    _estadoCtrl.clear();

    try {
      final res = await http
          .get(Uri.parse('https://viacep.com.br/ws/$cep/json/'))
          .timeout(const Duration(seconds: 10));
      if (!mounted) return;
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        if (body['erro'] == true) {
          setState(() => _cepError = 'CEP não encontrado.');
          return;
        }
        _ruaCtrl.text = body['logradouro'] as String? ?? '';
        _bairroCtrl.text = body['bairro'] as String? ?? '';
        _cidadeCtrl.text = body['localidade'] as String? ?? '';
        _estadoCtrl.text = body['uf'] as String? ?? '';
        setState(() => _cepOk = true);
        FocusScope.of(context).nextFocus();
      } else {
        setState(() => _cepError = 'Erro ao buscar CEP (${res.statusCode}).');
      }
    } catch (_) {
      if (mounted) setState(() => _cepError = 'Sem conexão. Tente novamente.');
    } finally {
      if (mounted) setState(() => _loadingCep = false);
    }
  }

  // ── Foto de perfil ───────────────────────────
  // Comprime bastante (512px / qualidade 70) porque a imagem é salva como
  // base64 dentro do próprio documento do Firestore — sem isso um documento
  // passaria facilmente do limite de 1MB do Firestore.
  Future<void> _pickPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppTheme.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined,
                  color: AppTheme.accent),
              title: Text('Tirar foto', style: AppText.body),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined,
                  color: AppTheme.accent),
              title: Text('Escolher da galeria', style: AppText.body),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source == null) return;

    setState(() => _pickingPhoto = true);
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 70,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (mounted) setState(() => _photoBase64 = base64Encode(bytes));
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Não foi possível carregar a foto.');
      }
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  // ── Salvar ───────────────────────────────────
  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'O nome não pode ficar em branco.');
      return;
    }
    if (widget.completeProfile && (_school == null || _school!.isEmpty)) {
      setState(() => _error = 'Selecione sua escola para continuar.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _saved = false;
    });

    try {
      final user = ref.read(currentUserProvider).value;
      if (user == null) return;

      // Atualiza o documento no Firestore com todos os novos dados
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'name': name,
        'school': _school ?? user.school,
        'turma': _turma ?? user.classRoom,
        'cep': _cepCtrl.text.trim(),
        'rua': _ruaCtrl.text.trim(),
        'bairro': _bairroCtrl.text.trim(),
        'cidade': _cidadeCtrl.text.trim(),
        'estado': _estadoCtrl.text.trim(),
        'numero': _numCtrl.text.trim(),
        'complemento': _complCtrl.text.trim(),
        'photoBase64': _photoBase64,
      });

      final snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (snap.data() != null) {
        final refreshed = AppUser.fromMap(snap.data()!, user.uid);
        ref.read(currentUserProvider.notifier).setUser(refreshed);
      }

      if (mounted) setState(() => _saved = true);
      await Future.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;
      if (widget.completeProfile) {
        // Não há tela anterior na pilha (viemos de pushNamedAndRemoveUntil
        // no login com Google), então em vez de pop() seguimos para a Home.
        Navigator.of(context)
            .pushNamedAndRemoveUntil('/home', (_) => false);
      } else {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Erro ao salvar. Tente novamente.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
          child: Column(
            children: [
              // ── Header ──
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                child: Row(
                  children: [
                    if (!widget.completeProfile)
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back_ios_new,
                            color: AppTheme.textPrimary, size: 20),
                      )
                    else
                      const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.completeProfile
                            ? 'Complete seu perfil'
                            : 'Editar Perfil',
                        style: AppText.heading3,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.completeProfile)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Text(
                    'Falta só sua escola e turma para você aparecer no ranking. 🏆',
                    style: AppText.bodyMuted,
                  ),
                ),

              // ── Formulário ──
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Foto de perfil ──
                      Center(
                        child: Column(
                          children: [
                            _pickingPhoto
                                ? const SizedBox(
                                    width: 96,
                                    height: 96,
                                    child: CircularProgressIndicator(
                                        color: AppTheme.accent),
                                  )
                                : UserAvatar(
                                    name: _nameCtrl.text,
                                    photoBase64: _photoBase64,
                                    size: 96,
                                    borderWidth: 3,
                                    borderColor: AppTheme.accent,
                                    editIcon: Icons.camera_alt_outlined,
                                    onTap: _pickPhoto,
                                  ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: _pickingPhoto ? null : _pickPhoto,
                              child: Text(
                                _photoBase64 == null
                                    ? 'Adicionar foto'
                                    : 'Trocar foto',
                                style:
                                    AppText.accentStyle.copyWith(fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),

                      // ── Dados pessoais ──
                      _sectionLabel('Dados pessoais', Icons.person_outline),
                      const SizedBox(height: 12),
                      _field(_nameCtrl, 'Nome completo', Icons.badge_outlined),

                      const SizedBox(height: 24),

                      // ── Escola e turma ──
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

                      // ── Endereço ──
                      _sectionLabel('Endereço', Icons.location_on_outlined),
                      const SizedBox(height: 4),
                      Text(
                        'Digite o CEP para preencher automaticamente',
                        style: AppText.bodyMuted.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 12),

                      // CEP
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
                                              strokeWidth: 2,
                                              color: AppTheme.accent),
                                        ),
                                      )
                                    : _cepOk
                                        ? const Icon(Icons.check_circle,
                                            color: AppTheme.success, size: 20)
                                        : null,
                              ),
                              style: AppText.body,
                              onChanged: (v) {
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
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ),
                        ],
                      ),

                      if (_cepError != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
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
                      _field(_ruaCtrl, 'Rua / Logradouro',
                          Icons.signpost_outlined),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          SizedBox(
                            width: 110,
                            child: _field(_numCtrl, 'Número', Icons.tag,
                                keyboardType: TextInputType.number),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _field(_complCtrl, 'Complemento',
                                Icons.apartment_outlined),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _field(_bairroCtrl, 'Bairro', Icons.home_work_outlined),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: _field(_cidadeCtrl, 'Cidade',
                                Icons.location_city_outlined),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 80,
                            child: _field(_estadoCtrl, 'UF', Icons.map_outlined,
                                maxLength: 2,
                                textCapitalization:
                                    TextCapitalization.characters),
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      // ── Feedback de erro ──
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
                                    style: AppText.body
                                        .copyWith(color: AppTheme.error)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // ── Feedback de sucesso ──
                      if (_saved) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppTheme.successBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_outline,
                                  color: AppTheme.success, size: 18),
                              const SizedBox(width: 8),
                              Text('Perfil atualizado!',
                                  style: AppText.body
                                      .copyWith(color: AppTheme.success)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // ── Botão salvar ──
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _loading ? null : _save,
                          icon: _loading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: AppTheme.bgDeep),
                                )
                              : const Icon(Icons.save_outlined, size: 18),
                          label: Text(
                              _loading ? 'Salvando...' : 'Salvar alterações'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helpers de UI ────────────────────────────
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
          counterText: '',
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
