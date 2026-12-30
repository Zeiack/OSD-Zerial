import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_second_diary/utils/app_paths.dart';
import 'package:one_second_diary/utils/utils.dart';

void main() {
  testWidgets('location overlays encode Unicode and emoji as PNG', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final Directory tempDirectory = await Directory.systemTemp.createTemp();
      AppPaths.debugSetPaths(
        videos: tempDirectory.path,
        movies: tempDirectory.path,
        internal: tempDirectory.path,
      );

      try {
        final String path = await Utils.writeLocationOverlay(
          'Tokyo 🌸',
          color: Colors.white,
          outlineColor: Colors.black,
          outlineWidth: 2,
          fontSize: 40,
        );
        final Uint8List bytes = await File(path).readAsBytes();
        expect(bytes.take(8), [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);

        final ui.Codec codec = await ui.instantiateImageCodec(bytes);
        final ui.FrameInfo frame = await codec.getNextFrame();
        expect(frame.image.width, greaterThan(0));
        expect(frame.image.height, greaterThan(0));
        frame.image.dispose();
        codec.dispose();
      } finally {
        AppPaths.debugReset();
        await tempDirectory.delete(recursive: true);
      }
    });
  });
}
