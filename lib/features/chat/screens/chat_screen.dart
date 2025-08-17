import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatsapp_clone/features/auth/controller/auth_controller.dart';
import 'package:whatsapp_clone/features/chat/controller/chat_controller.dart';
import 'package:whatsapp_clone/features/chat/widgets/user_chats.dart';
import '../../../models/user.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final UserModel user;

  const ChatScreen({super.key, required this.user});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  TextEditingController message = TextEditingController();

  @override
  void initState() {
    super.initState();
    message.addListener(_onMessageChanged);
  }

  @override
  void dispose() {
    message.removeListener(_onMessageChanged);
    message.dispose();
    super.dispose();
  }

  void _onMessageChanged() {
    setState(() {});
  }

  void _sendMessage() {
    final messageText = message.text.toString();

    if (messageText.isEmpty) {
      return;
    }

    ref
        .read(currentUserProvider)
        .when(
          data: (data) {
            ref
                .read(chatControllerProvider)
                .sendMessage(
                  senderId: data!.uid,
                  receiverId: widget.user.uid,
                  messageText: messageText,
                );
            message.clear();
          },
          error: (error, stackTrace) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(error.toString())));
          },
          loading: () {},
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            radius: 20,
            backgroundImage: NetworkImage(widget.user.profilePic),
          ),
          title: Text(
            widget.user.name,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          subtitle: StreamBuilder<DocumentSnapshot>(
            stream:
                FirebaseFirestore.instance
                    .collection('users')
                    .doc(widget.user.uid)
                    .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return Text("Loading...");
              final isOnline = snapshot.data?.get('isOnline') ?? false;
              debugPrint("User ${widget.user.uid} isOnline: $isOnline");
              return Text(isOnline ? "Online" : "Offline");
            },
          ),
        ),
        actions: [
          IconButton(onPressed: () {}, icon: Icon(Icons.video_call)),
          IconButton(onPressed: () {}, icon: Icon(Icons.call)),
          IconButton(onPressed: () {}, icon: Icon(Icons.more_vert)),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: UserChats(receiverId: widget.user.uid)),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.emoji_emotions_outlined, color: Colors.grey),
                        SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: message,
                            decoration: InputDecoration(
                              hintText: "Message",
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        Icon(Icons.attach_file, color: Colors.grey),
                        SizedBox(width: 8),
                        Icon(Icons.camera_alt, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 8),
                InkWell(
                  onTap: _sendMessage,
                  child: CircleAvatar(
                    backgroundColor: Colors.teal,
                    child:
                        message.text.toString().isEmpty
                            ? Icon(Icons.mic, color: Colors.white)
                            : Icon(Icons.send, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
