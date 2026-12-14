import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/session_controller.dart';
import '../router/app_routes.dart';
import 'afterglow_wordmark.dart';

/// Splash screen dengan branding Afterglow (story 39) sekaligus pintu masuk
/// sesi: setelah durasi branding, aplikasi membuka Home bila ada sesi
/// tersimpan atau layar Sign in bila belum.
///
/// Branding final dari user (Fakta tertunda #2 terpenuhi): wordmark dirender
/// [AfterglowWordmark] dan launcher icon dari mark final
/// (tool/afterglow_icon.svg).
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  static const _splashDuration = Duration(milliseconds: 1200);
  Timer? _timer;
  var _minimumDurationElapsed = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_splashDuration, () {
      if (!mounted) return;
      _minimumDurationElapsed = true;
      _openNextScreen();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Navigasi hanya setelah dua syarat terpenuhi: durasi branding selesai
  /// dan pembacaan token dari secure storage selesai.
  void _openNextScreen() {
    if (!_minimumDurationElapsed || !mounted) return;
    final session = ref.read(sessionControllerProvider);
    final signedIn = session.value;
    if (signedIn == null) return; // pembacaan sesi belum selesai
    context.go(signedIn ? AppRoutes.catalog : AppRoutes.signIn);
  }

  @override
  Widget build(BuildContext context) {
    // Sesi bisa selesai dibaca sebelum timer splash habis; dengarkan agar
    // redirect terjadi begitu kedua syarat terpenuhi.
    ref.listen<AsyncValue<bool>>(sessionControllerProvider, (previous, next) {
      _openNextScreen();
    });

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AfterglowWordmark(height: 48),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
