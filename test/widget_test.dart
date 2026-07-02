import 'package:desafio_escolar_caxiense/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '';

void main() {
  testWidgets('App theme carrega sem erros', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.theme,
          home: const Scaffold(
            body: Center(child: Text('Desafio Escolar Caxiense')),
          ),
        ),
      ),
    );

    expect(find.text('Desafio Escolar Caxiense'), findsOneWidget);
  });
}
