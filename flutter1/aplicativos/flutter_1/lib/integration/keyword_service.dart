import 'package:url_launcher/url_launcher.dart';

/// Shared by Flutter2 settings/help. Never include the stored secret in the URL.
class KeywordService {
  static Uri requestUri(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (!RegExp(r'^\d{10,15}$').hasMatch(digits)) {
      throw const FormatException('Informe telefone com DDI e DDD.');
    }
    final international = digits.length == 10 || digits.length == 11
        ? '55$digits'
        : digits;
    return Uri.https('wa.me', '/$international', {
      'text':
          'Antes de continuar, qual é a palavra chave que combinamos pessoalmente?',
    });
  }

  static Future<bool> openRequest(String phone) =>
      launchUrl(requestUri(phone), mode: LaunchMode.externalApplication);
}
