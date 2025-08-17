import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatsapp_clone/models/user.dart';

final authRepositoryProvider = Provider(
  (ref) => AuthRepository(
    auth: FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
    storage: FirebaseStorage.instance,
  ),
);

class AuthRepository {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final FirebaseStorage storage;

  AuthRepository({
    required this.auth,
    required this.firestore,
    required this.storage,
  });

  Future<void> sendOtp({
    required String phoneNumber,
    required Function(PhoneAuthCredential credential) verificationCompleted,
    required Function(FirebaseAuthException error) verificationFailed,
    required Function(String verificationId) codeSent,
  }) async {
    await auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: Duration(seconds: 60),
      verificationCompleted: verificationCompleted,
      verificationFailed: verificationFailed,
      codeSent: (verificationId, forceResendingToken) {
        codeSent(verificationId);
      },
      codeAutoRetrievalTimeout: (verificationId) {},
    );
  }

  Future<void> verifyOtp({
    required String verificationId,
    required String smsCode,
    required Function(User user) onSuccess,
    required Function(FirebaseAuthException error) onError,
  }) async {
    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      UserCredential userCredential = await auth.signInWithCredential(
        credential,
      );

      if (userCredential.user != null) {
        onSuccess(userCredential.user!);
      }
    } on FirebaseAuthException catch (e) {
      onError(e);
    } catch (e) {
      onError(
        FirebaseAuthException(code: 'unknown-error', message: e.toString()),
      );
    }
  }

  Future<void> saveUserData({
    required String name,
    required File? profilePic,
  }) async {
    String? uid = auth.currentUser?.uid;
    String? downloadUrl;

    if (profilePic != null) {
      Reference reference = storage.ref().child("profilePic/$uid");
      UploadTask uploadTask = reference.putFile(profilePic);
      TaskSnapshot snapshot = await uploadTask;
      downloadUrl = await snapshot.ref.getDownloadURL();
    } else {
      downloadUrl =
          "https://as1.ftcdn.net/v2/jpg/08/65/66/52/1000_F_865665233_ZqXvN00Y3IvdZYSP5gBv5jOlZbrYjfLD.jpg";
    }

    var userMap = {
      "uid": uid,
      "name": name,
      "phoneNumber": auth.currentUser!.phoneNumber!,
      "profilePic": downloadUrl,
      "status": "",
      "lastSeen": FieldValue.serverTimestamp(),
    };

    await firestore.collection("users").doc(uid).set(userMap);
  }

  Future<UserModel?> getCurrentUser() async {
    var firebaseUser = FirebaseAuth.instance.currentUser;

    if (firebaseUser == null) {
      return null;
    }

    var userData =
        await firestore.collection("users").doc(firebaseUser.uid).get();

    if (userData.exists) {
      return UserModel.fromMap(userData.data()!);
    } else {
      return null;
    }
  }

  Future<UserModel?> getReceiverUser({required String receiverId}) async {
    var userData = await firestore.collection("users").doc(receiverId).get();

    UserModel? user;
    if (userData.data() != null) {
      user = UserModel.fromMap(userData.data()!);
    }
    return user;
  }

  void setOnlineStatus(bool isOnline) async {
    await firestore.collection("users").doc(auth.currentUser!.uid).update({
      "isOnline": isOnline,
    });
  }
}
