import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/review_model.dart';

class ReviewService {
  ReviewService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _db = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> _reviewsRef(String placeId) {
    return _db.collection('places').doc(placeId).collection('reviews');
  }

  Stream<List<ReviewModel>> reviewsStream(String placeId) {
    // Fix: keep the UI attached to Firestore with a stream so review changes
    // appear without a manual refresh.
    return _reviewsRef(placeId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => ReviewModel.fromFirestore(placeId: placeId, doc: doc),
              )
              .where((review) => review.text.trim().isNotEmpty)
              .toList(growable: false),
        );
  }

  Future<void> addReview({
    required String placeId,
    required String authorName,
    required int rating,
    required String text,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'not-authenticated',
        message: 'Only authenticated users can post reviews.',
      );
    }

    final cleanText = text.trim();
    if (cleanText.isEmpty) {
      throw ArgumentError('Review text cannot be empty.');
    }

    // Fix: write the review under a stable place document path so fetching and
    // rules both target the same Firestore location.
    await _reviewsRef(placeId).add(
      ReviewModel.createMap(
        authorUid: user.uid,
        authorName: authorName.trim().isEmpty
            ? 'Пользователь'
            : authorName.trim(),
        rating: rating,
        text: cleanText,
      ),
    );
  }
}
