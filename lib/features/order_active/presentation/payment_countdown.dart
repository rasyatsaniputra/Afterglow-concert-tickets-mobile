import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';

import '../../../core/presentation/eyebrow_label.dart';
import '../../../core/theme/app_theme.dart';

/// Batas "segera berakhir" countdown pembayaran (redesign-04, Q24): di bawah
/// ambang ini angka tampil merah (error), di atasnya aksen warning.
const paymentCountdownUrgentBelow = Duration(minutes: 5);

/// Sisa waktu sampai [expiresAt] dari [now], tidak pernah negatif —
/// tenggat yang sudah lewat tampil `00:00`, bukan durasi negatif.
Duration paymentRemaining(DateTime expiresAt, DateTime now) {
  final remaining = expiresAt.difference(now);
  return remaining.isNegative ? Duration.zero : remaining;
}

/// Benar bila sisa waktu berada di bawah ambang darurat (Q24). Durasi nol
/// (sudah lewat) termasuk darurat; tepat 5:00 belum.
bool paymentCountdownIsUrgent(Duration remaining) =>
    remaining < paymentCountdownUrgentBelow;

/// Format sisa waktu ala web (`15:00`): `MM:SS`, atau `HH:MM:SS` bila
/// mencapai satu jam. Durasi negatif dijepit ke `00:00` (pola
/// [paymentRemaining]).
String formatPaymentRemaining(Duration remaining) {
  final clamped = remaining.isNegative ? Duration.zero : remaining;
  final totalSeconds = clamped.inSeconds;
  final seconds = totalSeconds % 60;

  String twoDigits(int value) => value.toString().padLeft(2, '0');

  final totalMinutes = totalSeconds ~/ 60;
  if (totalMinutes >= 60) {
    return '${twoDigits(totalMinutes ~/ 60)}:'
        '${twoDigits(totalMinutes % 60)}:${twoDigits(seconds)}';
  }
  return '${twoDigits(totalMinutes)}:${twoDigits(seconds)}';
}

/// Countdown pembayaran tick-per-detik mono (redesign-04, Q24) dari
/// `payment_expires_at` order aktif.
///
/// Waktu dibaca lewat `clock.now()` (paket `clock`) supaya test widget
/// dapat memajukan jam palsu secara deterministik — di luar test jam itu
/// adalah waktu nyata perangkat. Tiap tick menghitung ulang sisa dari
/// tenggat absolut, jadi keterlambatan timer tidak menumpuk drift.
/// Aksen warning; berubah merah (error) saat sisa < 5 menit.
///
/// Angka dibungkus `Semantics` berlabel "label sisa" dan anak-anaknya
/// di-`ExcludeSemantics`: pengumuman angka mentah tiap detik tidak berguna
/// bagi pembaca layar — informasi tenggat absolut tetap tersedia sebagai
/// teks terpisah di banner.
class PaymentCountdown extends StatefulWidget {
  const PaymentCountdown({
    required this.expiresAt,
    required this.label,
    super.key,
  });

  /// Tenggat absolut (`payment_expires_at` dari API, zona UTC apa adanya).
  final DateTime expiresAt;

  /// Label kecil di atas angka (sudah terlokalisasi oleh pemanggil).
  final String label;

  @override
  State<PaymentCountdown> createState() => _PaymentCountdownState();
}

class _PaymentCountdownState extends State<PaymentCountdown> {
  Timer? _timer;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = paymentRemaining(widget.expiresAt, clock.now());
    _startTimer();
  }

  @override
  void didUpdateWidget(PaymentCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expiresAt != widget.expiresAt) {
      _remaining = paymentRemaining(widget.expiresAt, clock.now());
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = null;
    if (_remaining <= Duration.zero) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final next = paymentRemaining(widget.expiresAt, clock.now());
    if (!mounted) return;
    if (next == Duration.zero) {
      _timer?.cancel();
      _timer = null;
    }
    if (next != _remaining) {
      setState(() => _remaining = next);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final urgent = paymentCountdownIsUrgent(_remaining);
    // Merah saat <5 menit (Q24); di atasnya aksen warning semantik.
    final color = urgent
        ? theme.colorScheme.error
        : theme.extension<AppSemanticColors>()!.warning;
    final text = formatPaymentRemaining(_remaining);

    return Semantics(
      label: '${widget.label} $text',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            EyebrowLabel(widget.label),
            const SizedBox(height: 2),
            Text(
              text,
              key: const Key('orderActiveCountdownText'),
              // Peran labelMedium adalah mono (JetBrains Mono di tema) —
              // ukuran dibesarkan lewat copyWith tanpa fontFamily literal.
              style: theme.textTheme.labelMedium?.copyWith(
                color: color,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
