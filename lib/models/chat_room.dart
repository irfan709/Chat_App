import 'package:cloud_firestore/cloud_firestore.dart';

class ChatRoom {
  final String id;
  final String name;
  final String profilePic;
  final String sender;
  final String receiver;
  final String lastMessage;
  final DateTime lastUpdated;

  ChatRoom({
    required this.id,
    required this.name,
    required this.profilePic,
    required this.sender,
    required this.receiver,
    required this.lastMessage,
    required this.lastUpdated,
  });

  factory ChatRoom.fromMap(Map<String, dynamic> map) {
    DateTime lastUpdated;
    if (map['lastUpdated'] is Timestamp) {
      lastUpdated = (map['lastUpdated'] as Timestamp).toDate();
    } else if (map['lastUpdated'] is DateTime) {
      lastUpdated = map['lastUpdated'] as DateTime;
    } else {
      lastUpdated = DateTime.now();
    }
    return ChatRoom(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      profilePic: map['profilePic'] ?? '',
      sender: map['sender'] ?? '',
      receiver: map['receiver'] ?? '',
      lastMessage: map['lastMessage'] ?? '',
      lastUpdated: lastUpdated,
    );
  }

  Map<String, dynamic> toMap({bool useServerTimestamp = false}) {
    return {
      'id': id,
      'name': name,
      'profilePic': profilePic,
      'sender': sender,
      'receiver': receiver,
      'lastMessage': lastMessage,
      'lastUpdated':
          useServerTimestamp ? FieldValue.serverTimestamp() : lastUpdated,
    };
  }
}
