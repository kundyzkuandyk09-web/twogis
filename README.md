# 2GIS Social Flutter App

Flutter + Firebase social layer for a 2GIS-style city app.

## Features

- Firebase Authentication email/password.
- Firestore user profiles with `uid`, `username`, `email`, `avatarUrl`, `bio`,
  `createdAt`, `isOnline`, `lastSeen`, `friendsCount`, `friends`,
  `incomingRequests`, `outgoingRequests`, `latitude`, `longitude`,
  `locationUpdatedAt`, `locationSharingEnabled`, and `fcmTokens`.
- Friends system with realtime friends, user search, incoming/outgoing requests,
  accept, decline, cancel, and remove friend.
- Firestore batch writes for two-sided friend updates.
- Realtime chats with `chats/{chatId}` and `messages/{messageId}`.
- Unread counters, last message, read status, online status, and last seen.
- Firebase Storage avatar upload.
- Firebase Cloud Messaging token registration and notification documents for
  friend requests, friend accepts, and new messages.
- 2GIS-like Material 3 map screen with realtime friend location pins.
- Light/dark Material 3 themes.

## Packages

The important packages are already in `pubspec.yaml`:

```yaml
firebase_core
firebase_auth
cloud_firestore
firebase_storage
firebase_messaging
geolocator
image_picker
intl
provider
```

Install/update them:

```bash
flutter pub get
```

## Firebase Setup

1. Create a Firebase project.
2. Enable Authentication > Email/Password.
3. Create Cloud Firestore.
4. Create Firebase Storage.
5. Enable Cloud Messaging.
6. Install FlutterFire CLI:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

`flutterfire configure` must replace `lib/firebase_options.dart` with real
project keys.

## Android Setup

- Put `android/app/google-services.json` from Firebase into the Android app.
- `AndroidManifest.xml` already includes internet, location, and notification
  permissions.
- For Android 13+, notification permission is requested by FCM at runtime.

## iOS Setup

- Put `ios/Runner/GoogleService-Info.plist` from Firebase into the iOS Runner.
- Enable Push Notifications and Background Modes in Xcode.
- Add location usage descriptions to `ios/Runner/Info.plist` if you ship iOS:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Friends can see your location only when sharing is enabled.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Select an avatar for your profile.</string>
```

## Web Setup

Run `flutterfire configure` and select Web. The generated Firebase options will
include `authDomain`, `projectId`, and web app IDs.

## Firestore Deploy

```bash
firebase deploy --only firestore:rules,firestore:indexes
```

## Push Notifications

The client saves FCM tokens and writes notification documents. Direct client FCM
sending is not secure, so `functions/index.js` sends pushes with Firebase Admin
SDK when `users/{uid}/notifications/{notificationId}` is created.

Deploy rules, indexes, and functions:

```bash
firebase deploy --only firestore,functions
```

## Run

```bash
flutter run
```
