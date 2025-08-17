import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/chat_room.dart';
import '../../../models/user.dart';

final chatRoomRepositoryProvider = Provider(
  (ref) => ChatRoomRepository(
    firestore: FirebaseFirestore.instance,
    auth: FirebaseAuth.instance,
  ),
);

class ChatRoomRepository {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  ChatRoomRepository({required this.firestore, required this.auth});

  Stream<List<ChatRoom>> getChatRooms() {
    final currentUser = auth.currentUser;

    if (currentUser == null) {
      return const Stream.empty();
    }

    return firestore
        .collection("users")
        .doc(currentUser.uid)
        .collection("chatRooms")
        .orderBy('lastUpdated', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
          List<ChatRoom> chatRooms = [];
          for (var doc in snapshot.docs) {
            var chatContact = ChatRoom.fromMap(doc.data());

            var receiverSnapshot =
                await firestore
                    .collection("users")
                    .doc(chatContact.receiver)
                    .get();

            var user = UserModel.fromMap(receiverSnapshot.data()!);

            chatRooms.add(
              ChatRoom(
                id: chatContact.id,
                name: user.name,
                profilePic: user.profilePic,
                sender: chatContact.sender,
                receiver: chatContact.receiver,
                lastMessage: chatContact.lastMessage,
                lastUpdated: chatContact.lastUpdated,
              ),
            );
          }
          return chatRooms;
        });
  }
}
