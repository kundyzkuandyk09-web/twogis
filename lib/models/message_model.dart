import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  const MessageModel({
    required this.id,
    required this.chatId,
    required this.text,
    required this.senderId,
    required this.createdAt,
    required this.isRead,
  });

  final String id;
  final String chatId;
  final String text;
  final String senderId;
  final DateTime? createdAt;
  final bool isRead;

  factory MessageModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return MessageModel(
      id: doc.id,
      chatId: (data['chatId'] ?? '') as String,
      text: (data['text'] ?? '') as String,
      senderId: (data['senderId'] ?? '') as String,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      isRead: (data['isRead'] ?? false) as bool,
    );
  }

  Map<String, dynamic> toCreateMap() {
    return {
      'chatId': chatId,
      'text': text,
      'senderId': senderId,
      'createdAt': FieldValue.serverTimestamp(),
      'isRead': false,
    };
  }
}
