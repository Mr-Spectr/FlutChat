import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../auth/auth_service.dart';
import '../chat/chat_service.dart';
import '../components/my_textfield.dart';

class ChatPage extends StatefulWidget {
  final String receiverEmail;
  final String receiverID;

  const ChatPage({
    super.key,
    required this.receiverEmail,
    required this.receiverID,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ChatService _chatService = ChatService();
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _chatService.markConversationAsRead(widget.receiverID);
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> sendMessage() async {
    if (_messageController.text.trim().isEmpty) {
      return;
    }

    await _chatService.sendMessage(widget.receiverID, _messageController.text.trim());
    _messageController.clear();
    await _chatService.markConversationAsRead(widget.receiverID);
  }

  @override
  Widget build(BuildContext context) {
    final senderID = _authService.getCurrentUser()?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.receiverEmail),
      ),
      body: Column(
        children: [
          Expanded(
            child: _buildMessageList(context, senderID),
          ),
          _buildUserInput(context),
        ],
      ),
    );
  }

  Widget _buildMessageList(BuildContext context, String senderID) {
    if (senderID.isEmpty) {
      return const Center(child: Text('Sign in again to continue chatting.'));
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _chatService.getMessages(widget.receiverID, senderID),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Something went wrong.'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Text(
                'No messages yet.\nSend the first hello.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            return _buildMessageItem(context, docs[index], senderID);
          },
        );
      },
    );
  }

  Widget _buildMessageItem(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
    String senderID,
  ) {
    final data = doc.data();
    final isCurrentUser = data['senderID'] == senderID;
    final colors = Theme.of(context).colorScheme;
    final bubbleColor = isCurrentUser ? colors.primary : colors.secondary;
    final textColor = isCurrentUser ? colors.onPrimary : colors.onSecondary;

    return Align(
      alignment: isCurrentUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCurrentUser
                ? colors.primary.withValues(alpha: 0.25)
                : colors.tertiary.withValues(alpha: 0.4),
          ),
        ),
        child: Text(
          data['message']?.toString() ?? '',
          style: TextStyle(color: textColor, height: 1.2),
        ),
      ),
    );
  }

  Widget _buildUserInput(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12.0),
        child: Row(
          children: [
            Expanded(
              child: MyTextField(
                controller: _messageController,
                hintText: 'Type a message',
                obscureText: false,
              ),
            ),
            IconButton(
              onPressed: sendMessage,
              icon: Icon(Icons.send, color: Theme.of(context).colorScheme.primary),
            ),
          ],
        ),
      ),
    );
  }
}
