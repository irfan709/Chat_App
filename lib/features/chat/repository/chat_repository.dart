import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:whatsapp_clone/models/chat_room.dart';
import 'package:whatsapp_clone/models/message_model.dart';
import 'package:whatsapp_clone/models/user.dart';

final chatRepositoryProvider = Provider(
  (ref) => ChatRepository(
    firestore: FirebaseFirestore.instance,
    auth: FirebaseAuth.instance,
  ),
);

class ChatRepository {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  ChatRepository({required this.firestore, required this.auth});

  Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required String messageText,
  }) async {
    final uuid = Uuid();
    final messageId = uuid.v4();
    final timeStamp = DateTime.now();

    final message = MessageModel(
      id: messageId,
      senderId: senderId,
      receiverId: receiverId,
      message: messageText,
      timeStamp: timeStamp,
    );

    final senderRef = firestore
        .collection("users")
        .doc(senderId)
        .collection("chats")
        .doc(receiverId)
        .collection("messages")
        .doc(messageId);

    final receiverRef = firestore
        .collection("users")
        .doc(receiverId)
        .collection("chats")
        .doc(senderId)
        .collection("messages")
        .doc(messageId);

    final senderChatRoomRef = firestore
        .collection("users")
        .doc(senderId)
        .collection("chatRooms")
        .doc(receiverId);

    final receiverChatRoomRef = firestore
        .collection("users")
        .doc(receiverId)
        .collection("chatRooms")
        .doc(senderId);

    final senderSnapshot =
        await firestore.collection("users").doc(senderId).get();
    final senderUser = UserModel.fromMap(senderSnapshot.data()!);

    final receiverSnapshot =
        await firestore.collection("users").doc(receiverId).get();
    final receiverUser = UserModel.fromMap(receiverSnapshot.data()!);

    final chatRoomId = _getChatRoomId(senderId, receiverId);

    final senderChatRoom = ChatRoom(
      id: chatRoomId,
      name: receiverUser.name,
      profilePic: receiverUser.profilePic,
      sender: senderId,
      receiver: receiverId,
      lastMessage: messageText,
      lastUpdated: timeStamp,
    );

    final receiverChatRoom = ChatRoom(
      id: chatRoomId,
      name: senderUser.name,
      profilePic: senderUser.profilePic,
      sender: receiverId,
      receiver: senderId,
      lastMessage: messageText,
      lastUpdated: timeStamp,
    );

    final batch = firestore.batch();

    batch.set(senderRef, message.toMap());
    batch.set(receiverRef, message.toMap());

    batch.set(senderChatRoomRef, senderChatRoom.toMap());
    batch.set(receiverChatRoomRef, receiverChatRoom.toMap());

    await batch.commit();
  }

  Stream<List<MessageModel>> getUserChatMessages({required String receiverId}) {
    final currentUser = auth.currentUser;

    if (currentUser == null) {
      return const Stream.empty();
    }

    return firestore
        .collection("users")
        .doc(currentUser.uid)
        .collection("chats")
        .doc(receiverId)
        .collection("messages")
        .orderBy('timeStamp', descending: false)
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isEmpty) {
            return [];
          }
          return snapshot.docs.map((doc) {
            return MessageModel.fromMap(doc.data());
          }).toList();
        });
  }

  String _getChatRoomId(String senderId, String receiverId) {
    final sortedIds = [senderId, receiverId]..sort();
    return '${sortedIds[0]}_${sortedIds[1]}';
  }
}
