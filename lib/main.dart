import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'providers/providers.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/level_select_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/result_screen.dart';
import 'screens/ranking_medals_screen.dart';
import 'models/models.dart';

import '../controllers/auth_controller.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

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

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return MaterialApp(
      title: 'Desafio Escolar Caxiense',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: userAsync.when(
        loading: () => const _SplashScreen(),
        error:   (_, __) => const LoginScreen(),
        data: (user) => user == null ? const LoginScreen() : const HomeScreen(),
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
            subject:    args['subject']    as Subject,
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
      position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(
        CurvedAnimation(parent: animation, curve: Curves.easeOut),
      ),
      child: child,
    ),
    transitionDuration: const Duration(milliseconds: 280),
  );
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
