import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'providers/session_provider.dart';
import 'services/auth_service.dart';
import 'services/chat_service.dart';
import 'services/friend_service.dart';
import 'services/location_service.dart';
import 'services/notification_service.dart';
import 'services/review_service.dart';
import 'services/storage_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => AuthService()),
        Provider(create: (_) => FriendService()),
        Provider(create: (_) => ChatService()),
        Provider(create: (_) => LocationService()),
        Provider(create: (_) => NotificationService()),
        Provider(create: (_) => ReviewService()),
        Provider(create: (_) => StorageService()),
        ChangeNotifierProvider(
          create: (context) => SessionProvider(
            authService: context.read<AuthService>(),
            notificationService: context.read<NotificationService>(),
          )..bootstrap(),
        ),
      ],
      child: const TwoGisSocialApp(),
    ),
  );
}
