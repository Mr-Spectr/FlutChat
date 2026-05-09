import 'package:flutter/material.dart';

import '../auth/auth_service.dart';
import '../chat/chat_service.dart';
import '../components/my_drawer.dart';
import '../components/user_tile.dart';
import 'chat_page.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final ChatService _chatService = ChatService();
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    final currentUser = _authService.getCurrentUser();
    final currentUserID = currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('HAD Chat'),
      ),
      drawer: const MyDrawer(),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _chatService.getConversationPreviewsStream(currentUserID),
              builder: (context, conversationSnapshot) {
                if (conversationSnapshot.hasError) {
                  return const Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Text('Something went wrong.'),
                  );
                }

                if (conversationSnapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final conversations = conversationSnapshot.data ?? [];
                final conversationIds = conversations
                    .map((conversation) =>
                        (conversation['otherUserID'] ?? '').toString())
                    .where((id) => id.isNotEmpty)
                    .toSet();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (conversations.isNotEmpty) ...[
                      _buildSectionTitle('Chats'),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: conversations.length,
                        itemBuilder: (context, index) {
                          final conversation = conversations[index];
                          final receiverEmail =
                              (conversation['otherUserEmail'] ?? '').toString();
                          final receiverID =
                              (conversation['otherUserID'] ?? '').toString();
                          final lastMessage =
                              (conversation['lastMessage'] ?? '').toString();
                          final unreadCount =
                              (conversation['unreadCount'] as num?)?.toInt() ?? 0;

                          if (receiverEmail.isEmpty || receiverID.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          return UserTile(
                            text: receiverEmail,
                            subtitle: lastMessage.isEmpty
                                ? 'Tap to open chat'
                                : lastMessage,
                            unreadCount: unreadCount,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChatPage(
                                    receiverEmail: receiverEmail,
                                    receiverID: receiverID,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                    _buildSectionTitle('People'),
                    StreamBuilder<List<Map<String, dynamic>>>(
                      stream: _chatService.getUsersStream(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Padding(
                            padding: EdgeInsets.all(24.0),
                            child: Text('Something went wrong.'),
                          );
                        }

                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Padding(
                            padding: EdgeInsets.all(24.0),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        final users = snapshot.data ?? [];
                        final visibleUsers = currentUser == null
                            ? users
                            : users
                                .where((userData) =>
                                    userData['email'] != currentUser.email &&
                                    !conversationIds.contains(
                                      (userData['uid'] ?? '').toString(),
                                    ))
                                .toList();

                        if (visibleUsers.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(24.0),
                            child: Text(
                              'No more users to show.',
                              textAlign: TextAlign.center,
                            ),
                          );
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: visibleUsers.length,
                          itemBuilder: (context, index) {
                            return _buildUserListItem(visibleUsers[index], context);
                          },
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildUserListItem(
    Map<String, dynamic> userData,
    BuildContext context,
  ) {
    final receiverEmail = (userData['email'] ?? '').toString();
    final receiverID = (userData['uid'] ?? '').toString();

    if (receiverEmail.isEmpty || receiverID.isEmpty) {
      return const SizedBox.shrink();
    }

    return UserTile(
      text: receiverEmail,
      subtitle: 'Tap to start chatting',
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatPage(
              receiverEmail: receiverEmail,
              receiverID: receiverID,
            ),
          ),
        );
      },
    );
  }
}
