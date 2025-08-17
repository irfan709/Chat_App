import 'package:flutter_contacts/contact.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatsapp_clone/features/home/repository/contacts_repository.dart';
import 'package:whatsapp_clone/models/user.dart';

final contactControllerProvider = Provider((ref) {
  final repository = ref.read(contactRepositoryProvider);
  return ContactsController(repository: repository);
});

class ContactsController {
  final ContactsRepository repository;

  ContactsController({required this.repository});

  Future<UserModel?> selectContact(Contact contact) {
    return repository.selectContact(contact);
  }
}
