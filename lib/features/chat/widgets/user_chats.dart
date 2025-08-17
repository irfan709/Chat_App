import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatsapp_clone/features/chat/controller/chat_controller.dart';
import 'package:whatsapp_clone/features/chat/widgets/my_message_card.dart';
import 'package:whatsapp_clone/features/chat/widgets/sender_message_card.dart';

class UserChats extends ConsumerStatefulWidget {
  final String receiverId;

  const UserChats({super.key, required this.receiverId});

  @override
  ConsumerState<UserChats> createState() => _UserChatsState();
}

class _UserChatsState extends ConsumerState<UserChats> {
  final ScrollController scrollController = ScrollController();
  bool isAtBottom = true;

  @override
  void initState() {
    super.initState();
    scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    scrollController.removeListener(_scrollListener);
    scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    final maxScroll = scrollController.position.maxScrollExtent;
    final currentScroll = scrollController.position.pixels;
    final atBottom = (maxScroll - currentScroll) < 50;

    if (isAtBottom != atBottom) {
      setState(() {
        isAtBottom = atBottom;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatMessagesAsync = ref.watch(
      chatMessagesProvider(widget.receiverId),
    );

    return chatMessagesAsync.when(
      data: (chats) {
        if (chats.isEmpty) {
          return Center(
            child: Text(
              "Start chat with this contact",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          );
        }

        if (isAtBottom) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (scrollController.hasClients) {
              scrollController.jumpTo(
                scrollController.position.maxScrollExtent,
              );
            }
          });
        }

        return ListView.builder(
          controller: scrollController,
          itemCount: chats.length,
          itemBuilder: (context, index) {
            final message = chats[index];
            if (message.senderId == FirebaseAuth.instance.currentUser!.uid) {
              return MyMessageCard(message: message.message);
            } else {
              return SenderMessageCard(message: message.message);
            }
          },
        );
      },
      loading: () => Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Error loading messages.')),
    );
  }
}
