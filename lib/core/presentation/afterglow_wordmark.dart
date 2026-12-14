import 'package:flutter/material.dart';

/// Wordmark Afterglow dari aset final user (Fakta tertunda #2 — bagian
/// wordmark).
///
/// Aset disimpan putih-di-atas-transparan (dibangkitkan ulang oleh
/// tool/generate_branding_assets.dart) lalu diwarnai ulang lewat
/// BlendMode.srcIn. Default mengikuti onSurface tema: Soft White di mode
/// gelap dan Light Text di mode terang sesuai color scheme final.
class AfterglowWordmark extends StatelessWidget {
  const AfterglowWordmark({super.key, this.height = 48, this.color});

  static const _assetPath = 'assets/branding/afterglow_wordmark.png';

  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? Theme.of(context).colorScheme.onSurface;
    return Image.asset(
      _assetPath,
      height: height,
      fit: BoxFit.contain,
      color: tint,
      colorBlendMode: BlendMode.srcIn,
      semanticLabel: 'Afterglow',
    );
  }
}
