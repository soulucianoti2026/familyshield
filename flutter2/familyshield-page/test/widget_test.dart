import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:family_shield/main.dart';

void main() {
  testWidgets('landing page displays the requested content', (tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FamilyShieldApp());
    await tester.pumpAndSettle();

    expect(find.text('Family Shield'), findsOneWidget);
    expect(find.text('Sua família.\nMais segura\non-line.'), findsOneWidget);
    expect(find.text('Segurança digital que cabe na rotina.'), findsOneWidget);
    expect(find.text('Dúvidas sobre o\nFamily Shield?'), findsOneWidget);
    expect(find.text('Sócios idealizadores'), findsOneWidget);
    expect(find.text('Registrar interesse'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('digital-protect-logo')),
      findsNWidgets(2),
    );
    expect(find.byKey(const ValueKey('hero-shield-image')), findsOneWidget);

    const partnerNames = [
      'Ewerton Santana Melo',
      'Lucas Silveira Portella',
      'Luciano Azevedo Almeida',
      'Marcelo Henrique Pereira Silva',
      'Marco Antônio da Silva Fernandes',
    ];
    final partnerPositions = [
      for (final name in partnerNames) tester.getTopLeft(find.text(name)),
    ];
    for (var index = 1; index < partnerPositions.length; index++) {
      final previous = partnerPositions[index - 1];
      final current = partnerPositions[index];
      expect(
        current.dy > previous.dy ||
            (current.dy == previous.dy && current.dx > previous.dx),
        isTrue,
      );
    }

    for (final contact in [
      '(81) 99772-0592',
      'ewerthon_melo@estudante.sesisenai.org.br',
      '(41) 99244-1315',
      'lucasportella@hotmail.com',
      '(47) 99140-8783',
      'soulucianoti@gmail.com',
      '(91) 98254-4607',
      'marcelo.henrique.96@hotmail.com',
      '(47) 99902-4628',
      'marco.sfernandes@outlook.com',
    ]) {
      expect(find.text(contact), findsOneWidget);
    }
  });

  testWidgets('interest form validates email and confirms prototype limits', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FamilyShieldApp());
    await tester.pumpAndSettle();

    final emailField = find.byType(TextFormField);
    await tester.ensureVisible(emailField);
    await tester.enterText(emailField, 'invalido');
    await tester.tap(find.text('Registrar interesse'));
    await tester.pumpAndSettle();
    expect(find.text('Informe um e-mail válido.'), findsOneWidget);

    await tester.enterText(emailField, 'familia@exemplo.com');
    await tester.tap(find.text('Registrar interesse'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Obrigado pelo interesse! O envio online estará disponível em breve.',
      ),
      findsOneWidget,
    );
  });
}
