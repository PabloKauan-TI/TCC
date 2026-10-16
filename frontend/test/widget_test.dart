import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/pages/sign_in_screen.dart';

void main() {
  testWidgets('SignInScreen render test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SignInScreen(),
      ),
    );

    // Verifica presença dos elementos essenciais da tela de login
    expect(find.text('Pulse Energy'), findsOneWidget);
    expect(find.text('Acesse o sistema de monitoramento'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Entrar'), findsOneWidget);
  });
}
