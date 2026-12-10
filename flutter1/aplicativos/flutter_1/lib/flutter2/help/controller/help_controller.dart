import 'dart:async';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/base_controller.dart';
import '../../../core/local_repository.dart';
import '../../../core/models.dart';
import '../../../integration/keyword_service.dart';

typedef ExternalLauncher = Future<bool> Function(Uri uri);
Future<bool> openExternal(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

class HelpController extends BaseController {
  HelpController(this.repository, {ExternalLauncher? launcher})
    : launcher = launcher ?? openExternal;
  final LocalRepository repository;
  final ExternalLauncher launcher;
  Timer? _timer;
  int selected = 0;
  int? seconds;
  String? notice;
  TrustedContact? get contact => repository.contacts.isEmpty
      ? null
      : repository.contacts[selected.clamp(0, repository.contacts.length - 1)];
  void selectContact(int index) {
    cancel();
    selected = index;
    notice = null;
    notifyListeners();
  }

  void startCountdown() {
    if (!repository.automaticHelp ||
        contact == null ||
        busy ||
        seconds != null) {
      return;
    }
    seconds = 15;
    notice = null;
    notifyListeners();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      seconds = seconds! - 1;
      if (seconds == 0) {
        cancel();
        unawaited(call());
      } else {
        notifyListeners();
      }
    });
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
    seconds = null;
    notifyListeners();
  }

  Future<bool> call() {
    cancel();
    return execute(
      () async {
        final person = contact;
        if (person == null) throw StateError('Nenhum contato');
        final phone = person.phone.replaceAll(RegExp(r'\D'), '');
        if (!RegExp(r'^\d{10,15}$').hasMatch(phone)) {
          throw const FormatException();
        }
        final dialNumber = person.phone.trim().startsWith('+')
            ? '+$phone'
            : phone;
        if (!await launcher(Uri(scheme: 'tel', path: dialNumber))) {
          throw StateError('Discador indisponível');
        }
        notice = 'Discador aberto. Confirme a ligação no seu celular.';
      },
      failureMessage:
          'Não foi possível abrir o discador. Confira o contato e tente pelo telefone do aparelho.',
    );
  }

  Future<bool> requestKeyword(String phone) => execute(
    () async {
      if (repository.keyword.isEmpty) throw StateError('Sem palavra chave');
      if (!await launcher(KeywordService.requestUri(phone))) {
        throw StateError('WhatsApp indisponível');
      }
      notice =
          'Pedido preparado. Revise e envie no WhatsApp; a palavra chave não foi revelada.';
    },
    failureMessage:
        'Não foi possível abrir o pedido. Configure a palavra chave e confira o telefone.',
  );
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
