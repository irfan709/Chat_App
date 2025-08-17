import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatsapp_clone/features/chat/repository/chat_repository.dart';
import 'package:whatsapp_clone/models/message_model.dart';

final chatControllerProvider = Provider.autoDispose((ref) {
  final repository = ref.read(chatRepositoryProvider);
  return ChatController(repository: repository);
});

final chatMessagesProvider = StreamProvider.family<List<MessageModel>, String>((ref, receiverId) {
  return ref.watch(chatControllerProvider).getUserChatMessages(receiverId: receiverId);
});

class ChatController {
  final ChatRepository repository;

  ChatController({required this.repository});

  Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required String messageText,
  }) async {
    await repository.sendMessage(
      senderId: senderId,
      receiverId: receiverId,
      messageText: messageText,
    );
  }

  Stream<List<MessageModel>> getUserChatMessages({required String receiverId}) {
    return repository.getUserChatMessages(receiverId: receiverId);
  }
}
