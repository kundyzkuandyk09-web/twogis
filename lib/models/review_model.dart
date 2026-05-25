import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.placeId,
    required this.authorUid,
    required this.authorName,
    required this.rating,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String placeId;
  final String authorUid;
  final String authorName;
  final int rating;
  final String text;
  final DateTime? createdAt;

  factory ReviewModel.fromFirestore({
    required String placeId,
    required DocumentSnapshot<Map<String, dynamic>> doc,
  }) {
    final data = doc.data() ?? {};
    return ReviewModel(
      id: doc.id,
      placeId: placeId,
      authorUid: (data['authorUid'] ?? '') as String,
      authorName: (data['authorName'] ?? 'Пользователь') as String,
      rating: ((data['rating'] as num?) ?? 0).clamp(0, 5).toInt(),
      text: (data['text'] ?? '') as String,
      createdAt: _date(data['createdAt']),
    );
  }

  static Map<String, dynamic> createMap({
    required String authorUid,
    required String authorName,
    required int rating,
    required String text,
  }) {
    return {
      'authorUid': authorUid,
      'authorName': authorName,
      'rating': rating.clamp(1, 5),
      'text': text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  static DateTime? _date(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
