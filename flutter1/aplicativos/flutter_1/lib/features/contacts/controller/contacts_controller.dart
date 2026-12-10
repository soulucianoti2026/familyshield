import '../../../core/base_controller.dart';
import '../../../core/local_repository.dart';
import '../../../core/models.dart';

class ContactsController extends BaseController {
  ContactsController(this.repository);
  final LocalRepository repository;
  Future<bool> save(List<TrustedContact> contacts) => execute(() async {
    if (contacts.isEmpty || contacts.length > 3) {
      throw ArgumentError('Entre 1 e 3 contatos.');
    }
    repository.contacts = List.of(contacts);
    repository.onboarded = true;
    await repository.save();
  });
}
