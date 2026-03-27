import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import '../models/models.dart';

class ChatProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<MessageModel> _messages = [];
  bool _isLoading = false;

  List<MessageModel> get messages => _messages;
  bool get isLoading => _isLoading;

  Stream<List<MessageModel>> getMessagesStream(
    String userId,
    String otherUserId,
  ) {
    // Query all messages where either user is involved
    // We'll filter in memory to avoid composite index requirements
    return _firestore
        .collection('messages')
        .where('senderId', whereIn: [userId, otherUserId])
        .snapshots()
        .map((snapshot) {
      final allMessages = snapshot.docs
          .map((doc) => MessageModel.fromFirestore(doc))
          .where((msg) =>
              // Filter to only messages between these two users
              (msg.senderId == userId && msg.receiverId == otherUserId) ||
              (msg.senderId == otherUserId && msg.receiverId == userId))
          .toList();
      
      // Sort by timestamp descending
      allMessages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      
      return allMessages;
    });
  }

  Future<void> sendMessage(MessageModel message) async {
    try {
      await _firestore.collection('messages').add(message.toMap());
    } catch (e) {
      print('Error sending message: $e');
      rethrow; // Re-throw to allow UI to handle the error
    }
  }

  Future<void> markAsRead(String messageId) async {
    try {
      await _firestore.collection('messages').doc(messageId).update({
        'isRead': true,
      });
    } catch (e) {
      print('Error marking message as read: $e');
    }
  }

  Future<List<UserModel>> getChatContacts(String currentUserId) async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('users').get();

      return snapshot.docs
          .where((doc) => doc.id != currentUserId)
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error getting chat contacts: $e');
      return [];
    }
  }
}
