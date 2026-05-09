import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/message.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String _chatRoomId(String userA, String userB) {
    final ids = [userA, userB]..sort();
    return ids.join('_');
  }

  Stream<List<Map<String, dynamic>>> getUsersStream() {
    return _firestore.collection('Users').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          ...data,
          'uid': data['uid'] ?? doc.id,
          'email': data['email'] ?? '',
        };
      }).toList();
    });
  }

  Stream<List<Map<String, dynamic>>> getConversationPreviewsStream(
    String userID,
  ) {
    return _firestore
        .collection('Users')
        .doc(userID)
        .collection('conversations')
        .snapshots()
        .map((snapshot) {
      final previews = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'conversationId': doc.id,
          'otherUserID': data['otherUserID'] ?? doc.id,
          'otherUserEmail': data['otherUserEmail'] ?? '',
          'lastMessage': data['lastMessage'] ?? '',
          'lastMessageTimestamp': data['lastMessageTimestamp'],
          'unreadCount': data['unreadCount'] ?? 0,
        };
      }).toList();

      previews.sort((a, b) {
        final unreadA = (a['unreadCount'] as num?)?.toInt() ?? 0;
        final unreadB = (b['unreadCount'] as num?)?.toInt() ?? 0;
        if (unreadA != unreadB) {
          return unreadB.compareTo(unreadA);
        }

        final tsA = a['lastMessageTimestamp'] as Timestamp?;
        final tsB = b['lastMessageTimestamp'] as Timestamp?;
        final msA = tsA?.millisecondsSinceEpoch ?? 0;
        final msB = tsB?.millisecondsSinceEpoch ?? 0;
        if (msA != msB) {
          return msB.compareTo(msA);
        }

        return (a['otherUserEmail'] as String).compareTo(
          b['otherUserEmail'] as String,
        );
      });

      return previews;
    });
  }

  Future<void> sendMessage(String receiverID, String message) async {
    final String currentUserID = _auth.currentUser!.uid;
    final String currentUserEmail = _auth.currentUser!.email ?? '';
    final Timestamp timestamp = Timestamp.now();
    final String chatRoomID = _chatRoomId(currentUserID, receiverID);

    final receiverDoc = await _firestore.collection('Users').doc(receiverID).get();
    final receiverEmail = receiverDoc.data()?['email']?.toString() ?? '';

    final Message newMessage = Message(
      senderID: currentUserID,
      senderEmail: currentUserEmail,
      receiverID: receiverID,
      message: message,
      timestamp: timestamp,
    );

    await _firestore
        .collection('chat_rooms')
        .doc(chatRoomID)
        .collection('messages')
        .add(newMessage.toMap());

    await _firestore
        .collection('Users')
        .doc(currentUserID)
        .collection('conversations')
        .doc(receiverID)
        .set(
      {
        'otherUserID': receiverID,
        'otherUserEmail': receiverEmail,
        'lastMessage': message,
        'lastMessageTimestamp': timestamp,
        'unreadCount': 0,
      },
      SetOptions(merge: true),
    );

    await _firestore
        .collection('Users')
        .doc(receiverID)
        .collection('conversations')
        .doc(currentUserID)
        .set(
      {
        'otherUserID': currentUserID,
        'otherUserEmail': currentUserEmail,
        'lastMessage': message,
        'lastMessageTimestamp': timestamp,
        'unreadCount': FieldValue.increment(1),
      },
      SetOptions(merge: true),
    );
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getMessages(
    String userID,
    String otherUserID,
  ) {
    final String chatRoomID = _chatRoomId(userID, otherUserID);

    return _firestore
        .collection('chat_rooms')
        .doc(chatRoomID)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  Future<void> markConversationAsRead(String otherUserID) async {
    final currentUserID = _auth.currentUser?.uid;
    if (currentUserID == null) {
      return;
    }

    await _firestore
        .collection('Users')
        .doc(currentUserID)
        .collection('conversations')
        .doc(otherUserID)
        .set(
      {
        'unreadCount': 0,
      },
      SetOptions(merge: true),
    );
  }
}
