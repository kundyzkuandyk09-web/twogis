import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/session_provider.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/home/home_shell.dart';
import 'theme/app_theme.dart';

class TwoGisSocialApp extends StatelessWidget {
  const TwoGisSocialApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '2GIS Social',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: Consumer<SessionProvider>(
        builder: (context, session, _) {
          if (session.isBooting) {
            return const _Splash();
          }
          return session.firebaseUser == null
              ? const AuthScreen()
              : const HomeShell();
        },
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Logo(),
            SizedBox(height: 18),
            CircularProgressIndicator(),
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
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF1BA84A),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const SizedBox(
        width: 88,
        height: 88,
        child: Center(
          child: Text(
            '2ГИС',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}
