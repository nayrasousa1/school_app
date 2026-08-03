import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  // ── Cores principais ──────────────────────────────────────────
  static const Color bgDeep = Color(0xFF1A1060);
  static const Color bgCard = Color(0xFF2D1D8C);
  static const Color bgCardDark = Color(0xFF0E0840);
  static const Color accent = Color(0xFFF7C948);
  static const Color purple = Color(0xFF7C3AED);
  static const Color teal = Color(0xFF0891B2);
  static const Color green = Color(0xFF059669);
  static const Color orange = Color(0xFFD97706);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFFA89DE0);
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color successBg = Color(0xFF065F46);
  static const Color errorBg = Color(0xFF7F1D1D);

  // ── Cores exclusivas do tema claro ──────────────────────────────
  // Mantêm a mesma identidade (roxo/dourado) usada no tema escuro,
  // só trocando os fundos e o texto para uma paleta clara.
  static const Color lightBg = Color(0xFFF5F3FF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF1A1060);
  static const Color lightTextMuted = Color(0xFF6B5FA8);

  // ── Gradientes ────────────────────────────────────────────────
  static const LinearGradient bgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1A1060), Color(0xFF0E0840)],
  );

  static LinearGradient cardGradient(Color color) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
       colors: [
          color,
          color.withValues(alpha: 0.75),
        ],
      );

  // ── Tema principal ────────────────────────────────────────────
  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: bgDeep,
        colorScheme: const ColorScheme.dark(
          primary: purple,
          secondary: accent,
          surface: bgCard,
        ),
        textTheme: GoogleFonts.nunitoTextTheme().apply(
          bodyColor: textPrimary,
          displayColor: textPrimary,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: bgDeep,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle:
                GoogleFonts.nunito(fontWeight: FontWeight.w800, fontSize: 16),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: textMuted,
            side: const BorderSide(color: bgCard, width: 2),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            padding: const EdgeInsets.symmetric(vertical: 14),
            textStyle:
                GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 15),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: bgCard,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: accent, width: 1.5),
          ),
          hintStyle: GoogleFonts.nunito(color: textMuted, fontSize: 14),
          labelStyle: GoogleFonts.nunito(color: textMuted, fontSize: 14),
        ),
      );

  // ── Tema escuro ────────────────────────────────────────────────
  // É o mesmo ThemeData de sempre (`theme`), só exposto com um nome
  // explícito para uso junto de `darkTheme:` no MaterialApp.
  static ThemeData get darkTheme => theme;

  // ── Tema claro ─────────────────────────────────────────────────
  // Reaproveita os mesmos botões, cantos arredondados e fonte do tema
  // escuro — muda só o que precisa mudar para ficar legível em fundo
  // claro: cores de fundo, superfície e texto.
  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: lightBg,
        colorScheme: const ColorScheme.light(
          primary: purple,
          secondary: accent,
          surface: lightCard,
        ),
        textTheme: GoogleFonts.nunitoTextTheme().apply(
          bodyColor: lightTextPrimary,
          displayColor: lightTextPrimary,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: bgDeep,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle:
                GoogleFonts.nunito(fontWeight: FontWeight.w800, fontSize: 16),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: purple,
            side: const BorderSide(color: purple, width: 2),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            padding: const EdgeInsets.symmetric(vertical: 14),
            textStyle:
                GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 15),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: lightCard,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: purple, width: 1.5),
          ),
          hintStyle: GoogleFonts.nunito(color: lightTextMuted, fontSize: 14),
          labelStyle: GoogleFonts.nunito(color: lightTextMuted, fontSize: 14),
        ),
      );
}

// ── Estilos de texto ──────────────────────────────────────────
class AppText {
  AppText._();

  static TextStyle get heading1 => GoogleFonts.nunito(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: AppTheme.textPrimary,
      );

  static TextStyle get heading2 => GoogleFonts.nunito(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppTheme.textPrimary,
      );

  static TextStyle get heading3 => GoogleFonts.nunito(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: AppTheme.textPrimary,
      );

  static TextStyle get body => GoogleFonts.nunito(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppTheme.textPrimary,
      );

  static TextStyle get bodyMuted => GoogleFonts.nunito(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: AppTheme.textMuted,
      );

  static TextStyle get label => GoogleFonts.nunito(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppTheme.textMuted,
        letterSpacing: 0.5,
      );

  static TextStyle get accentStyle => GoogleFonts.nunito(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppTheme.accent,
      );
}
