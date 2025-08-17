import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String phoneNumber;
  final String profilePic;
  final String status;
  final DateTime lastSeen;
  final bool isOnline;

  UserModel({
    required this.uid,
    required this.name,
    required this.phoneNumber,
    required this.profilePic,
    required this.status,
    required this.lastSeen,
    required this.isOnline,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      profilePic: map['profilePic'] ?? '',
      status: map['status'] ?? '',
      lastSeen:
          map['lastSeen'] != null
              ? (map['lastSeen'] as Timestamp).toDate()
              : DateTime.now(),
      isOnline: map['isOnline'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "uid": uid,
      "name": name,
      "phoneNumber": phoneNumber,
      "profilePic": profilePic,
      "status": status,
      "lastSeen": lastSeen.toIso8601String(),
      "isOnline": isOnline,
    };
  }
}
