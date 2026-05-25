import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/place_model.dart';
import '../../models/review_model.dart';
import '../../providers/review_provider.dart';
import '../../providers/session_provider.dart';
import '../../services/review_service.dart';

class PlaceDetailsScreen extends StatelessWidget {
  const PlaceDetailsScreen({super.key, required this.place});

  final PlaceModel place;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ReviewProvider(
        placeId: place.id,
        reviewService: context.read<ReviewService>(),
      )..start(),
      child: _PlaceDetailsView(place: place),
    );
  }
}

class _PlaceDetailsView extends StatelessWidget {
  const _PlaceDetailsView({required this.place});

  final PlaceModel place;

  @override
  Widget build(BuildContext context) {
    final reviews = context.watch<ReviewProvider>();
    final liveRating = reviews.averageRating;
    final displayedRating = reviews.reviews.isEmpty ? place.rating : liveRating;

    return Scaffold(
      appBar: AppBar(title: Text(place.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          _PlaceHeader(
            place: place,
            rating: displayedRating,
            reviewsCount: reviews.reviews.length,
          ),
          const SizedBox(height: 18),
          const _ReviewsSection(),
        ],
      ),
    );
  }
}

class _PlaceHeader extends StatelessWidget {
  const _PlaceHeader({
    required this.place,
    required this.rating,
    required this.reviewsCount,
  });

  final PlaceModel place;
  final double rating;
  final int reviewsCount;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: const Color(
                    0xFF1BA84A,
                  ).withValues(alpha: .12),
                  child: Icon(place.icon, color: const Color(0xFF1BA84A)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(place.category),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 18),
                const SizedBox(width: 6),
                Expanded(child: Text(place.address)),
              ],
            ),
            const SizedBox(height: 12),
            _RatingLine(rating: rating, reviewsCount: reviewsCount),
          ],
        ),
      ),
    );
  }
}

class _RatingLine extends StatelessWidget {
  const _RatingLine({required this.rating, required this.reviewsCount});

  final double rating;
  final int reviewsCount;

  @override
  Widget build(BuildContext context) {
    final rounded = rating.clamp(0, 5).toDouble();
    return Row(
      children: [
        Icon(Icons.star, color: Colors.amber.shade700, size: 22),
        const SizedBox(width: 6),
        Text(
          rounded.toStringAsFixed(1),
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        const SizedBox(width: 8),
        Text(
          reviewsCount == 0 ? 'пока нет отзывов' : '$reviewsCount отзывов',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class _ReviewsSection extends StatelessWidget {
  const _ReviewsSection();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReviewProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Отзывы',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        const _ReviewComposer(),
        const SizedBox(height: 16),
        if (provider.isLoading)
          const _ReviewsLoading()
        else if (provider.error != null)
          _ReviewsError(error: provider.error!)
        else if (provider.reviews.isEmpty)
          const _ReviewsEmpty()
        else
          ...provider.reviews.map(
            (review) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ReviewTile(review: review),
            ),
          ),
      ],
    );
  }
}

class _ReviewComposer extends StatefulWidget {
  const _ReviewComposer();

  @override
  State<_ReviewComposer> createState() => _ReviewComposerState();
}

class _ReviewComposerState extends State<_ReviewComposer> {
  final _controller = TextEditingController();
  int _rating = 5;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final provider = context.watch<ReviewProvider>();
    final user = session.firebaseUser;
    final profile = session.profile;

    if (user == null) {
      // Fix: authenticated posting is enforced in UI and service, so anonymous
      // users get a clear state instead of a hidden Firebase exception.
      return const _InfoBox(text: 'Войдите, чтобы оставить отзыв.');
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Ваш отзыв',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                _RatingPicker(
                  value: _rating,
                  onChanged: provider.isPosting
                      ? null
                      : (value) => setState(() => _rating = value),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _controller,
              enabled: !provider.isPosting,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Поделитесь впечатлением',
                border: OutlineInputBorder(),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: provider.isPosting
                    ? null
                    : () => _submit(
                        context,
                        profile?.username ?? user.email ?? '',
                      ),
                icon: provider.isPosting
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
                label: const Text('Отправить'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit(BuildContext context, String authorName) async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Напишите текст отзыва');
      return;
    }

    setState(() => _error = null);
    try {
      await context.read<ReviewProvider>().addReview(
        authorName: authorName,
        rating: _rating,
        text: text,
      );
      _controller.clear();
      if (mounted) setState(() => _rating = 5);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Не удалось отправить отзыв. Попробуйте ещё раз.',
        );
      }
    }
  }
}

class _RatingPicker extends StatelessWidget {
  const _RatingPicker({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final rating = index + 1;
        return IconButton(
          constraints: const BoxConstraints.tightFor(width: 36, height: 36),
          padding: EdgeInsets.zero,
          tooltip: '$rating',
          onPressed: onChanged == null ? null : () => onChanged!(rating),
          icon: Icon(
            rating <= value ? Icons.star : Icons.star_border,
            color: Colors.amber.shade700,
          ),
        );
      }),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final ReviewModel review;

  @override
  Widget build(BuildContext context) {
    final createdAt = review.createdAt;
    final dateText = createdAt == null
        ? 'только что'
        : DateFormat('dd.MM.yyyy HH:mm').format(createdAt);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    review.authorName,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
                _Stars(value: review.rating),
              ],
            ),
            const SizedBox(height: 4),
            Text(dateText, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 10),
            Text(review.text),
          ],
        ),
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
        (index) => Icon(
          index < value ? Icons.star : Icons.star_border,
          color: Colors.amber.shade700,
          size: 18,
        ),
      ),
    );
  }
}

class _ReviewsLoading extends StatelessWidget {
  const _ReviewsLoading();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class _ReviewsError extends StatelessWidget {
  const _ReviewsError({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return _InfoBox(
      text:
          'Не удалось загрузить отзывы. Проверьте Firebase и правила доступа.',
      icon: Icons.error_outline,
      color: Theme.of(context).colorScheme.error,
    );
  }
}

class _ReviewsEmpty extends StatelessWidget {
  const _ReviewsEmpty();

  @override
  Widget build(BuildContext context) {
    return const _InfoBox(
      text: 'Отзывов пока нет. Будьте первым, кто расскажет об этом месте.',
      icon: Icons.rate_review_outlined,
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({
    required this.text,
    this.icon = Icons.info_outline,
    this.color,
  });

  final String text;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? Theme.of(context).colorScheme.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, color: effectiveColor),
            const SizedBox(width: 10),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }
}
