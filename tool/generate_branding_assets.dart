// Generator aset branding final Afterglow.
//
// Fakta tertunda #2 terpenuhi: wordmark dan icon mark final dari user.
// - Wordmark: sumber putih-di-atas-hitam (tool/wordmark_source.png) diubah
//   menjadi putih-di-atas-transparan — luminance dijadikan alpha.
// - Icon mark: dirender 1:1 dari tool/afterglow_icon.svg (viewBox 32) ke
//   PNG launcher full-bleed + foreground adaptif.
//
// Setelah generator ini dijalankan, regenerasi mipmap Android dengan:
// dart run flutter_launcher_icons
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const size = 1024;

// Lebar tepi halus (px) untuk semua coverage — meniru antialias SVG.
const feather = 1.0;

// Warna final dari color scheme Afterglow (lihat core/theme/app_theme.dart).
const voidBlack = [0x0B, 0x09, 0x0B];
const electricMagenta = [0xD1, 0x4D, 0x91];
const softWhite = [0xF8, 0xF0, 0xF5];

// Sumber wordmark dari user: putih di atas hitam, tanpa alpha.
const wordmarkSourcePath = 'tool/wordmark_source.png';
const wordmarkOutputPath = 'assets/branding/afterglow_wordmark.png';

void main() {
  Directory('assets/branding').createSync(recursive: true);
  generateLauncherIcon();
  generateWordmark();
  stdout.writeln('Aset branding final dibuat di assets/branding/');
}

/// Icon mark final sesuai tool/afterglow_icon.svg (viewBox 32):
/// disc hitam r15 + ring magenta tebal 2, dot magenta r6, dan arc putih
/// r12 kuadran kanan-atas dengan ujung membulat.
void generateLauncherIcon() {
  // Full-bleed: mark memenuhi kanvas (r16 termasuk stroke = setengah viewBox).
  File('assets/branding/app_icon.png')
      .writeAsBytesSync(img.encodePng(_drawIconMark(size / 32)));

  // Foreground adaptif: mark diskalakan ke safe zone (~66%) di atas canvas
  // transparan; background adaptif diisi Void Black dari palet.
  File('assets/branding/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(_drawIconMark(size * 0.66 / 32)));
}

img.Image _drawIconMark(double unit) {
  // numChannels: 4 eksplisit — default konstruktor Image adalah 3 (RGB),
  // sehingga alpha dari coverage antialias ikut tertulis di PNG.
  final icon = img.Image(width: size, height: size, numChannels: 4);
  final center = size / 2.0;
  final dotRadius = 6 * unit;
  final ringRadius = 15 * unit;
  final ringWidth = 2 * unit;
  final arcRadius = 12 * unit;
  final arcHalfWidth = unit;
  final angularFeather = feather / arcRadius;

  for (final pixel in icon) {
    final dx = pixel.x + 0.5 - center;
    final dy = pixel.y + 0.5 - center;
    final d = math.sqrt(dx * dx + dy * dy);

    var r = 0.0, g = 0.0, b = 0.0, a = 0.0;
    void over(List<int> rgb, double cov) {
      if (cov <= 0) return;
      r = rgb[0] * cov + r * (1 - cov);
      g = rgb[1] * cov + g * (1 - cov);
      b = rgb[2] * cov + b * (1 - cov);
      a = cov + a * (1 - cov);
    }

    // 1. Disc hitam r15.
    over(voidBlack, _disc(d, ringRadius));
    // 2. Ring magenta: stroke r15 tebal 2.
    over(electricMagenta, _ring(d, ringRadius, ringWidth));
    // 3. Dot magenta r6.
    over(electricMagenta, _disc(d, dotRadius));
    // 4. Arc putih r12 kuadran kanan-atas (−90°…0°) dengan round cap.
    over(softWhite,
        _arcCoverage(dx, dy, arcRadius, arcHalfWidth, angularFeather));

    icon.setPixelRgba(pixel.x, pixel.y, r.round(), g.round(), b.round(),
        (a * 255).round());
  }
  return icon;
}

double _disc(double d, double radius) => _edge(d, radius, feather);

double _ring(double d, double radius, double width) =>
    _edge(d, radius + width / 2, feather) *
    (1 - _edge(d, radius - width / 2, feather));

double _arcCoverage(
  double dx,
  double dy,
  double arcRadius,
  double halfWidth,
  double angularFeather,
) {
  final d = math.sqrt(dx * dx + dy * dy);
  final theta = math.atan2(dy, dx); // −π/2 (atas) … 0 (kanan)
  var cov = _ring(d, arcRadius, halfWidth * 2) *
      _edge(theta, 0, angularFeather) *
      _edge(-theta, math.pi / 2, angularFeather);

  // Round cap: disc di kedua ujung arc (atas dan kanan).
  final capTop = math.sqrt(dx * dx + (dy + arcRadius) * (dy + arcRadius));
  final capRight = math.sqrt((dx - arcRadius) * (dx - arcRadius) + dy * dy);
  cov = math.max(cov, _disc(capTop, halfWidth));
  cov = math.max(cov, _disc(capRight, halfWidth));
  return cov;
}

/// 1 di dalam (v ≤ boundary), 0 di luar, dengan tepi selebar [f] px.
double _edge(double v, double boundary, double f) =>
    ((boundary + f / 2 - v) / f).clamp(0.0, 1.0);

/// Wordmark final: luminance sumber dijadikan alpha sehingga hasilnya
/// putih-di-atas-transparan dengan tepi antialias utuh. Runtime mewarnai
/// ulang aset ini per tema (BlendMode.srcIn) — lihat AfterglowWordmark.
void generateWordmark() {
  final source = img.decodePng(File(wordmarkSourcePath).readAsBytesSync());
  if (source == null) {
    stderr.writeln('Gagal membaca wordmark sumber: $wordmarkSourcePath');
    exitCode = 1;
    return;
  }
  final output = img.Image(
    width: source.width,
    height: source.height,
    numChannels: 4,
  );
  for (final pixel in output) {
    final src = source.getPixel(pixel.x, pixel.y);
    final luminance = (0.2126 * src.r + 0.7152 * src.g + 0.0722 * src.b) / 255;
    // Titik hitam sumber: latar wordmark bukan #000000 murni (~4% putih),
    // dipetakan ke alpha 0 agar tidak menyisakan blok samar saat ditint
    // per tema di runtime.
    const blackPoint = 0.045;
    final alpha =
        ((luminance - blackPoint) / (1 - blackPoint)).clamp(0.0, 1.0);
    output.setPixelRgba(
      pixel.x,
      pixel.y,
      255,
      255,
      255,
      (alpha * 255).round(),
    );
  }
  File(wordmarkOutputPath).writeAsBytesSync(img.encodePng(output));
}
