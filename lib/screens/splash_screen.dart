import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/firebase_bootstrap.dart';
import '../services/user_service.dart';
import '../widgets/empty_state.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'profile_setup_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late Future<FirebaseBootstrapResult> _bootstrapFuture;

  @override
  void initState() {
    super.initState();
    _bootstrapFuture = FirebaseBootstrap.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FirebaseBootstrapResult>(
      future: _bootstrapFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const _SplashLoading();
        }

        final result = snapshot.data!;
        if (!result.isReady) {
          return _FirebaseMissingScreen(
            message: result.errorMessage,
            onRetry: () {
              setState(() {
                _bootstrapFuture = FirebaseBootstrap.initialize();
              });
            },
          );
        }

        return const _AuthGate();
      },
    );
  }
}

class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();
  String? _ensuredUid;
  Future<void>? _ensureFuture;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _authService.authStateChanges(),
      builder: (context, snapshot) {
        final firebaseUser = snapshot.data;
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _SplashLoading();
        }
        if (firebaseUser == null) {
          return const LoginScreen();
        }

        return FutureBuilder<void>(
          future: _ensureUser(firebaseUser),
          builder: (context, ensureSnapshot) {
            if (ensureSnapshot.connectionState == ConnectionState.waiting) {
              return const _SplashLoading();
            }
            return StreamBuilder<AppUser?>(
              stream: _userService.watchUser(firebaseUser.uid),
              builder: (context, userSnapshot) {
                if (userSnapshot.connectionState == ConnectionState.waiting) {
                  return const _SplashLoading();
                }
                final appUser =
                    userSnapshot.data ??
                    AppUser.empty(firebaseUser.uid, email: firebaseUser.email);
                if (!appUser.isProfileComplete) {
                  return ProfileSetupScreen(initialUser: appUser);
                }
                return HomeScreen(currentUser: appUser);
              },
            );
          },
        );
      },
    );
  }

  Future<void> _ensureUser(User firebaseUser) {
    if (_ensuredUid != firebaseUser.uid || _ensureFuture == null) {
      _ensuredUid = firebaseUser.uid;
      _ensureFuture = _userService.ensureUserDocument(firebaseUser);
    }
    return _ensureFuture!;
  }
}

class _SplashLoading extends StatelessWidget {
  const _SplashLoading();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.apartment_rounded, size: 56),
            SizedBox(height: 14),
            Text(
              'EvArk',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            ),
            SizedBox(height: 16),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

class _FirebaseMissingScreen extends StatelessWidget {
  const _FirebaseMissingScreen({required this.onRetry, this.message});

  final VoidCallback onRetry;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: EmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'Firebase baglantisi bekleniyor',
        message:
            'Firebase proje dosyalari henuz eklenmemis gorunuyor. '
            'google-services.json, GoogleService-Info.plist veya '
            'firebase_options.dart ile kurulum tamamlaninca uygulama '
            'dogrudan Auth ve Firestore akisini kullanir.',
        action: FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Tekrar dene'),
        ),
      ),
      bottomNavigationBar: message == null
          ? null
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                message!,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
    );
  }
}
