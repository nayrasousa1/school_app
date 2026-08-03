import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/theme_provider.dart';

/// Switch de "Configurações" para alternar entre tema claro e escuro.
///
/// Mostra 🌞 quando o app está no tema claro e 🌙 quando está no escuro.
/// A troca é instantânea: como `themeProvider` é observado no MaterialApp
/// (via `themeMode:`), o app inteiro é reconstruído no mesmo frame, sem
/// precisar reiniciar.
class ThemeSwitchTile extends ConsumerWidget {
  const ThemeSwitchTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modo = ref.watch(themeProvider);
    final escuro = modo == ThemeMode.dark;

    return SwitchListTile(
      secondary: Text(
        escuro ? '🌙' : '🌞',
        style: const TextStyle(fontSize: 20),
      ),
      title: const Text('Tema'),
      subtitle: Text(escuro ? 'Modo escuro' : 'Modo claro'),
      value: escuro,
      onChanged: (_) => ref.read(themeProvider.notifier).alternarTema(),
    );
  }
}
