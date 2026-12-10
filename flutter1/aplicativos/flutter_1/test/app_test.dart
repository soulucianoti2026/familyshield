import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:familyshield/core/local_repository.dart';
import 'package:familyshield/core/models.dart';
import 'package:familyshield/core/risk_engine.dart';
import 'package:familyshield/main.dart';
import 'package:familyshield/ui/design.dart';
import 'package:familyshield/features/registration/registration_page.dart';
import 'package:familyshield/features/contacts/contacts_page.dart';
import 'package:familyshield/features/home/home_page.dart';
import 'package:familyshield/features/alert/alert_page.dart';
import 'package:familyshield/integration/flutter2_contract.dart';
import 'package:familyshield/integration/guided_verification_controller.dart';
import 'package:familyshield/integration/settings_controller.dart';

class MemoryPreferences implements SharedPreferencesAsync {
  final values = <String, String>{};
  final failure = <bool>[false];
  bool get fail => failure[0];
  set fail(bool value) => failure[0] = value;
  @override
  Future<String?> getString(String key) async => values[key];
  @override
  Future<void> setString(String key, String value) async {
    if (fail) throw StateError('Disk unavailable');
    values[key] = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('questionário retoma, volta, conclui e persiste fator humano', () async {
    final disk = MemoryPreferences();
    final repo = LocalRepository(disk);
    final a = RiskEngine().analyze('Pai, troquei de número, pague agora');
    await repo.putAnalysis(a);
    final first = GuidedVerificationController(repo, a.id);
    await first.answer(true);
    await first.answer(true);
    await first.answer(true);
    final restored = LocalRepository(disk);
    await restored.load();
    final next = GuidedVerificationController(restored, a.id);
    expect(next.current, 'A04');
    await next.back();
    expect(next.current, 'A03');
    await next.answer(true);
    await next.answer(false);
    expect(next.current, 'Possível falso familiar');
    expect(await next.finish(), true);
    final finalRepo = LocalRepository(disk);
    await finalRepo.load();
    expect(finalRepo.analyses.single.answers.length, 4);
    expect(finalRepo.analyses.single.outcome, 'Possível falso familiar');
    final settings = SettingsController(finalRepo);
    expect(await settings.saveKeyword('girassol'), true);
    final reopened = LocalRepository(disk);
    await reopened.load();
    expect(reopened.keyword, 'girassol');
  });
  test(
    'nova instância restaura cadastro, contatos, segredo, análise e rascunho',
    () async {
      final disk = MemoryPreferences();
      final first = LocalRepository(disk);
      first.name = 'Carlos';
      first.email = 'carlos@exemplo.com';
      first.phone = '11999990100';
      first.keyword = 'segredo local';
      first.onboarded = true;
      first.contacts = [
        const TrustedContact(
          name: 'Ana',
          relationship: 'Filha',
          phone: '11999990200',
        ),
      ];
      first.questionnaireDraft = {
        'id': 'A04',
        'answers': {'A01': true},
      };
      await first.putAnalysis(RiskEngine().analyze('Pai, pague agora'));
      final reopened = LocalRepository(disk);
      await reopened.load();
      expect(reopened.name, 'Carlos');
      expect(reopened.onboarded, true);
      expect(reopened.keyword, 'segredo local');
      expect(reopened.contacts.single.name, 'Ana');
      expect(reopened.analyses.single.score, 65);
      expect(reopened.questionnaireDraft['id'], 'A04');
    },
  );
  test('falha de escrita é reportada e fila aceita nova tentativa', () async {
    final disk = MemoryPreferences();
    final repo = LocalRepository(disk);
    disk.fail = true;
    await expectLater(repo.save(), throwsStateError);
    disk.fail = false;
    repo.name = 'Ana';
    await repo.save();
    final next = LocalRepository(disk);
    await next.load();
    expect(next.name, 'Ana');
  });
  testWidgets('cadastro valida e navega até início com contato persistido', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = LocalRepository(MemoryPreferences());
    await tester.pumpWidget(FamilyShieldApp(repository: repo));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar para contatos'));
    await tester.pumpAndSettle();
    expect(find.text('Informe um e-mail válido.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'Carlos da Silva');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'carlos@exemplo.com',
    );
    await tester.enterText(find.byType(TextFormField).at(2), '11999990100');
    await tester.ensureVisible(find.text('Continuar para contatos'));
    await tester.tap(find.text('Continuar para contatos'));
    await tester.pumpAndSettle();
    expect(find.text('Quem pode\najudar você?'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'Ana');
    await tester.enterText(find.byType(TextFormField).at(1), 'Filha');
    await tester.enterText(find.byType(TextFormField).at(2), '11999990200');
    await tester.ensureVisible(find.text('Salvar e proteger meu celular'));
    await tester.tap(find.text('Salvar e proteger meu celular'));
    await tester.pumpAndSettle();
    expect(find.text('Olá, Carlos 👋'), findsOneWidget);
    expect(repo.onboarded, true);
    expect(repo.contacts.single.name, 'Ana');
    expect(tester.takeException(), isNull);
  });
  for (final screen in ['registration', 'contacts', 'home', 'alert']) {
    testWidgets('layout $screen', (tester) async {
      tester.view.physicalSize = const Size(412, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final font = FontLoader('Inter')
        ..addFont(rootBundle.load('assets/fonts/Inter.ttf'));
      await font.load();
      final icons = FontLoader('MaterialIcons')
        ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
      await icons.load();
      final repo = LocalRepository(MemoryPreferences())
        ..name = 'Carlos da Silva'
        ..email = 'carlos@exemplo.com'
        ..phone = '11999990100'
        ..contacts = [
          const TrustedContact(
            name: 'Ana da Silva',
            relationship: 'Filha',
            phone: '11999990200',
          ),
        ];
      final sample = RiskEngine().analyze(
        RiskEngine.scenarios.values.first,
        source: 'simulação',
      );
      repo.analyses = [
        MessageAnalysis(
          id: 'demo',
          message: sample.message,
          category: sample.category,
          score: sample.score,
          signals: sample.signals,
          createdAt: screen == 'home'
              ? DateTime.now()
              : DateTime(2026, 12, 8, 9, 41),
          source: 'simulação',
        ),
      ];
      final integration = Flutter2Integration();
      final page = switch (screen) {
        'registration' => RegistrationPage(repository: repo, onContinue: () {}),
        'contacts' => ContactsPage(repository: repo, onContinue: () {}),
        'home' => HomePage(repository: repo, integration: integration),
        _ => AlertPage(
          repository: repo,
          analysisId: 'demo',
          integration: integration,
        ),
      };
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('capture'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: appTheme(),
            home: page,
          ),
        ),
      );
      await tester.runAsync(
        () => precacheImage(
          const AssetImage('assets/images/digital_protect.png'),
          tester.element(find.byType(MaterialApp)),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const Key('capture')),
        matchesGoldenFile('goldens/$screen.png'),
      );
    });
  }
  testWidgets('cadastro em tela estreita com texto ampliado não transborda', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(),
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: RegistrationPage(
            repository: LocalRepository(MemoryPreferences()),
            onContinue: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
