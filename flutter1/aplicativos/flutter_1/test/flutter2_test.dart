import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:familyshield/core/local_repository.dart';
import 'package:familyshield/core/models.dart';
import 'package:familyshield/core/risk_engine.dart';
import 'package:familyshield/main.dart';
import 'package:familyshield/ui/design.dart';
import 'package:familyshield/integration/flutter2_contract.dart';
import 'package:familyshield/flutter2/questionnaire/questionnaire_page.dart';
import 'package:familyshield/flutter2/questionnaire/controller/guided_verification_controller.dart';
import 'package:familyshield/flutter2/help/help_page.dart';
import 'package:familyshield/flutter2/help/controller/help_controller.dart';
import 'package:familyshield/flutter2/link/link_page.dart';
import 'package:familyshield/flutter2/link/controller/link_controller.dart';
import 'package:familyshield/flutter2/settings/settings_page.dart';
import 'package:familyshield/flutter2/settings/controller/settings_controller.dart';
import 'app_test.dart' show MemoryPreferences;

LocalRepository fixture() {
  final repo = LocalRepository(MemoryPreferences())
    ..name = 'Carlos da Silva'
    ..email = 'carlos@exemplo.com'
    ..phone = '11999990100'
    ..onboarded = true;
  repo.contacts = [
    const TrustedContact(
      name: 'Ana da Silva',
      relationship: 'Filha',
      phone: '11999990200',
    ),
    const TrustedContact(
      name: 'João',
      relationship: 'Amigo',
      phone: '11999990300',
    ),
  ];
  final sample = RiskEngine().analyze(
    'Sua entrega está retida. Pague a taxa agora em https://bit.ly/entrega-demo',
    source: 'simulação',
  );
  repo.analyses = [
    MessageAnalysis(
      id: 'demo',
      message: sample.message,
      category: sample.category,
      score: sample.score,
      signals: sample.signals,
      createdAt: DateTime(2026, 12, 8, 9, 41),
      source: 'simulação',
    ),
  ];
  return repo;
}

void viewport(WidgetTester tester, {Size size = const Size(412, 1400)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).last;
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('ajuda interrompe contagem ao colocar o app em segundo plano', (
    tester,
  ) async {
    viewport(tester);
    final repo = fixture()..automaticHelp = true;
    final calls = <Uri>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(),
        home: HelpPage(
          repository: repo,
          integration: Flutter2Integration(),
          launcher: (uri) async {
            calls.add(uri);
            return true;
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('13 s'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump(const Duration(seconds: 20));
    expect(calls, isEmpty);
    expect(find.text('Cancelar contagem'), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
  test(
    'preferências e palavra chave persistem, falhas não alteram estado',
    () async {
      final repo = fixture();
      final c = SettingsController(repo);
      expect(await c.setAlerts(false), true);
      expect(await c.setAutomaticHelp(true), true);
      expect(await c.saveKeyword('girassol'), true);
      final reopened = LocalRepository(repo.preferences);
      await reopened.load();
      expect(reopened.alertsEnabled, false);
      expect(reopened.automaticHelp, true);
      expect(reopened.keyword, 'girassol');
      (repo.preferences as MemoryPreferences).fail = true;
      expect(await c.setAutomaticHelp(false), false);
      expect(repo.automaticHelp, true);
      expect(
        await c.saveProfile('Novo nome', 'novo@exemplo.com', '11999990400'),
        false,
      );
      expect(repo.name, 'Carlos da Silva');
    },
  );
  test('análise de link identifica encurtador sem acessar o endereço', () {
    final c = LinkController(fixture().analyses.single);
    expect(c.links, ['https://bit.ly/entrega-demo']);
    expect(c.signals.any((s) => s.contains('encurtador')), true);
    final noLink = LinkController(RiskEngine().analyze('Bom dia!'));
    expect(noLink.links, isEmpty);
    expect(noLink.signals.last, contains('Nenhum endereço'));
  });
  test(
    'questionário reaberto usa respostas salvas mesmo com outro rascunho',
    () async {
      final repo = fixture();
      final c = GuidedVerificationController(repo, 'demo');
      await c.answer(true);
      await c.answer(true);
      await c.answer(true);
      await c.answer(false);
      await c.finish();
      repo.questionnaireDraft = {'analysisId': 'other', 'answers': {}};
      final reopened = GuidedVerificationController(repo, 'demo');
      expect(reopened.complete, true);
      expect(reopened.saved, true);
      expect(reopened.answers.length, 4);
    },
  );
  testWidgets('ajuda cancela contagem e abre discador uma única vez', (
    tester,
  ) async {
    final repo = fixture()..automaticHelp = true;
    final calls = <Uri>[];
    final c = HelpController(
      repo,
      launcher: (uri) async {
        calls.add(uri);
        return true;
      },
    );
    c.startCountdown();
    await tester.pump(const Duration(seconds: 5));
    expect(c.seconds, 10);
    c.cancel();
    await tester.pump(const Duration(seconds: 20));
    expect(calls, isEmpty);
    c.startCountdown();
    await tester.pump(const Duration(seconds: 15));
    await tester.pump();
    expect(calls.single.scheme, 'tel');
    expect(c.seconds, isNull);
    repo.keyword = 'segredo';
    expect(await c.requestKeyword('(11) 99999-0400'), true);
    expect(calls.last.host, 'wa.me');
    expect(calls.last.toString(), isNot(contains('segredo')));
    c.dispose();
    await tester.pump(const Duration(seconds: 20));
    expect(calls.length, 2);
  });
  testWidgets(
    'fluxo navega entre alerta, questionário, ajuda, link e ajustes',
    (tester) async {
      viewport(tester);
      final repo = fixture();
      await tester.pumpWidget(FamilyShieldApp(repository: repo));
      await tester.pumpAndSettle();
      await tapText(tester, 'Ver análise e receber orientação  →');
      await tapText(tester, 'Verificar com calma  →');
      for (final answer in [true, true, true, false]) {
        await tester.ensureVisible(
          find.byKey(Key(answer ? 'answer_yes' : 'answer_no')),
        );
        await tester.tap(find.byKey(Key(answer ? 'answer_yes' : 'answer_no')));
        await tester.pumpAndSettle();
      }
      await tapText(tester, 'Salvar resultado');
      expect(repo.analyses.single.outcome, 'Possível falso familiar');
      await tapText(tester, 'Preciso de ajuda de alguém de confiança');
      expect(find.text('Na dúvida,\npeça companhia.'), findsOneWidget);
      await tapText(tester, 'Ajustes');
      expect(find.text('Configurações'), findsOneWidget);
      final secret = find.byType(TextFormField);
      await tester.ensureVisible(secret);
      await tester.enterText(secret, 'girassol');
      await tapText(tester, 'Salvar palavra chave');
      expect(repo.keyword, 'girassol');
      await tapText(tester, 'Atividade');
      expect(find.text('Sua atividade'), findsOneWidget);
      await tapText(tester, repo.analyses.single.category);
      await tapText(tester, 'Ver orientação sobre o link');
      expect(find.text('Por que merece atenção?'), findsOneWidget);
      await tapText(tester, 'Início');
      expect(find.text('Olá, Carlos 👋'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('editar perfil e contatos retorna aos ajustes', (tester) async {
    viewport(tester);
    final repo = fixture();
    await tester.pumpWidget(FamilyShieldApp(repository: repo));
    await tester.pumpAndSettle();
    await tapText(tester, 'Ajustes');
    await tapText(tester, 'Editar meus dados  →');
    await tester.enterText(find.byType(TextFormField).first, 'Maria da Silva');
    await tapText(tester, 'Salvar meus dados');
    expect(repo.name, 'Maria da Silva');
    await tapText(tester, '2 de 3 contatos cadastrados  →');
    await tester.enterText(find.byType(TextFormField).first, 'Ana Maria');
    await tapText(tester, 'Salvar contatos');
    expect(repo.contacts.first.name, 'Ana Maria');
    expect(find.text('Configurações'), findsOneWidget);
  });
  for (final screen in ['questionnaire', 'help', 'link', 'settings']) {
    testWidgets('layout tela $screen', (tester) async {
      viewport(tester, size: const Size(412, 1800));
      for (final entry in {
        'Inter': 'assets/fonts/Inter.ttf',
        'MaterialIcons': 'fonts/MaterialIcons-Regular.otf',
      }.entries) {
        await (FontLoader(
          entry.key,
        )..addFont(rootBundle.load(entry.value))).load();
      }
      final repo = fixture();
      final integration = Flutter2Integration();
      final page = switch (screen) {
        'questionnaire' => QuestionnairePage(
          repository: repo,
          analysisId: 'demo',
          integration: integration,
        ),
        'help' => HelpPage(repository: repo, integration: integration),
        'link' => LinkPage(
          repository: repo,
          analysis: repo.analyses.single,
          integration: integration,
        ),
        _ => SettingsPage(repository: repo, integration: integration),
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
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const Key('capture')),
        matchesGoldenFile('goldens/$screen.png'),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });
    testWidgets('tela $screen suporta 320 px e texto ampliado', (tester) async {
      viewport(tester, size: const Size(320, 800));
      final repo = fixture();
      final integration = Flutter2Integration();
      final page = switch (screen) {
        'questionnaire' => QuestionnairePage(
          repository: repo,
          analysisId: 'demo',
          integration: integration,
        ),
        'help' => HelpPage(repository: repo, integration: integration),
        'link' => LinkPage(
          repository: repo,
          analysis: repo.analyses.single,
          integration: integration,
        ),
        _ => SettingsPage(repository: repo, integration: integration),
      };
      await tester.pumpWidget(
        MaterialApp(
          theme: appTheme(),
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
            child: page,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });
  }
}
