import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';

class SessionProvider extends ChangeNotifier {
  SessionProvider({
    required this.authService,
    required this.notificationService,
  });

  final AuthService authService;
  final NotificationService notificationService;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<UserModel?>? _profileSub;

  User? firebaseUser;
  UserModel? profile;

  bool isBooting = true;

  void bootstrap() {
    _authSub = authService.authStateChanges.listen((user) async {
      firebaseUser = user;

      await _profileSub?.cancel();
      profile = null;

      // USER LOGGED IN
      if (user != null) {
        debugPrint('USER LOGGED IN: ${user.uid}');

        // IMPORTANT:
        // Allow app to continue immediately
        isBooting = false;
        notifyListeners();

        // Set online status
        try {
          await authService.setOnline(true);
        } catch (e) {
          debugPrint('setOnline error: $e');
        }

        // Initialize notifications safely
        try {
          await notificationService.bootstrap();
        } catch (e) {
          debugPrint('Notification bootstrap error: $e');
        }

        // Listen to Firestore profile
        _profileSub = authService.currentUserProfileStream().listen((value) {
          debugPrint('PROFILE LOADED');

          profile = value;

          notifyListeners();
        });
      } else {
        debugPrint('USER LOGGED OUT');

        isBooting = false;
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
