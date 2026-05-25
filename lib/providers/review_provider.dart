import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/review_model.dart';
import '../services/review_service.dart';

class ReviewProvider extends ChangeNotifier {
  ReviewProvider({required this.placeId, required this.reviewService});

  final String placeId;
  final ReviewService reviewService;

  StreamSubscription<List<ReviewModel>>? _subscription;
  List<ReviewModel> reviews = const [];
  Object? error;
  bool isLoading = true;
  bool isPosting = false;

  double get averageRating {
    if (reviews.isEmpty) return 0;
    final total = reviews.fold<int>(0, (sum, review) => sum + review.rating);
    return total / reviews.length;
  }

  void start() {
    debugPrint('Reviews[$placeId]: loading started');
    isLoading = true;
    error = null;
    notifyListeners();

    // Fix: Provider owns the Firestore subscription, which prevents missing
    // rebuilds when the place details screen is rebuilt by Navigator/Provider.
    _subscription?.cancel();
    _subscription = reviewService
        .reviewsStream(placeId)
        .listen(
          (items) {
            debugPrint('Reviews[$placeId]: loaded ${items.length} item(s)');
            reviews = items;
            isLoading = false;
            error = null;
            notifyListeners();
          },
          onError: (Object e, StackTrace stackTrace) {
            debugPrint('Reviews[$placeId]: Firestore error $e');
            reviews = const [];
            isLoading = false;
            error = e;
            notifyListeners();
          },
        );
  }

  Future<void> addReview({
    required String authorName,
    required int rating,
    required String text,
  }) async {
    debugPrint('Reviews[$placeId]: posting review');
    isPosting = true;
    error = null;
    notifyListeners();

    try {
      await reviewService.addReview(
        placeId: placeId,
        authorName: authorName,
        rating: rating,
        text: text,
      );
      debugPrint('Reviews[$placeId]: post succeeded');
    } catch (e) {
      debugPrint('Reviews[$placeId]: post failed $e');
      error = e;
      rethrow;
    } finally {
      isPosting = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
