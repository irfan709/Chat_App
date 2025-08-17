import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatsapp_clone/features/auth/controller/auth_controller.dart';
import 'package:whatsapp_clone/features/home/controller/chat_room_controller.dart';
import 'package:whatsapp_clone/models/chat_room.dart';

class HomeChatLists extends ConsumerStatefulWidget {
  const HomeChatLists({super.key});

  @override
  ConsumerState<HomeChatLists> createState() => _HomeChatListsState();
}

class _HomeChatListsState extends ConsumerState<HomeChatLists> {
  @override
  Widget build(BuildContext context) {
    final chatRoomStream = ref.watch(
      chatRoomControllerProvider.select(
        (controller) => controller.getUserChatRooms(),
      ),
    );

    return StreamBuilder<List<ChatRoom>>(
      stream: chatRoomStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (snapshot.data?.isEmpty ?? true) {
          return const Center(
            child: Text(
              "You haven't chatted yet",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          );
        }

        final chatRooms = snapshot.data!;

        return ListView.builder(
          itemCount: chatRooms.length,
          itemBuilder: (context, index) {
            final chatRoom = chatRooms[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundImage: NetworkImage(chatRoom.profilePic),
              ),
              title: Text(chatRoom.name),
              subtitle: Text(chatRoom.lastMessage),
              onTap: () async {
                if (chatRoom.receiver.isNotEmpty) {
                  try {
                    final user = await ref.read(
                      receiverUserProvider(chatRoom.receiver).future,
                    );

                    if (user != null) {
                      if (!context.mounted) return;
                      Navigator.pushNamed(context, "/chat", arguments: user);
                    } else {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Receiver not found')),
                      );
                    }
                  } catch (error) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(error.toString())));
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Receiver data is missing")),
                  );
                }
              },
            );
          },
        );
      },
    );
  }
}
