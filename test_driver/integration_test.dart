// Driver integration test: menjembatani hasil test di perangkat ke host.
// Versi extended — setiap binding.takeScreenshot() di test dituliskan
// onScreenshot ke berkas <dir>/<nama>.png di host.
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() => integrationDriver(
      onScreenshot: (String name, List<int> image,
          [Map<String, Object?>? args]) async {
        final dir = Directory(
            Platform.environment['SHOTS_DIR'] ?? 'shots_dark');
        if (!dir.existsSync()) dir.createSync(recursive: true);
        File('${dir.path}/$name.png').writeAsBytesSync(image);
        return true;
      },
    );
