import '../../../core/base_controller.dart';
import '../../../core/local_repository.dart';

class RegistrationController extends BaseController {
  RegistrationController(this.repository);
  final LocalRepository repository;
  Future<bool> save(String name, String email, String phone) =>
      execute(() async {
        repository.name = name.trim();
        repository.email = email.trim();
        repository.phone = phone.trim();
        await repository.save();
      });
  static String? requiredName(String? value) => (value?.trim().length ?? 0) < 2
      ? 'Informe um nome com pelo menos 2 caracteres.'
      : null;
  static String? validEmail(String? value) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value?.trim() ?? '')
      ? null
      : 'Informe um e-mail válido.';
  static String? validPhone(String? value) =>
      RegExp(
        r'^\d{10,13}$',
      ).hasMatch((value ?? '').replaceAll(RegExp(r'\D'), ''))
      ? null
      : 'Informe DDD e telefone válido.';
}
