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

// Abre o menu de perfil num bottom sheet, ancorado visualmente no avatar
// do canto superior esquerdo. Reúne num só lugar as ações relacionadas ao
// aluno: ver perfil, editar perfil, medalhas e sair.
void _showProfileMenu(BuildContext context, WidgetRef ref) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppTheme.bgCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      Widget item(IconData icon, String label, VoidCallback onTap,
              {Color? color}) =>
          ListTile(
            leading: Icon(icon, color: color ?? AppTheme.accent),
            title: Text(label,
                style: AppText.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                )),
            onTap: () {
              Navigator.of(sheetContext).pop();
              onTap();
            },
          );

      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.textMuted.withOpacity(0.4),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 12),
            item(Icons.person_outline, 'Meu perfil',
                () => Navigator.of(context).pushNamed('/profile')),
            item(Icons.edit_outlined, 'Editar perfil',
                () => Navigator.of(context).pushNamed('/edit-profile')),
            item(Icons.emoji_events_outlined, 'Minhas medalhas',
                () => Navigator.of(context).pushNamed('/medals')),
            const Divider(height: 1),
            item(Icons.logout, 'Sair', color: AppTheme.error, () async {
              await ref.read(localProfileServiceProvider).logout();
              ref.read(currentUserProvider.notifier).clearUser();
              if (context.mounted) {
                Navigator.of(context)
                    .pushNamedAndRemoveUntil('/login', (_) => false);
              }
            }),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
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
                // Avatar do aluno — agora clicável: toca para abrir o menu
                // de perfil (ver perfil, editar, medalhas, sair). Fica no
                // canto superior esquerdo, com foto quando o aluno tiver
                // uma cadastrada, para ficar bem mais visível/identificável.
                UserAvatar(
                  name: user.name,
                  photoBase64: user.photoBase64,
                  size: 48,
                  borderWidth: 2,
                  onTap: () => _showProfileMenu(context, ref),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _showProfileMenu(context, ref),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(user.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.body
                                      .copyWith(fontWeight: FontWeight.w700)),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.expand_more,
                                size: 18, color: AppTheme.textMuted),
                          ],
                        ),
                        Text('${user.school} • ${user.classRoom}',
                            overflow: TextOverflow.ellipsis,
                            style: AppText.bodyMuted.copyWith(fontSize: 11)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.bgCard,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('⭐ Nível ${user.level}',
                      style: AppText.accentStyle.copyWith(fontSize: 12)),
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
                                        style: AppText.body
                                            .copyWith(fontSize: 13))),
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
