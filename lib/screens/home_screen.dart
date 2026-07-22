import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/widgets.dart';
import '../models/models.dart';
import '../core/theme/app_theme.dart';
import '../providers/providers.dart';
import '../controllers/auth_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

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
              child: Text('Erro ao carregar perfil.'),
            ),
            data: (user) {
              if (user == null) return const SizedBox.shrink();
              return _HomeContent(user: user);
            },
          ),
        ),
      ),
    );
  }
}

class _HomeContent extends ConsumerWidget {
  final AppUser user;
  const _HomeContent({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rankingAsync = ref.watch(rankingProvider);

    return CustomScrollView(
      slivers: [
        // ── Top bar ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                // Avatar
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.accent,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Center(
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                      style: AppText.heading2.copyWith(color: AppTheme.bgDeep),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name,
                          style: AppText.body
                              .copyWith(fontWeight: FontWeight.w700)),
                      Text('${user.school} • ${user.classRoom}',
                          style: AppText.bodyMuted.copyWith(fontSize: 11)),
                    ],
                  ),
                ),
                // Menu de opções
                PopupMenuButton<String>(
                  color: AppTheme.bgCard,
                  icon: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('⭐ Nível ${user.level}',
                        style: AppText.accentStyle.copyWith(fontSize: 12)),
                  ),
                  onSelected: (value) async {
                    if (value == 'profile') {
                      Navigator.of(context).pushNamed('/profile');
                    } else if (value == 'medals') {
                      Navigator.of(context).pushNamed('/medals');
                    } else if (value == 'logout') {
                      await ref.read(localProfileServiceProvider).logout();
                      ref.read(currentUserProvider.notifier).clearUser();
                      if (context.mounted) {
                        Navigator.of(context)
                            .pushNamedAndRemoveUntil('/login', (_) => false);
                      }
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'profile',
                      child: Row(children: [
                        const Text('👤 '),
                        Text('Meu Perfil', style: AppText.body),
                      ]),
                    ),
                    PopupMenuItem(
                      value: 'medals',
                      child: Row(children: [
                        const Text('🏅 '),
                        Text('Minhas Medalhas', style: AppText.body),
                      ]),
                    ),
                    PopupMenuItem(
                      value: 'logout',
                      child: Row(children: [
                        const Icon(Icons.logout,
                            color: AppTheme.textMuted, size: 16),
                        const SizedBox(width: 6),
                        Text('Sair', style: AppText.bodyMuted),
                      ]),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // ── XP Bar ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: XpBar(xp: user.xp, level: user.level),
          ),
        ),

        // ── Streak ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: StreakBadge(days: user.streakDays),
          ),
        ),

        // ── Matérias ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
            child: Text('Escolha a matéria', style: AppText.label),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.0,
            ),
            delegate: SliverChildListDelegate([
              MateriaCard(
                subject: Subject.portugues,
                progress: 0.74,
                level: 3,
                onTap: () => Navigator.of(context).pushNamed(
                  '/level-select',
                  arguments: Subject.portugues,
                ),
              ),
              MateriaCard(
                subject: Subject.matematica,
                progress: 0.41,
                level: 2,
                onTap: () => Navigator.of(context).pushNamed(
                  '/level-select',
                  arguments: Subject.matematica,
                ),
              ),
              MateriaCard(
                subject: Subject.geografia,
                progress: 0.0,
                level: 1,
                onTap: () => Navigator.of(context).pushNamed(
                  '/level-select',
                  arguments: Subject.geografia,
                ),
              ),
              const MateriaCard(subject: Subject.portugues, locked: true),
              const MateriaCard(subject: Subject.matematica, locked: true),
            ]),
          ),
        ),

        // ── Ranking mini ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
            child: Text('Ranking das escolas', style: AppText.label),
          ),
        ),
        SliverToBoxAdapter(
          child: GestureDetector(
            onTap: () => Navigator.of(context).pushNamed('/ranking'),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(18),
              ),
              child: rankingAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(
                        color: AppTheme.accent, strokeWidth: 2),
                  ),
                ),
                error: (_, __) =>
                    Text('Erro ao carregar ranking', style: AppText.bodyMuted),
                data: (entries) => Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Top escolas esta semana',
                            style: AppText.bodyMuted.copyWith(fontSize: 13)),
                        Text('Ver tudo →',
                            style: AppText.accentStyle.copyWith(fontSize: 11)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (entries.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text('Nenhuma escola no ranking ainda.',
                            style: AppText.bodyMuted),
                      )
                    else
                      ...entries.take(3).map((e) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                Text(e.positionEmoji,
                                    style: const TextStyle(fontSize: 18)),
                                const SizedBox(width: 10),
                                Expanded(
                                    child: Text(e.schoolName,
                                        style:
                                            AppText.body.copyWith(fontSize: 13))),
                                Text('${e.totalPoints} pts',
                                    style: AppText.bodyMuted
                                        .copyWith(fontSize: 12)),
                              ],
                            ),
                          )),
                  ],
                ),
              ),
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 40)),
      ],
    );
  }
}
