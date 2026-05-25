import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/chat_model.dart';
import '../models/message_model.dart';

class ChatService {
  ChatService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _chats =>
      _db.collection('chats');

  String chatIdFor(String a, String b) {
    final ids = [a, b]..sort();
    return '${ids.first}_${ids.last}';
  }

  Stream<List<ChatModel>> chatsStream(String uid) {
    return _chats
        .where('participants', arrayContains: uid)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(ChatModel.fromFirestore).toList());
  }

  Stream<ChatModel?> chatStream(String currentUid, String friendUid) {
    return _chats.doc(chatIdFor(currentUid, friendUid)).snapshots().map((doc) {
      if (!doc.exists) return null;
      return ChatModel.fromFirestore(doc);
    });
  }

  Stream<List<MessageModel>> messagesStream(String chatId) {
    return _chats
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(80)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(MessageModel.fromFirestore).toList(),
        );
  }

  Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    final clean = text.trim();
    if (clean.isEmpty) return;

    final chatId = chatIdFor(senderId, receiverId);
    final chatRef = _chats.doc(chatId);
    final messageRef = chatRef.collection('messages').doc();
    final batch = _db.batch();

    batch.set(chatRef, {
      'participants': [senderId, receiverId],
      'lastMessage': clean,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'lastSenderId': senderId,
      'updatedAt': FieldValue.serverTimestamp(),
      'unreadCount.$receiverId': FieldValue.increment(1),
      'unreadCount.$senderId': 0,
    }, SetOptions(merge: true));
    batch.set(
      messageRef,
      MessageModel(
        id: messageRef.id,
        chatId: chatId,
        text: clean,
        senderId: senderId,
        createdAt: null,
        isRead: false,
      ).toCreateMap(),
    );
    batch.set(
      _db.collection('users').doc(receiverId).collection('notifications').doc(),
      {
        'type': 'message',
        'chatId': chatId,
        'fromUid': senderId,
        'preview': clean,
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false,
      },
    );
    await batch.commit();
  }

  Future<void> markRead({
    required String chatId,
    required String readerUid,
  }) async {
    final unread = await _chats
        .doc(chatId)
        .collection('messages')
        .where('senderId', isNotEqualTo: readerUid)
        .where('isRead', isEqualTo: false)
        .limit(100)
        .get();

    final batch = _db.batch();
    for (final doc in unread.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    batch.set(_chats.doc(chatId), {
      'unreadCount.$readerUid': 0,
    }, SetOptions(merge: true));
    await batch.commit();
  }
}
