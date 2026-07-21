import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/widgets.dart';
import '../models/models.dart';
import '../core/theme/app_theme.dart';
import '../providers/providers.dart';
import '../controllers/auth_controller.dart';

class ResultScreen extends ConsumerStatefulWidget {
  final QuizResult result;
  const ResultScreen({super.key, required this.result});

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  List<String> _newMedalIds = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scaleAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.elasticOut);
    _fadeAnim  = CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn);
    _saveResult();
  }

  Future<void> _saveResult() async {
    setState(() => _saving = true);
    try {
      final user = ref.read(currentUserProvider).value;
      if (user != null) {
        final oldMedals = Set<String>.from(user.medalIds);
        final updated   = await ref
            .read(localProfileServiceProvider)
            .saveQuizResult(user: user, result: widget.result);
        final newMedals = updated.medalIds
            .where((id) => !oldMedals.contains(id))
            .toList();
        if (mounted) setState(() => _newMedalIds = newMedals);
        // CORREÇÃO 4 — injeta o AppUser atualizado direto no notifier.
        // Zero releitura de disco: XP e medalhas já estão no objeto.
        ref.read(currentUserProvider.notifier).updateUser(updated);
      }
    } catch (_) {
      // Falha silenciosa
    } finally {
      if (mounted) {
        setState(() => _saving = false);
        _animCtrl.forward();
      }
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  String get _accuracy => '${(widget.result.accuracy * 100).round()}%';

  @override
  Widget build(BuildContext context) {
    final r = widget.result;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // ── Troféu animado ───────────────────────────
                  ScaleTransition(
                    scale: _scaleAnim,
                    child: Text(
                      r.trophyEmoji,
                      style: const TextStyle(fontSize: 80),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(r.title, style: AppText.heading1),
                  const SizedBox(height: 6),
                  Text(
                    'Você completou o quiz de ${r.subject.label}',
                    style: AppText.bodyMuted,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),

                  // ── Cards de estatísticas ────────────────────
                  Row(
                    children: [
                      _StatCard(
                          value: '${r.correctAnswers}/${r.totalQuestions}',
                          label: 'Acertos'),
                      const SizedBox(width: 10),
                      _StatCard(value: '+${r.xpEarned}', label: 'XP ganho'),
                      const SizedBox(width: 10),
                      _StatCard(value: _accuracy, label: 'Precisão'),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── Salvando ─────────────────────────────────
                  if (_saving)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                                color: AppTheme.accent, strokeWidth: 2),
                          ),
                          const SizedBox(width: 8),
                          Text('Salvando resultado...', style: AppText.bodyMuted),
                        ],
                      ),
                    ),

                  // ── Novas medalhas ───────────────────────────
                  if (_newMedalIds.isNotEmpty) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Conquistas desbloqueadas!', style: AppText.label),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _newMedalIds.map((id) {
                        final medal = Medal.allMedals.firstWhere(
                          (m) => m.id == id,
                          orElse: () => const Medal(
                              id: '',
                              emoji: '🏅',
                              title: 'Nova medalha',
                              description: ''),
                        );
                        return MedalChip(medal: medal, highlight: true);
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // ── Badges de performance ────────────────────
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (r.correctAnswers > 0)
                        const MedalChip(
                          medal: Medal(
                              id: 'streak',
                              emoji: '🔥',
                              title: 'Sequência ativa',
                              description: ''),
                        ),
                      if (r.xpEarned >= r.difficulty.xpPerCorrect * 4)
                        const MedalChip(
                          medal: Medal(
                              id: 'sharp',
                              emoji: '🎯',
                              title: 'Ótima pontaria!',
                              description: ''),
                          highlight: true,
                        ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // ── Botões ───────────────────────────────────
                  AppButton(
                    label: 'Jogar novamente 🎮',
                    onTap: () {
                      Navigator.of(context).pushReplacementNamed(
                        '/quiz',
                        arguments: {
                          'subject': r.subject,
                          'difficulty': r.difficulty
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    label: 'Voltar ao início',
                    outlined: true,
                    onTap: () => Navigator.of(context)
                        .pushNamedAndRemoveUntil('/home', (_) => false),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  const _StatCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Text(value,
                  style: AppText.heading2
                      .copyWith(color: AppTheme.accent, fontSize: 20)),
              const SizedBox(height: 4),
              Text(label, style: AppText.label),
            ],
          ),
        ),
      );
}
