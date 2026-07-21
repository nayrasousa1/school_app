import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/auth_controller.dart';
import '../core/theme/app_theme.dart';
import '../models/models.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: userAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppTheme.accent),
            ),
            error: (_, __) => const Center(
              child: Text('Erro ao carregar perfil.',
                  style: TextStyle(color: Colors.white)),
            ),
            data: (user) {
              if (user == null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil('/login', (_) => false);
                });
                return const SizedBox.shrink();
              }
              return _ProfileContent(user: user);
            },
          ),
        ),
      ),
    );
  }
}

class _ProfileContent extends ConsumerWidget {
  final AppUser user;
  const _ProfileContent({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomScrollView(
      slivers: [
        // ── App Bar ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_ios_new,
                      color: AppTheme.textPrimary, size: 20),
                ),
                Expanded(
                  child: Text('Meu Perfil', style: AppText.heading3),
                ),
              ],
            ),
          ),
        ),

        // ── Avatar + Nome ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              children: [
                // Avatar grande
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: AppTheme.purple,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.accent, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.purple.withOpacity(0.5),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                      style: AppText.heading1.copyWith(
                        fontSize: 38,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  user.name,
                  style: AppText.heading2,
                  textAlign: TextAlign.center,
                ),
                if (user.school.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    user.school,
                    style: AppText.bodyMuted,
                    textAlign: TextAlign.center,
                  ),
                ],
                if (user.classRoom.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Turma: ${user.classRoom}',
                      style: AppText.label.copyWith(
                          fontSize: 12, color: AppTheme.accent),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        // ── Banner de perfil incompleto ──
        if (user.school.isEmpty || user.classRoom.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.orange.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: AppTheme.orange.withOpacity(0.5), width: 1),
                ),
                child: Row(
                  children: [
                    const Text('⚠️', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Seu perfil está incompleto. Adicione escola, turma e endereço.',
                        style: AppText.bodyMuted
                            .copyWith(color: AppTheme.orange, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

        // ── Botão editar perfil ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.accent,
                  side: const BorderSide(color: AppTheme.accent, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => Navigator.of(context).pushNamed('/edit-profile'),
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Editar perfil',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ),

        // ── Cards de estatísticas ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _StatCard(
                    emoji: '⭐',
                    label: 'Nível',
                    value: '${user.level}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    emoji: '✨',
                    label: 'XP Total',
                    value: '${user.xp}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    emoji: '🔥',
                    label: 'Streak',
                    value: '${user.streakDays}d',
                  ),
                ),
              ],
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 12)),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _StatCard(
                    emoji: '✅',
                    label: 'Acertos',
                    value: '${user.totalCorrect}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    emoji: '🏅',
                    label: 'Medalhas',
                    value: '${user.medalIds.length}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    emoji: '📅',
                    label: 'Último jogo',
                    value: user.lastPlayedAt != null
                        ? _formatDate(user.lastPlayedAt!)
                        : '—',
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── Barra de XP ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Progresso para Nível ${user.level + 1}',
                          style: AppText.bodyMuted.copyWith(fontSize: 13)),
                      Text(
                        '${user.xp % user.xpForNextLevel} / ${user.xpForNextLevel} XP',
                        style: AppText.accentStyle.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: user.xpProgress.clamp(0.0, 1.0),
                      backgroundColor: AppTheme.bgDeep,
                      valueColor:
                          const AlwaysStoppedAnimation(AppTheme.accent),
                      minHeight: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // ── Medalhas ──
        if (user.medalIds.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Text('Medalhas conquistadas', style: AppText.label),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: user.medalIds
                      .map((id) => _MedalChip(medalId: id))
                      .toList(),
                ),
              ),
            ),
          ),
        ],

        // ── Botão Sair ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.error,
                side: const BorderSide(color: AppTheme.error, width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () async {
                await ref.read(currentUserProvider.notifier).logout();
                if (context.mounted) {
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil('/login', (_) => false);
                }
              },
              icon: const Icon(Icons.logout, size: 18),
              label: const Text('Sair da conta',
                  style: TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15)),
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 40)),
      ],
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt).inDays;
    if (diff == 0) return 'Hoje';
    if (diff == 1) return 'Ontem';
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}';
  }
}

class _StatCard extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;

  const _StatCard({
    required this.emoji,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppText.heading3.copyWith(fontSize: 18),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppText.label.copyWith(fontSize: 10),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _MedalChip extends StatelessWidget {
  final String medalId;
  const _MedalChip({required this.medalId});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.bgDeep,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.accent.withOpacity(0.4)),
      ),
      child: Text(
        '🏅 $medalId',
        style: AppText.bodyMuted.copyWith(fontSize: 12),
      ),
    );
  }
}
