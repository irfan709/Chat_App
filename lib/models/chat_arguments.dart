import 'package:whatsapp_clone/models/user.dart';

class ChatArguments {
  final UserModel user;
  final String chatRoomId;

  ChatArguments({required this.user, required this.chatRoomId});
}