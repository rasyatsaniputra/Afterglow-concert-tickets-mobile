import 'package:flutter/material.dart';

/// CTA aksi utama dengan gradien Electric Magenta → Deep Magenta
/// (docs/grilling/bagian-03-komponen.md). Dipakai untuk aksi pembelian dan
/// CTA blok masuk Sign in (redesign-06) — tombol sekunder tetap FilledButton
/// solid.
///
/// Warna gradien diambil dari role tema (primary/secondary) tanpa hex
/// literal baru, sehingga ikut mode terang/gelap.
class GradientCta extends StatelessWidget {
  const GradientCta({
    required this.label,
    this.onPressed,
    this.expand = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = onPressed != null;
    final borderRadius = BorderRadius.circular(28);

    final button = Container(
      height: 48,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, scheme.secondary],
        ),
        borderRadius: borderRadius,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: scheme.onPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward, color: scheme.onPrimary, size: 20),
            ],
          ),
        ),
      ),
    );

    return Opacity(
      opacity: enabled ? 1.0 : 0.5,
      child: expand ? SizedBox(width: double.infinity, child: button) : button,
    );
  }
}
