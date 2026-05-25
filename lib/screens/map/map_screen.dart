import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/place_model.dart';
import '../../models/user_model.dart';
import '../../providers/session_provider.dart';
import '../../services/location_service.dart';
import '../../widgets/avatar.dart';
import '../places/place_details_screen.dart';
import '../profile/user_profile_screen.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final current = context.watch<SessionProvider>().profile!;
    final location = context.read<LocationService>();
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: _MapCanvas()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const _Logo(),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SearchBar(
                      hintText: 'Поиск мест, друзей',
                      leading: const Icon(Icons.search),
                      onTap: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
          for (final place in seedPlaces) _PlacePin(place: place),
          StreamBuilder<List<UserModel>>(
            stream: location.visibleFriendsStream(current),
            builder: (context, snapshot) {
              final friends = snapshot.data ?? [];
              return Stack(
                children: friends
                    .map((friend) => _FriendPin(friend: friend))
                    .toList(growable: false),
              );
            },
          ),
          Positioned(
            right: 16,
            bottom: 104,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'share_location',
                  tooltip: 'Делиться геолокацией',
                  onPressed: () => location.setSharingEnabled(
                    !current.locationSharingEnabled,
                  ),
                  child: Icon(
                    current.locationSharingEnabled
                        ? Icons.visibility
                        : Icons.visibility_off,
                  ),
                ),
                const SizedBox(height: 10),
                FloatingActionButton.small(
                  heroTag: 'update_location',
                  tooltip: 'Обновить геолокацию',
                  onPressed: location.updateCurrentLocation,
                  child: const Icon(Icons.my_location),
                ),
              ],
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: _LocationPanel(user: current),
          ),
        ],
      ),
    );
  }
}

class _MapCanvas extends StatelessWidget {
  const _MapCanvas();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MapPainter(Theme.of(context).brightness),
      child: const SizedBox.expand(),
    );
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter(this.brightness);

  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    final dark = brightness == Brightness.dark;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = dark ? const Color(0xFF18231C) : const Color(0xFFE9F3EA),
    );
    final water = Paint()
      ..color = dark ? const Color(0xFF173040) : const Color(0xFFD8ECF8);
    canvas.drawCircle(Offset(size.width * .86, size.height * .22), 118, water);

    final road = Paint()
      ..color = dark ? const Color(0xFF33453A) : Colors.white
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    final smallRoad = Paint()
      ..color = dark
          ? const Color(0xFF26382F)
          : Colors.white.withValues(alpha: .75)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(-20, size.height * .22),
      Offset(size.width + 30, size.height * .64),
      road,
    );
    canvas.drawLine(
      Offset(size.width * .18, -10),
      Offset(size.width * .7, size.height + 40),
      road,
    );
    for (var i = 0; i < 8; i++) {
      final y = size.height * (.15 + i * .1);
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y + (i.isEven ? 28 : -30)),
        smallRoad,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) =>
      oldDelegate.brightness != brightness;
}

class _PlacePin extends StatelessWidget {
  const _PlacePin({required this.place});

  final PlaceModel place;

  @override
  Widget build(BuildContext context) {
    final offset = _mapOffset(context, place.latitude, place.longitude);
    return Positioned(
      left: offset.dx,
      top: offset.dy,
      child: GestureDetector(
        // Fix: tapping a place now opens the detail route that renders reviews.
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => PlaceDetailsScreen(place: place)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  place.icon,
                  color: const Color(0xFF1BA84A),
                  size: 20,
                ),
              ),
            ),
            const SizedBox(height: 4),
            DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                child: Text(
                  place.name,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FriendPin extends StatelessWidget {
  const _FriendPin({required this.friend});

  final UserModel friend;

  @override
  Widget build(BuildContext context) {
    final offset = _mapOffset(context, friend.latitude!, friend.longitude!);
    return Positioned(
      left: offset.dx,
      top: offset.dy,
      child: GestureDetector(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => UserProfileScreen(user: friend)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF1BA84A), width: 3),
                shape: BoxShape.circle,
              ),
              child: UserAvatar(user: friend, radius: 20),
            ),
            const SizedBox(height: 4),
            Text(
              friend.username,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationPanel extends StatelessWidget {
  const _LocationPanel({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(
              user.locationSharingEnabled
                  ? Icons.location_on
                  : Icons.location_off,
              color: const Color(0xFF1BA84A),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                user.locationSharingEnabled
                    ? 'Геолокация видна друзьям realtime'
                    : 'Геолокация скрыта от друзей',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 54,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF1BA84A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        '2ГИС',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
      ),
    );
  }
}

Offset _mapOffset(BuildContext context, double lat, double lng) {
  final size = MediaQuery.sizeOf(context);
  final x = ((lng - 76.84) / .14).clamp(.08, .84).toDouble();
  final y = ((43.27 - lat) / .10).clamp(.18, .78).toDouble();
  return Offset(size.width * x, math.max(104, size.height * y));
}
