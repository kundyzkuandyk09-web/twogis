import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class FriendService {
  FriendService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  Stream<List<UserModel>> usersStream({
    required String currentUid,
    String query = '',
  }) {
    return _users.orderBy('username').snapshots().map((snapshot) {
      final normalized = query.trim().toLowerCase();
      return snapshot.docs
          .map(UserModel.fromFirestore)
          .where((user) => user.uid != currentUid)
          .where((user) {
            if (normalized.isEmpty) return true;
            return user.username.toLowerCase().contains(normalized) ||
                user.email.toLowerCase().contains(normalized);
          })
          .toList();
    });
  }

  Stream<List<UserModel>> friendsStream(String uid) {
    return _users
        .where('friends', arrayContains: uid)
        .orderBy('username')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(UserModel.fromFirestore).toList());
  }

  Stream<List<UserModel>> incomingRequestsStream(String uid) {
    return _users
        .where('outgoingRequests', arrayContains: uid)
        .orderBy('username')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(UserModel.fromFirestore).toList());
  }

  Stream<List<UserModel>> outgoingRequestsStream(String uid) {
    return _users
        .where('incomingRequests', arrayContains: uid)
        .orderBy('username')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(UserModel.fromFirestore).toList());
  }

  Future<void> sendRequest({
    required String fromUid,
    required String toUid,
  }) async {
    if (fromUid == toUid) return;
    final batch = _db.batch();
    batch.update(_users.doc(fromUid), {
      'outgoingRequests': FieldValue.arrayUnion([toUid]),
    });
    batch.update(_users.doc(toUid), {
      'incomingRequests': FieldValue.arrayUnion([fromUid]),
    });
    batch.set(_notification(toUid), {
      'type': 'friend_request',
      'fromUid': fromUid,
      'createdAt': FieldValue.serverTimestamp(),
      'isRead': false,
    });
    await batch.commit();
  }

  Future<void> acceptRequest({
    required String currentUid,
    required String requesterUid,
  }) async {
    final batch = _db.batch();
    batch.update(_users.doc(currentUid), {
      'incomingRequests': FieldValue.arrayRemove([requesterUid]),
      'friends': FieldValue.arrayUnion([requesterUid]),
      'friendsCount': FieldValue.increment(1),
    });
    batch.update(_users.doc(requesterUid), {
      'outgoingRequests': FieldValue.arrayRemove([currentUid]),
      'friends': FieldValue.arrayUnion([currentUid]),
      'friendsCount': FieldValue.increment(1),
    });
    batch.set(_notification(requesterUid), {
      'type': 'friend_accept',
      'fromUid': currentUid,
      'createdAt': FieldValue.serverTimestamp(),
      'isRead': false,
    });
    await batch.commit();
  }

  Future<void> declineRequest({
    required String currentUid,
    required String requesterUid,
  }) async {
    final batch = _db.batch();
    batch.update(_users.doc(currentUid), {
      'incomingRequests': FieldValue.arrayRemove([requesterUid]),
    });
    batch.update(_users.doc(requesterUid), {
      'outgoingRequests': FieldValue.arrayRemove([currentUid]),
    });
    await batch.commit();
  }

  Future<void> cancelRequest({
    required String currentUid,
    required String targetUid,
  }) async {
    final batch = _db.batch();
    batch.update(_users.doc(currentUid), {
      'outgoingRequests': FieldValue.arrayRemove([targetUid]),
    });
    batch.update(_users.doc(targetUid), {
      'incomingRequests': FieldValue.arrayRemove([currentUid]),
    });
    await batch.commit();
  }

  Future<void> removeFriend({
    required String currentUid,
    required String friendUid,
  }) async {
    final batch = _db.batch();
    batch.update(_users.doc(currentUid), {
      'friends': FieldValue.arrayRemove([friendUid]),
      'friendsCount': FieldValue.increment(-1),
    });
    batch.update(_users.doc(friendUid), {
      'friends': FieldValue.arrayRemove([currentUid]),
      'friendsCount': FieldValue.increment(-1),
    });
    await batch.commit();
  }

  DocumentReference<Map<String, dynamic>> _notification(String uid) {
    return _users.doc(uid).collection('notifications').doc();
  }
}
