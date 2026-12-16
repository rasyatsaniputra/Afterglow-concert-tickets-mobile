import 'package:flutter/material.dart';

/// Kartu stub tiket dengan lingkaran notch di kiri-kanan tengah, terangkat
/// dari `_NotchCircle` privat layar detail tiket (redesign-01) supaya motif
/// yang sama dipakai layarmomen lain (tiket, kuitansi, checkout) tanpa fork.
/// Varian lewat parameter: latar, border, radius, dan notch.
class TicketStubCard extends StatelessWidget {
  const TicketStubCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.backgroundColor,
    this.borderColor,
    this.borderRadius = 16,
    this.notchColor,
    this.showNotches = true,
    this.notchDiameter = 24,
    this.onTap,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Latar kartu; default `surfaceContainer` tema.
  final Color? backgroundColor;

  /// Border kartu; default `outlineVariant` tema.
  final Color? borderColor;
  final double borderRadius;

  /// Warna lingkaran notch; default `surface` tema (latar layar di
  /// belakang kartu), sehingga notch tampak terpotong dari kartu.
  final Color? notchColor;
  final bool showNotches;
  final double notchDiameter;

  /// Ketuk di seluruh kartu (mis. kartu pass di daftar tiket membuka
  /// detail). Null berarti kartu tidak interaktif — perilakunya sama
  /// seperti sebelum parameter ini ada.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final notch = notchColor ?? scheme.surface;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            color: backgroundColor ?? scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: borderColor ?? scheme.outlineVariant),
          ),
          // InkWell di atas latar kartu: material transparan memberi
          // kanvas splash sendiri sehingga ripple terlihat di atas
          // dekorasi Container (bukan tertutup latar opaquenya), dan
          // padding dipindah ke dalam InkWell supaya ripple mencapai
          // tepi kartu. Tanpa onTap, InkWell inert.
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(borderRadius),
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
        if (showNotches) ...[
          Positioned(
            left: -notchDiameter / 2,
            top: 0,
            bottom: 0,
            child: Center(
              child: _NotchCircle(diameter: notchDiameter, color: notch),
            ),
          ),
          Positioned(
            right: -notchDiameter / 2,
            top: 0,
            bottom: 0,
            child: Center(
              child: _NotchCircle(diameter: notchDiameter, color: notch),
            ),
          ),
        ],
      ],
    );
  }
}

/// Satu lingkaran notch berwarna latar layar di tepi kartu.
class _NotchCircle extends StatelessWidget {
  const _NotchCircle({required this.diameter, required this.color});

  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
