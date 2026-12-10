import '../../../core/base_controller.dart';
import '../../../core/models.dart';

class LinkController extends BaseController {
  LinkController(this.analysis);
  final MessageAnalysis analysis;
  List<String> get links =>
      RegExp(r'''https?://[^\s<>"“”]+|www\.[^\s<>"“”]+''', caseSensitive: false)
          .allMatches(analysis.message)
          .map((m) => m.group(0)!.replaceAll(RegExp(r'[.,;!?)]+$'), ''))
          .toSet()
          .toList();
  List<String> get signals {
    final result = <String>[];
    for (final link in links) {
      final uri = Uri.tryParse(
        link.startsWith('www.') ? 'https://$link' : link,
      );
      if (uri == null || uri.host.isEmpty) {
        result.add(
          'Endereço incompleto: não foi possível interpretar o destino.',
        );
        continue;
      }
      if ({
        'bit.ly',
        'tinyurl.com',
        't.co',
        'cutt.ly',
        'shorturl.at',
      }.contains(uri.host.toLowerCase())) {
        result.add('Destino oculto: o encurtador não mostra o site final.');
      }
      if (uri.scheme == 'http') {
        result.add('Conexão sem HTTPS. Não envie dados neste endereço.');
      }
      if (uri.userInfo.isNotEmpty) {
        result.add(
          'O endereço contém texto antes de @ que pode confundir o destino real.',
        );
      }
      if (uri.host.contains('xn--')) {
        result.add(
          'Domínio internacionalizado: confira possíveis caracteres parecidos.',
        );
      }
    }
    result.addAll(
      analysis.signals.where((s) => !s.startsWith('Link recebido')),
    );
    if (links.isEmpty) {
      result.add('Nenhum endereço HTTP ou HTTPS identificado nesta mensagem.');
    }
    return result.toSet().toList();
  }
}
