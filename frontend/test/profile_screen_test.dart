import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/controllers/auth_controller.dart';
import 'package:frontend/models/user_model.dart';
import 'package:frontend/pages/profile_screen.dart';

void main() {
  setUp(() {
    AuthController.instance.setCurrentUser(
      const UserModel(
        id: 1,
        name: 'Pablo Kauan',
        email: 'pablo@example.com',
        taxa: 0.85,
      ),
    );
  });

  testWidgets('ProfileScreen renders properly with user data', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: ProfileScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verifica elementos do cabeçalho
    expect(find.text('Pablo Kauan'), findsAtLeastNWidgets(1));
    expect(find.text('pablo@example.com'), findsAtLeastNWidgets(1));
    expect(find.text('ID: #1'), findsNothing);
    expect(find.textContaining('Tarifa atual: R\$ 0.85/kWh'), findsOneWidget);

    // Verifica seções principais
    expect(find.text('Dados Cadastrais'), findsOneWidget);
    expect(find.text('Impacto da Tarifa no Sistema'), findsOneWidget);
    expect(find.text('Segurança & Senha'), findsOneWidget);

    // Verifica botões de ação
    expect(find.text('Salvar Alterações'), findsOneWidget);
    expect(find.text('Encerrar Sessão'), findsOneWidget);
    expect(find.text('Descartar'), findsOneWidget);

    // Verifica simulador de impacto
    expect(find.text('100 kWh'), findsOneWidget);
    expect(find.text('250 kWh'), findsOneWidget);
    expect(find.text('500 kWh'), findsOneWidget);
    expect(find.text('R\$ 85.00'), findsOneWidget);
  });

  testWidgets('ProfileScreen toggles password fields when switch is activated', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: ProfileScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Inicialmente os campos de senha não devem estar visíveis
    expect(find.text('Nova Senha'), findsNothing);
    expect(find.text('Confirmar Nova Senha'), findsNothing);

    // Ativa o switch de alteração de senha
    final switchFinder = find.byType(Switch);
    expect(switchFinder, findsOneWidget);
    await tester.tap(switchFinder);
    await tester.pumpAndSettle();

    // Campos de senha agora devem estar visíveis
    expect(find.text('Nova Senha'), findsOneWidget);
    expect(find.text('Confirmar Nova Senha'), findsOneWidget);
  });

  testWidgets('ProfileScreen validates taxa to maximum two decimal places', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: ProfileScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Encontra o campo de taxa (terceiro TextFormField: 0=nome, 1=email, 2=taxa)
    final taxaField = find.byType(TextFormField).at(2);
    expect(taxaField, findsOneWidget);

    // Digita um número com mais de 2 casas decimais (ex: 7.555)
    await tester.enterText(taxaField, '7.555');
    await tester.pumpAndSettle();

    // Clica em Salvar Alterações
    final saveButton = find.text('Salvar Alterações');
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    // Deve acusar erro de validação de duas casas
    expect(find.text('A taxa deve ter no máximo duas casas decimais (ex: 7.50)'), findsOneWidget);

    // Corrige para 7.50
    await tester.enterText(taxaField, '7.50');
    await tester.pump();

    final formFieldState = tester.state<FormFieldState<String>>(taxaField);
    expect(formFieldState.validate(), isTrue);
    expect(formFieldState.hasError, isFalse);
    expect(formFieldState.errorText, isNull);
  });
}
