import 'package:flutter/material.dart';

/// Animasi masuk ringan: fade + geser vertikal kecil, hanya implicit
/// animation tanpa paket baru (grilling Q10, redesign-03). Diekstrak dari
/// pola privat kartu katalog supaya layar riwayat/kuitansi/refund memakai
/// motion yang sama tanpa menyalin widget per berkas. Indeks dibatasi agar
/// daftar panjang tidak menumpuk keterlambatan; `disableAnimations`
/// (reduce motion) mematikan animasi sepenuhnya.
class EntranceFade extends StatelessWidget {
  const EntranceFade({required this.child, this.index = 0, super.key});

  final Widget child;

  /// Urutan kemunculan dalam daftar; dipakai membatasi durasi per indeks.
  final int index;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final steps = index.clamp(0, 8);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: reduceMotion
          ? Duration.zero
          : Duration(milliseconds: 320 + steps * 40),
      curve: Curves.easeOut,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
