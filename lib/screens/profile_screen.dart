import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/auth_controller.dart';
import '../core/theme/app_theme.dart';
import '../models/models.dart';
import '../widgets/user_avatar.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return userAsync.when(
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),

      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Perfil')),
        body: Center(
          child: Text(
            'Erro ao carregar perfil.',
            style: AppText.body,
          ),
        ),
      ),

      data: (user) {
        if (user == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Perfil')),
            body: Center(
              child: Text(
                'Usuário não encontrado.',
                style: AppText.body,
              ),
            ),
          );
        }

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: AppTheme.bgGradient,
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    UserAvatar(
                      name: user.name,
                      photoBase64: user.photoBase64,
                      size: 110,
                      borderWidth: 3,
                      borderColor: AppTheme.accent,
                    ),

                    const SizedBox(height: 18),

                    Text(
                      user.name,
                      style: AppText.heading2,
                      textAlign: TextAlign.center,
                    ),

                 _InfoCard(
                      icon: Icons.stars,
                      title: 'XP',
                      value: '${user.xp} XP',
                    ),
                    const SizedBox(height: 16),
                    _InfoCard(
                      icon: Icons.workspace_premium_outlined,
                      title: 'Nível',
                      value: '${user.level}',
                    ),
                    const SizedBox(height: 16),
                    _InfoCard(
                      icon: Icons.local_fire_department_outlined,
                      title: 'Sequência',
                      value: '${user.streakDays} dias',
                    ),
                    const SizedBox(height: 16),
                    _InfoCard(
                      icon: Icons.check_circle_outline,
                      title: 'Total de Acertos',
                      value: '${user.totalCorrect}',
                    ),

                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.edit),
                        label: const Text('Editar Perfil'),
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const EditProfileScreen(),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.logout),
                        label: const Text('Sair'),
                        onPressed: () async {
                          await ref
                              .read(currentUserProvider.notifier)
                              .logout();
                        },
                      ),
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppTheme.accent,
            size: 26,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppText.label.copyWith(
                    color: AppTheme.accent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: AppText.body,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
