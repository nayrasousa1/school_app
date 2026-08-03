import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'providers/theme_provider.dart';
//import 'providers/providers.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/level_select_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/result_screen.dart';
import 'screens/ranking_medals_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'models/models.dart';

import 'controllers/auth_controller.dart';
import 'services/sound_service.dart';

import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:google_sign_in/google_sign_in.dart';

void main() {
  // CORREÇÃO — runZonedGuarded: qualquer erro não tratado (inclusive fora do
  // build, como falha de inicialização assíncrona) é capturado aqui em vez
  // de derrubar o app silenciosamente antes da primeira tela aparecer.
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    Object? initError;
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      // CORREÇÃO — google_sign_in v7 exige initialize() uma vez no startup.
      // Sem isso, authenticate() lança exceção em runtime.
      // unawaited para não bloquear caso Google Serviços esteja lento.
      unawaited(GoogleSignIn.instance.initialize().catchError((_) {}));
    } catch (e, st) {
      // CORREÇÃO — antes, uma falha aqui (ex.: configuração do Firebase
      // divergente do google-services.json) derrubava o app inteiro antes
      // de qualquer UI ser desenhada, e para o usuário parecia que o app
      // "não abre". Agora o app sobe normalmente e mostra uma tela de erro
      // recuperável, e o restante do app (quiz offline) continua funcionando.
      debugPrint('Falha ao inicializar o Firebase: $e\n$st');
      initError = e;
    }

    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    await SoundService.instance.inicializar();

    runApp(
      ProviderScope(
        child: MyApp(firebaseError: initError),
      ),
    );
  }, (error, stack) {
    debugPrint('Erro não tratado: $error\n$stack');
  });
}

class MyApp extends ConsumerWidget {
  final Object? firebaseError;
  const MyApp({super.key, this.firebaseError});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    // Observa o modo de tema atual (claro/escuro); qualquer alteração feita
    // pelo ThemeSwitchTile reconstrói o MaterialApp instantaneamente.
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      title: 'Desafio Escolar Caxiense',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      // CORREÇÃO — se o Firebase não inicializou, mostramos uma tela clara em
      // vez de deixar o app parecer travado; login com Google fica indisponível
      // mas o usuário entende o motivo e o app segue utilizável.
      home: firebaseError != null
          ? _FirebaseErrorScreen(error: firebaseError!)
          : userAsync.when(
              loading: () => const _SplashScreen(),
              error: (_, __) => const LoginScreen(),
              data: (user) {
                if (user == null) return const LoginScreen();
                // Mesma correção do login com Google: se a sessão for
                // restaurada (app reaberto) e a escola ainda estiver
                // vazia — porque o aluno fechou o app antes de completar
                // o perfil — manda completar antes da Home, senão ele
                // nunca aparece no ranking de escolas.
                if (user.school.isEmpty) {
                  return const EditProfileScreen(completeProfile: true);
                }
                return const HomeScreen();
              },
            ),
      onGenerateRoute: _onGenerateRoute,
    );
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/login':
        return _fade(const LoginScreen());

      case '/register':
        return _slide(const RegisterScreen());

      case '/home':
        return _fade(const HomeScreen());

      case '/level-select':
        final subject = settings.arguments as Subject;
        return _slide(LevelSelectScreen(subject: subject));

      case '/quiz':
        final args = settings.arguments as Map<String, dynamic>;
        return _slide(
          QuizScreen(
            subject: args['subject'] as Subject,
            difficulty: args['difficulty'] as Difficulty,
          ),
        );

      case '/result':
        final result = settings.arguments as QuizResult;
        return _fade(ResultScreen(result: result));

      case '/ranking':
        return _slide(const RankingScreen());

      case '/medals':
        return _slide(const MedalsScreen());

      case '/profile':
        return _slide(const ProfileScreen());

      case '/edit-profile':
        final args = settings.arguments as Map<String, dynamic>?;
        return _slide(EditProfileScreen(
          completeProfile: args?['completeProfile'] as bool? ?? false,
        ));

      default:
        return _fade(const LoginScreen());
    }
  }

  PageRouteBuilder<dynamic> _fade(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 250),
      );

  PageRouteBuilder<dynamic> _slide(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, animation, __, child) => SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
              .animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOut),
          ),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 280),
      );
}

class _FirebaseErrorScreen extends StatelessWidget {
  final Object error;
  const _FirebaseErrorScreen({required this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('⚠️', style: TextStyle(fontSize: 56)),
                  const SizedBox(height: 16),
                  const Text(
                    'Não foi possível conectar ao Firebase',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Verifique a conexão com a internet e a configuração do '
                    'Firebase (google-services.json / firebase_options.dart).',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white.withOpacity(0.7)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('🏆', style: TextStyle(fontSize: 64)),
              SizedBox(height: 20),
              CircularProgressIndicator(color: AppTheme.accent, strokeWidth: 2),
            ],
          ),
        ),
      ),
    );
  }
}
