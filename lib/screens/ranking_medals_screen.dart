
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/widgets.dart';
import '../models/models.dart';
import '../core/theme/app_theme.dart';
import '../providers/providers.dart';
import '../controllers/auth_controller.dart';


// ─────────────────────────────────────────────
//  RANKING
// ─────────────────────────────────────────────
class RankingScreen extends ConsumerWidget {
  const RankingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rankingAsync = ref.watch(rankingProvider);
    final userAsync = ref.watch(currentUserProvider);
    final mySchool = userAsync.value?.school ?? '';

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                color: AppTheme.bgCard,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios,
                              color: AppTheme.textMuted),
                          onPressed: () => Navigator.pop(context),
                          padding: EdgeInsets.zero,
                        ),
                        const SizedBox(width: 6),
                        Text('Ranking Geral', style: AppText.heading2),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('Semana atual • Caxias - MA',
                        style: AppText.bodyMuted),
                    const SizedBox(height: 14),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: const [
                          _TabChip(label: 'Escolas', active: true),
                          SizedBox(width: 8),
                          _TabChip(label: 'Alunos'),
                          SizedBox(width: 8),
                          _TabChip(label: 'Turmas'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: rankingAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: AppTheme.accent),
                  ),
                  error: (_, __) => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off,
                            color: AppTheme.textMuted, size: 40),
                        const SizedBox(height: 12),
                        Text('Erro ao carregar ranking',
                            style: AppText.bodyMuted),
                      ],
                    ),
                  ),
                  data: (entries) => entries.isEmpty
                      ? Center(
                          child: Text(
                            'Nenhuma escola no ranking ainda.\nComplete um quiz para aparecer!',
                            style: AppText.bodyMuted,
                            textAlign: TextAlign.center,
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: entries.length,
                          itemBuilder: (_, i) => RankingCard(
                            entry: entries[i],
                            isCurrentSchool:
                                entries[i].schoolName == mySchool,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  final String label;
  final bool active;
  const _TabChip({required this.label, this.active = false});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active
              ? AppTheme.accent.withOpacity(0.15)
              : AppTheme.bgDeep,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: AppText.body.copyWith(
            fontSize: 13,
            color: active ? AppTheme.accent : AppTheme.textMuted,
          ),
        ),
      );
}

// ─────────────────────────────────────────────
//  MEDALHAS
// ─────────────────────────────────────────────
class MedalsScreen extends ConsumerWidget {
  const MedalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final unlocked = userAsync.value?.medalIds.toSet() ?? {};

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios,
                          color: AppTheme.textMuted),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                    ),
                    const SizedBox(width: 6),
                    Text('Minhas Medalhas', style: AppText.heading2),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${unlocked.length} de ${Medal.allMedals.length} conquistadas',
                  style: AppText.bodyMuted,
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      // CORREÇÃO — childAspectRatio: 1.1 deixava o card
                      // achatado demais: descrições longas estouravam a
                      // altura disponível, o Flutter tentava expandir o
                      // item e um dos cards acabava ocupando a largura
                      // total da tela (parecia um "botão grande"). Usar
                      // mainAxisExtent fixa a altura em px, independente
                      // do conteúdo, e o texto usa overflow: ellipsis
                      // para não vazar.
                      mainAxisExtent: 150,
                    ),
                    itemCount: Medal.allMedals.length,
                    itemBuilder: (_, i) {
                      final medal = Medal.allMedals[i];
                      final isUnlock = unlocked.contains(medal.id);
                      return _MedalCard(medal: medal, unlocked: isUnlock);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MedalCard extends StatelessWidget {
  final Medal medal;
  final bool unlocked;
  const _MedalCard({required this.medal, required this.unlocked});

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
        opacity: unlocked ? 1.0 : 0.4,
        duration: const Duration(milliseconds: 300),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: unlocked ? AppTheme.bgCard : AppTheme.bgCardDark,
            borderRadius: BorderRadius.circular(18),
            border: unlocked
                ? Border.all(color: AppTheme.purple.withOpacity(0.5))
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                unlocked ? medal.emoji : '🔒',
                style: const TextStyle(fontSize: 32),
              ),
              const SizedBox(height: 6),
              Text(
                medal.title,
                style: AppText.body.copyWith(
                    fontWeight: FontWeight.w700, fontSize: 12),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                medal.description,
                style: AppText.bodyMuted.copyWith(fontSize: 10),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
}
