import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_contacts/contact.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatsapp_clone/models/user.dart';
import '../../../core/common/utils/app_utils.dart';

final contactRepositoryProvider = Provider(
  (ref) => ContactsRepository(firestore: FirebaseFirestore.instance),
);

class ContactsRepository {
  final FirebaseFirestore firestore;

  ContactsRepository({required this.firestore});

  Future<UserModel?> selectContact(Contact contact) async {
    final usersSnapshot = await firestore.collection("users").get();

    for (var phone in contact.phones) {
      String normalizedContactNumber = normalizePhoneNumber(phone.number);

      for (var document in usersSnapshot.docs) {
        final user = UserModel.fromMap(document.data());
        String normalizedFirebaseNumber = normalizePhoneNumber(user.phoneNumber);

        if (normalizedContactNumber == normalizedFirebaseNumber) {
          return user;
        }
      }
    }
    return null;
  }
}
