import 'package:flutter/material.dart';
import '../core/local_repository.dart';
import '../ui/design.dart';
import '../flutter2/questionnaire/questionnaire_page.dart';
import '../flutter2/help/help_page.dart';
import '../flutter2/link/link_page.dart';
import '../flutter2/settings/settings_page.dart';

enum Flutter2Screen { questionnaire, help, suspiciousLink, settings }

class Flutter2Request {
  const Flutter2Request(this.screen, {this.analysisId});
  final Flutter2Screen screen;
  final String? analysisId;
}

/// Flutter2 registers its views here when both modules are composed into one APK.
typedef Flutter2Builder =
    Widget Function(
      BuildContext context,
      LocalRepository repository,
      Flutter2Request request,
    );

class Flutter2Integration {
  Flutter2Integration({this.builder});
  final Flutter2Builder? builder;
  final tab = ValueNotifier<int>(0);
  Widget navigation(
    BuildContext context,
    LocalRepository repository, {
    int selected = 0,
    VoidCallback? onLeave,
  }) => AppNav(
    selected: selected,
    onSelect: (index) {
      if (index == 3) {
        if (selected != 3) {
          onLeave?.call();
          open(
            context,
            repository,
            const Flutter2Request(Flutter2Screen.settings),
          );
        }
      } else {
        onLeave?.call();
        tab.value = index;
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    },
  );
  Widget _page(
    BuildContext context,
    LocalRepository repository,
    Flutter2Request request,
  ) {
    if (request.screen == Flutter2Screen.settings) {
      return SettingsPage(repository: repository, integration: this);
    }
    if (request.screen == Flutter2Screen.help) {
      return HelpPage(repository: repository, integration: this);
    }
    final matches = repository.analyses.where(
      (a) => a.id == request.analysisId,
    );
    if (matches.isEmpty) {
      return AppPage(
        back: 'Voltar',
        children: [
          title('Análise não encontrada'),
          const Text('Volte ao início e analise uma mensagem para continuar.'),
        ],
      );
    }
    final analysis = matches.first;
    return request.screen == Flutter2Screen.questionnaire
        ? QuestionnairePage(
            repository: repository,
            analysisId: analysis.id,
            integration: this,
          )
        : LinkPage(
            repository: repository,
            analysis: analysis,
            integration: this,
          );
  }

  Future<void> open(
    BuildContext context,
    LocalRepository repository,
    Flutter2Request request,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) =>
            builder?.call(context, repository, request) ??
            _page(context, repository, request),
      ),
    );
  }
}
