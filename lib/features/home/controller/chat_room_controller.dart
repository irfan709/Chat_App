import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatsapp_clone/features/home/repository/chat_room_repository.dart';
import 'package:whatsapp_clone/models/chat_room.dart';

final chatRoomControllerProvider = Provider((ref) {
  final repository = ref.watch(chatRoomRepositoryProvider);
  return ChatRoomController(repository: repository);
});

class ChatRoomController {
  final ChatRoomRepository repository;

  ChatRoomController({required this.repository});

  Stream<List<ChatRoom>> getUserChatRooms() {
    return repository.getChatRooms();
  }
}
