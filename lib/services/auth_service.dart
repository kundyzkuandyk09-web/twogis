import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Stream<UserModel?> currentUserProfileStream() {
    final uid = currentUser?.uid;
    if (uid == null) return Stream.value(null);
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }

  Future<UserCredential> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user!;
    await user.updateDisplayName(username.trim());

    final profile = UserModel(
      uid: user.uid,
      username: username.trim(),
      email: email.trim(),
      avatarUrl: '',
      bio: '',
      createdAt: null,
      isOnline: true,
      lastSeen: null,
      friendsCount: 0,
      friends: const [],
      incomingRequests: const [],
      outgoingRequests: const [],
      latitude: null,
      longitude: null,
      locationUpdatedAt: null,
      locationSharingEnabled: false,
      fcmTokens: const [],
    );
    await _db.collection('users').doc(user.uid).set(profile.toCreateMap());
    return credential;
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await setOnline(true);
    return credential;
  }

  Future<void> signOut() async {
    await setOnline(false);
    await _auth.signOut();
  }

  Future<void> setOnline(bool value) async {
    final uid = currentUser?.uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).set({
      'isOnline': value,
      'lastSeen': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> updateProfile(UserModel user) async {
    await _db.collection('users').doc(user.uid).update(user.profileUpdateMap());
    await currentUser?.updateDisplayName(user.username);
  }

  Future<void> updateAvatar(String avatarUrl) async {
    final uid = currentUser?.uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).update({'avatarUrl': avatarUrl});
    await currentUser?.updatePhotoURL(avatarUrl);
  }
}
