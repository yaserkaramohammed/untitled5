import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'chat_service.dart';
import 'notification_service.dart';

class ChatScreen extends StatefulWidget {
  final String chatId;
  const ChatScreen({super.key, required this.chatId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final chatService = ChatService();
  final msgController = TextEditingController();

  String? _lastNotifiedMessageId;

  // ✅ PSUT Colors
  static const psutBlue = Color(0xFF003A70);
  static const psutGold = Color(0xFFF4B400);

  @override
  void dispose() {
    msgController.dispose();
    super.dispose();
  }

  Future<void> send() async {
    final text = msgController.text.trim();
    if (text.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await chatService.sendMessage(
        chatId: widget.chatId,
        senderId: user.uid,
        text: text,
      );

      msgController.clear();
      // ignore: avoid_print
      print("✅ message saved to firebase");
    } catch (e) {
      // ignore: avoid_print
      print("❌ send message error: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Send error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Please login first")),
      );
    }

    final myUid = user.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          children: [
            Text("PSUT Chat", style: TextStyle(fontSize: 16)),
            Text(
              "Princess Sumaya University",
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // =======================
          // MESSAGES
          // =======================
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: chatService.messagesStream(widget.chatId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data?.docs ?? [];

                // notification for newest message
                if (messages.isNotEmpty) {
                  final newest = messages.first;
                  final data = newest.data();

                  final msgId = newest.id;
                  final senderId = data['senderId'];
                  final text = (data['text'] ?? '').toString();

                  if (msgId != _lastNotifiedMessageId &&
                      senderId != myUid &&
                      text.isNotEmpty) {
                    _lastNotifiedMessageId = msgId;

                    NotificationService.show(
                      title: "New Message",
                      body: text,
                    );
                  }
                }

                if (messages.isEmpty) {
                  return const Center(child: Text("No messages yet."));
                }

                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemCount: messages.length,
                  itemBuilder: (context, i) {
                    final data = messages[i].data();
                    final isMe = data['senderId'] == myUid;
                    final text = (data['text'] ?? '').toString();

                    return Align(
                      alignment:
                      isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.75,
                        ),
                        margin: const EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: 12,
                        ),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isMe ? psutBlue : Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(16),
                            topRight: const Radius.circular(16),
                            bottomLeft:
                            isMe ? const Radius.circular(16) : Radius.zero,
                            bottomRight:
                            isMe ? Radius.zero : const Radius.circular(16),
                          ),
                          boxShadow: const [
                            BoxShadow(
                              blurRadius: 6,
                              offset: Offset(0, 2),
                              color: Color.fromARGB(25, 0, 0, 0),
                            )
                          ],
                        ),
                        child: Text(
                          text,
                          style: TextStyle(
                            color: isMe ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // =======================
          // INPUT
          // =======================
          SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              decoration: const BoxDecoration(
                color: Color(0xFFF5F6FA),
                border: Border(
                  top: BorderSide(color: Colors.black12),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: msgController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => send(),
                      decoration: InputDecoration(
                        hintText: "Type message...",
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: send,
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(
                        color: psutGold,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send, color: Colors.black),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
