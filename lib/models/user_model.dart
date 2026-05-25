import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  const UserModel({
    required this.uid,
    required this.username,
    required this.email,
    required this.avatarUrl,
    required this.bio,
    required this.createdAt,
    required this.isOnline,
    required this.lastSeen,
    required this.friendsCount,
    required this.friends,
    required this.incomingRequests,
    required this.outgoingRequests,
    required this.latitude,
    required this.longitude,
    required this.locationUpdatedAt,
    required this.locationSharingEnabled,
    required this.fcmTokens,
  });

  final String uid;
  final String username;
  final String email;
  final String avatarUrl;
  final String bio;
  final DateTime? createdAt;
  final bool isOnline;
  final DateTime? lastSeen;
  final int friendsCount;
  final List<String> friends;
  final List<String> incomingRequests;
  final List<String> outgoingRequests;
  final double? latitude;
  final double? longitude;
  final DateTime? locationUpdatedAt;
  final bool locationSharingEnabled;
  final List<String> fcmTokens;

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return UserModel.fromMap(doc.id, data);
  }

  factory UserModel.fromMap(String uid, Map<String, dynamic> data) {
    return UserModel(
      uid: uid,
      username: (data['username'] ?? '') as String,
      email: (data['email'] ?? '') as String,
      avatarUrl: (data['avatarUrl'] ?? '') as String,
      bio: (data['bio'] ?? '') as String,
      createdAt: _date(data['createdAt']),
      isOnline: (data['isOnline'] ?? false) as bool,
      lastSeen: _date(data['lastSeen']),
      friendsCount: (data['friendsCount'] ?? 0) as int,
      friends: _stringList(data['friends']),
      incomingRequests: _stringList(data['incomingRequests']),
      outgoingRequests: _stringList(data['outgoingRequests']),
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      locationUpdatedAt: _date(data['locationUpdatedAt']),
      locationSharingEnabled: (data['locationSharingEnabled'] ?? false) as bool,
      fcmTokens: _stringList(data['fcmTokens']),
    );
  }

  Map<String, dynamic> toCreateMap() {
    return {
      'uid': uid,
      'username': username,
      'email': email,
      'avatarUrl': avatarUrl,
      'bio': bio,
      'createdAt': FieldValue.serverTimestamp(),
      'isOnline': true,
      'lastSeen': FieldValue.serverTimestamp(),
      'friendsCount': 0,
      'friends': <String>[],
      'incomingRequests': <String>[],
      'outgoingRequests': <String>[],
      'latitude': null,
      'longitude': null,
      'locationUpdatedAt': null,
      'locationSharingEnabled': false,
      'fcmTokens': <String>[],
    };
  }

  Map<String, dynamic> profileUpdateMap() {
    return {
      'username': username,
      'email': email,
      'avatarUrl': avatarUrl,
      'bio': bio,
    };
  }

  UserModel copyWith({
    String? username,
    String? email,
    String? avatarUrl,
    String? bio,
  }) {
    return UserModel(
      uid: uid,
      username: username ?? this.username,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      createdAt: createdAt,
      isOnline: isOnline,
      lastSeen: lastSeen,
      friendsCount: friendsCount,
      friends: friends,
      incomingRequests: incomingRequests,
      outgoingRequests: outgoingRequests,
      latitude: latitude,
      longitude: longitude,
      locationUpdatedAt: locationUpdatedAt,
      locationSharingEnabled: locationSharingEnabled,
      fcmTokens: fcmTokens,
    );
  }

  static DateTime? _date(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  static List<String> _stringList(Object? value) {
    if (value is Iterable) return value.whereType<String>().toList();
    return <String>[];
  }
}
