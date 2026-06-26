import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/models.dart';

class LevelSelectScreen extends StatelessWidget {
  final Subject subject;
  const LevelSelectScreen({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Botão voltar
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios,
                      color: AppTheme.textMuted),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                ),
                const SizedBox(height: 20),

                // Header
                Center(
                  child: Column(
                    children: [
                      Text(subject.emoji,
                          style: const TextStyle(fontSize: 52)),
                      const SizedBox(height: 10),
                      Text(subject.label, style: AppText.heading1),
                      const SizedBox(height: 4),
                      Text('Escolha o nível de dificuldade',
                          style: AppText.bodyMuted),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // Níveis
                _LevelCard(
                  difficulty: Difficulty.facil,
                  subject: subject,
                  color: AppTheme.green,
                ),
                const SizedBox(height: 14),
                _LevelCard(
                  difficulty: Difficulty.medio,
                  subject: subject,
                  color: AppTheme.orange,
                ),
                const SizedBox(height: 14),
                _LevelCard(
                  difficulty: Difficulty.dificil,
                  subject: subject,
                  color: AppTheme.purple,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final Difficulty difficulty;
  final Subject subject;
  final Color color;

  const _LevelCard({
    required this.difficulty,
    required this.subject,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed(
        '/quiz',
        arguments: {'subject': subject, 'difficulty': difficulty},
      ),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: AppTheme.cardGradient(color),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(difficulty.emoji, style: const TextStyle(fontSize: 30)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(difficulty.label, style: AppText.heading3),
                  Text(
                    '5 perguntas • ${difficulty.timerSeconds} seg cada',
                    style: AppText.bodyMuted.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '+${difficulty.xpPerCorrect} XP',
                style: AppText.body.copyWith(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
