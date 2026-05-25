import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return web;
      case TargetPlatform.linux:
        throw UnsupportedError('Run flutterfire configure for Linux options.');
      case TargetPlatform.fuchsia:
        throw UnsupportedError('Firebase is not configured for Fuchsia.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBc9rDzvH0GkXXJV_15iayG__n-bO5nNlk',
    appId: '1:776165900414:web:77607e891a62b26bfed82f',
    messagingSenderId: '776165900414',
    projectId: 'gis-f3b61',
    authDomain: 'gis-f3b61.firebaseapp.com',
    storageBucket: 'gis-f3b61.firebasestorage.app',
    measurementId: 'G-7HY7ZH3PZC',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAEf0dDAgmb7K4UFsHUn1CLsazQsF2UrZQ',
    appId: '1:776165900414:android:5e6d75a9f1d42bb6fed82f',
    messagingSenderId: '776165900414',
    projectId: 'gis-f3b61',
    storageBucket: 'gis-f3b61.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_WITH_IOS_API_KEY',
    appId: 'REPLACE_WITH_IOS_APP_ID',
    messagingSenderId: 'REPLACE_WITH_SENDER_ID',
    projectId: 'REPLACE_WITH_PROJECT_ID',
    storageBucket: 'REPLACE_WITH_PROJECT_ID.appspot.com',
    iosBundleId: 'com.example.twogis',
  );

  static const FirebaseOptions macos = ios;

  static const FirebaseOptions windows = web;
}
