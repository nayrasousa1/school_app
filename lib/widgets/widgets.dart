import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../models/models.dart';
import '../core/theme/app_theme.dart';
import '../services/sound_service.dart';

export 'user_avatar.dart';

// ─────────────────────────────────────────────
//  BOTÃO PRIMÁRIO
// ─────────────────────────────────────────────
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool outlined;
  final IconData? icon;

  const AppButton({
    super.key,
    required this.label,
    this.onTap,
    this.outlined = false,
    this.icon,
  });

  void _onTap() {
    if (onTap == null) return;
    SoundService.instance.tocar(SomTipo.clique);
    onTap!();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: outlined
          ? OutlinedButton.icon(
              onPressed: onTap == null ? null : _onTap,
              icon:
                  icon != null ? Icon(icon, size: 18) : const SizedBox.shrink(),
              label: Text(label),
            )
          : ElevatedButton.icon(
              onPressed: onTap == null ? null : _onTap,
              icon:
                  icon != null ? Icon(icon, size: 18) : const SizedBox.shrink(),
              label: Text(label),
            ),
    );
  }
}

// ─────────────────────────────────────────────
//  BARRA DE XP
// ─────────────────────────────────────────────
class XpBar extends StatelessWidget {
  final int xp;
  final int level;

  const XpBar({super.key, required this.xp, required this.level});

  @override
  Widget build(BuildContext context) {
    final xpForNext = level * 1000;
    final progress = xpForNext == 0 ? 0.0 : (xp % xpForNext) / xpForNext;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('XP: $xp / $xpForNext', style: AppText.label),
            Text('Próximo: Nível ${level + 1}', style: AppText.label),
          ],
        ),
        const SizedBox(height: 6),
        LinearPercentIndicator(
          percent: progress.clamp(0.0, 1.0),
          lineHeight: 8,
          backgroundColor: AppTheme.bgCard,
          progressColor: AppTheme.accent,
          barRadius: const Radius.circular(20),
          padding: EdgeInsets.zero,
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  BADGE DE SEQUÊNCIA
// ─────────────────────────────────────────────
class StreakBadge extends StatelessWidget {
  final int days;
  const StreakBadge({super.key, required this.days});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Text('🔥', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sequência de dias', style: AppText.body),
                Text(
                  days > 0
                      ? 'Incrível! $days dia${days > 1 ? 's' : ''} seguidos!'
                      : 'Continue estudando hoje!',
                  style: AppText.bodyMuted,
                ),
              ],
            ),
          ),
          Text(
            '$days',
            style:
                AppText.heading1.copyWith(color: AppTheme.accent, fontSize: 26),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CARD DE MATÉRIA
// ─────────────────────────────────────────────
class MateriaCard extends StatelessWidget {
  final Subject subject;
  final double progress;
  final int level;
  final bool locked;
  final VoidCallback? onTap;

  const MateriaCard({
    super.key,
    required this.subject,
    this.progress = 0,
    this.level = 1,
    this.locked = false,
    this.onTap,
  });

  Color get _color {
    switch (subject) {
      case Subject.portugues:
        return const Color(0xFF7C3AED);

      case Subject.matematica:
        return const Color(0xFF0891B2);

      case Subject.geografia:
        return const Color(0xFF059669); // Verde
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: locked || onTap == null
          ? null
          : () {
              SoundService.instance.tocar(SomTipo.clique);
              onTap!();
            },
      child: AnimatedOpacity(
        opacity: locked ? 0.5 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppTheme.cardGradient(_color),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(subject.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(height: 8),
              Text(subject.label, style: AppText.heading3),
              Text(
                locked
                    ? 'Em breve'
                    : 'Nível $level • ${(progress * 100).round()}%',
                style: AppText.bodyMuted.copyWith(fontSize: 11),
              ),
              const SizedBox(height: 8),
              if (!locked)
                LinearPercentIndicator(
                  percent: progress.clamp(0.0, 1.0),
                  lineHeight: 4,
                  backgroundColor: Colors.white24,
                  progressColor: Colors.white,
                  barRadius: const Radius.circular(10),
                  padding: EdgeInsets.zero,
                )
              else
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('Em breve',
                      style: AppText.label.copyWith(color: Colors.white70)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  BOTÃO DE OPÇÃO DO QUIZ
// ─────────────────────────────────────────────
enum OptionState { idle, correct, wrong, disabled }

class OptionButton extends StatelessWidget {
  final String label;
  final int index;
  final OptionState state;
  final VoidCallback? onTap;

  const OptionButton({
    super.key,
    required this.label,
    required this.index,
    this.state = OptionState.idle,
    this.onTap,
  });

  static const _letters = ['A', 'B', 'C', 'D'];

  Color get _bg {
    switch (state) {
      case OptionState.correct:
        return AppTheme.successBg;
      case OptionState.wrong:
        return AppTheme.errorBg;
      case OptionState.disabled:
        return AppTheme.bgCard.withOpacity(0.5);
      default:
        return AppTheme.bgCard;
    }
  }

  Color get _border {
    switch (state) {
      case OptionState.correct:
        return AppTheme.success;
      case OptionState.wrong:
        return AppTheme.error;
      default:
        return Colors.transparent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: state == OptionState.idle ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _border, width: 2),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: Colors.white12,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  index < _letters.length ? _letters[index] : '?',
                  style: AppText.body
                      .copyWith(fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: AppText.body)),
            if (state == OptionState.correct)
              const Icon(Icons.check_circle, color: AppTheme.success, size: 18),
            if (state == OptionState.wrong)
              const Icon(Icons.cancel, color: AppTheme.error, size: 18),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CHIP DE MEDALHA
// ─────────────────────────────────────────────
class MedalChip extends StatelessWidget {
  final Medal medal;
  final bool highlight;

  const MedalChip({super.key, required this.medal, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: highlight ? AppTheme.purple : AppTheme.bgCard,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(medal.emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Text(medal.title, style: AppText.body.copyWith(fontSize: 13)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CARD DE RANKING
// ─────────────────────────────────────────────
class RankingCard extends StatelessWidget {
  final RankingEntry entry;
  final bool isCurrentSchool;

  const RankingCard({
    super.key,
    required this.entry,
    this.isCurrentSchool = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isCurrentSchool ? const Color(0xFF3B1F8C) : AppTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: isCurrentSchool
            ? Border.all(color: AppTheme.purple, width: 1.5)
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Text(
              entry.positionEmoji,
              style: const TextStyle(fontSize: 20),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.schoolName,
                  style: AppText.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isCurrentSchool ? const Color(0xFFC4B5FD) : null,
                  ),
                ),
                Text(
                  '${entry.studentCount} aluno${entry.studentCount != 1 ? 's' : ''}',
                  style: AppText.bodyMuted.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${entry.totalPoints}',
                style: AppText.heading3
                    .copyWith(color: AppTheme.accent, fontSize: 15),
              ),
              Text('pts', style: AppText.label),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  TIMER WIDGET
// ─────────────────────────────────────────────
class QuizTimerWidget extends StatelessWidget {
  final int seconds;
  final int maxSeconds;

  const QuizTimerWidget({
    super.key,
    required this.seconds,
    required this.maxSeconds,
  });

  bool get isUrgent => seconds <= 5;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: isUrgent ? const Color(0xFF7F1D1D) : AppTheme.bgCard,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.timer_outlined,
            size: 14,
            color: isUrgent ? const Color(0xFFFCA5A5) : AppTheme.accent,
          ),
          const SizedBox(width: 4),
          Text(
            '$seconds',
            style: AppText.heading3.copyWith(
              color: isUrgent ? const Color(0xFFFCA5A5) : AppTheme.accent,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
