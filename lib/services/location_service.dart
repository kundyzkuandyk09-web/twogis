import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';

import '../models/user_model.dart';

class LocationService {
  LocationService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _db = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  Stream<List<UserModel>> visibleFriendsStream(UserModel currentUser) {
    if (currentUser.friends.isEmpty) return Stream.value([]);
    return _db
        .collection('users')
        .where('friends', arrayContains: currentUser.uid)
        .where('locationSharingEnabled', isEqualTo: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(UserModel.fromFirestore)
              .where((friend) => currentUser.friends.contains(friend.uid))
              .where(
                (friend) => friend.latitude != null && friend.longitude != null,
              )
              .toList(),
        );
  }

  Future<void> setSharingEnabled(bool value) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).update({
      'locationSharingEnabled': value,
      'locationUpdatedAt': FieldValue.serverTimestamp(),
    });
    if (value) await updateCurrentLocation();
  }

  Future<void> updateCurrentLocation() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final permission = await _ensurePermission();
    if (!permission) return;

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 30,
      ),
    );
    await _db.collection('users').doc(uid).update({
      'latitude': position.latitude,
      'longitude': position.longitude,
      'locationUpdatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<bool> _ensurePermission() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) return false;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }
}
