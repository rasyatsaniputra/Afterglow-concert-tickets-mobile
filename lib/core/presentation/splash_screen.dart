import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/session_controller.dart';
import '../router/app_routes.dart';
import '../theme/app_theme.dart';
import 'afterglow_wordmark.dart';

/// Splash screen dengan branding Afterglow (story 39) sekaligus pintu masuk
/// sesi: setelah durasi branding, aplikasi membuka Home bila ada sesi
/// tersimpan atau layar Sign in bila belum.
///
/// Redesign-07 (rujukan `00-splash-loader.png`, adaptasi `home-sec-01.png`):
/// wordmark asli dengan shimmer menyala bertahap (±1s) di atas satu
/// spotlight radial gradient halus, progress bar 2px magenta, tanpa teks
/// loading. Logika sesi & navigasi tidak berubah.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _splashDuration = Duration(milliseconds: 1200);

  /// Shimmer huruf bertahap ±1s (README adaptasi: 800–1200ms).
  static const _shimmerDuration = Duration(milliseconds: 1000);
  Timer? _timer;
  late final AnimationController _shimmer;
  var _minimumDurationElapsed = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_splashDuration, () {
      if (!mounted) return;
      _minimumDurationElapsed = true;
      _openNextScreen();
    });
    _shimmer = AnimationController(vsync: this, duration: _shimmerDuration)
      ..forward();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shimmer.dispose();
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

    // Spec redesign-07: spotlight di Void Black — splash selalu kanvas
    // gelap apa pun tema aktif (rujukan `00-splash-loader.png`), warna
    // tetap dari AppPalette, bukan literal tersebar.
    return Scaffold(
      backgroundColor: AppPalette.voidBlack,
      body: Stack(
        children: [
          // Satu spotlight radial gradient halus di atas Void Black —
          // vignette panggung versi mini (adaptasi home-sec-01.png).
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topCenter,
                  radius: 1.1,
                  colors: [
                    AppPalette.electricMagenta.withValues(alpha: 0.14),
                    AppPalette.electricMagenta.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ShimmerWordmark(animation: _shimmer),
                const SizedBox(height: 24),
                // Progress bar 2px magenta, tanpa teks loading. Lebar
                // dibatasi kecil di bawah wordmark — bukan full-bleed.
                ExcludeSemantics(
                  child: SizedBox(
                    width: 160,
                    child: LinearProgressIndicator(
                      minHeight: 2,
                      backgroundColor: Colors.transparent,
                      valueColor: const AlwaysStoppedAnimation(
                        AppPalette.electricMagenta,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Wordmark asli dengan shimmer bertahap: bagian huruf yang sudah "menyala"
/// tumbuh kiri → kanan mengikuti [animation]; tepi kanan memudar halus
/// sehingga huruf menyala bergantian, dan pada t=1 wordmark menyala penuh
/// tanpa lompatan visual. Kanvas splash Void Black, jadi tint wordmark
/// Soft White tetap di kedua tema. Hanya `AnimatedBuilder` tanpa paket
/// baru (keputusan motion grilling Q10).
class _ShimmerWordmark extends StatelessWidget {
  const _ShimmerWordmark({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final onSurface = AppPalette.softWhite;
    final dim = onSurface.withValues(alpha: 0.25);

    // Reduce motion (EntranceFade): langsung menyala penuh tanpa ayunan.
    if (MediaQuery.disableAnimationsOf(context) || !animation.isAnimating) {
      return const AfterglowWordmark(height: 48, color: AppPalette.softWhite);
    }

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            // [menyala … tepi t … redup]: region kiri t sudah menyala penuh,
            // sisanya masih redup; pada t=1 seluruh gradient menyala penuh.
            colors: [onSurface, onSurface, dim],
            stops: [0.0, t, 1.0],
          ).createShader(bounds),
          child: child,
        );
      },
      child: const AfterglowWordmark(height: 48),
    );
  }
}
