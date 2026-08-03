import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Chave usada para persistir a preferência de tema no SharedPreferences.
const _kTemaModoKey = 'tema_modo';

/// Controla o [ThemeMode] atual do aplicativo (claro/escuro).
///
/// A escolha do usuário é carregada automaticamente ao abrir o app (no
/// construtor) e salva no SharedPreferences sempre que é alterada, para
/// que a preferência persista entre sessões.
class ThemeNotifier extends StateNotifier<ThemeMode> {
  // CORREÇÃO/PADRÃO — o app sempre foi visualmente escuro (AppTheme.theme
  // usa ColorScheme.dark), então o modo escuro é o padrão até a preferência
  // salva ser carregada — evita um "flash" para claro na primeira tela.
  ThemeNotifier() : super(ThemeMode.dark) {
    _carregarPreferencia();
  }

  /// Lê a preferência salva assim que o app inicia. Se não houver nada
  /// salvo ainda (primeira execução), mantém o tema escuro padrão.
  Future<void> _carregarPreferencia() async {
    final prefs = await SharedPreferences.getInstance();
    final salvo = prefs.getString(_kTemaModoKey);

    if (salvo == 'light') {
      state = ThemeMode.light;
    } else if (salvo == 'dark') {
      state = ThemeMode.dark;
    }
    // Se `salvo` for nulo (nunca configurado), o estado inicial definido
    // no construtor (ThemeMode.dark) é mantido.
  }

  /// Alterna entre claro e escuro instantaneamente e persiste a escolha.
  Future<void> alternarTema() async {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kTemaModoKey,
      state == ThemeMode.dark ? 'dark' : 'light',
    );
  }
}

/// Provider Riverpod que expõe o [ThemeNotifier] para o restante do app.
///
/// Uso:
/// - Ler o tema atual:      `ref.watch(themeProvider)`
/// - Alternar o tema:       `ref.read(themeProvider.notifier).alternarTema()`
final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>(
  (ref) => ThemeNotifier(),
);
