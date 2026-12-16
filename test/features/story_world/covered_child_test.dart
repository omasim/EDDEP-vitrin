import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:eddep/features/story_world/presentation/stages/stage_common.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Image = (Uint8List, int);

Future<_Image> _render(void Function(Canvas canvas) draw, int size) async {
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  draw(Canvas(recorder));
  final ui.Image image = await recorder.endRecording().toImage(size, size);
  final ByteData? data = await image.toByteData();
  return (data!.buffer.asUint8List(), size);
}

/// r, g, b, a of the pixel at (x, y), each 0..255.
(int, int, int, int) _pixel(_Image img, int x, int y) {
  final int i = (y * img.$2 + x) * 4;
  return (img.$1[i], img.$1[i + 1], img.$1[i + 2], img.$1[i + 3]);
}

int _channel(double v) => (v * 255).round();

bool _near((int, int, int, int) p, Color c, int tolerance) =>
    (p.$1 - _channel(c.r)).abs() <= tolerance &&
    (p.$2 - _channel(c.g)).abs() <= tolerance &&
    (p.$3 - _channel(c.b)).abs() <= tolerance;

void main() {
  const int size = 400;
  const Offset feet = Offset(200, 380);
  const double height = 360;
  const double headR = height * 0.2;
  // paintCoveredChild puts the head centre here.
  final Offset head = feet + const Offset(0, -height + headR * 1.25);

  // Every hair colour used anywhere in the child figures.
  const List<Color> hairColours = <Color>[
    Color(0xFF8A5A3C),
    Color(0xFF4A2F26),
    Color(0xFF7A4A2E),
    Color(0xFF3F3346),
  ];

  for (final (String name, Color scarf, Color dress)
      in <(String, Color, Color)>[
        ('Lila', const Color(0xFFC9B3EA), const Color(0xFFB39BD8)),
        ('Mina', const Color(0xFFFFE08A), const Color(0xFFF6D28B)),
      ]) {
    Future<_Image> draw(WidgetTester tester, {bool closed = true}) async {
      return (await tester.runAsync(
        () => _render((Canvas canvas) {
          paintCoveredChild(
            canvas,
            feet,
            height,
            scarf: scarf,
            dress: dress,
            eyesClosed: closed,
            handsFolded: true,
          );
        }, size),
      ))!;
    }

    testWidgets('$name in prayer dress shows no hair colour anywhere', (
      tester,
    ) async {
      final _Image img = await draw(tester);
      int hairLike = 0;
      for (int y = 0; y < size; y++) {
        for (int x = 0; x < size; x++) {
          final (int, int, int, int) p = _pixel(img, x, y);
          if (p.$4 < 250) continue;
          if (hairColours.any((Color hair) => _near(p, hair, 6))) hairLike++;
        }
      }
      expect(hairLike, 0);
    });

    testWidgets(
      '$name: only the face opening shows skin or features on the head',
      (tester) async {
        for (final bool closed in <bool>[true, false]) {
          final _Image img = await draw(tester, closed: closed);
          final Color shade = Color.lerp(scarf, const Color(0xFF000000), 0.08)!;
          // The face opening of paintCoveredChild, with a little tolerance.
          final Offset face = head + const Offset(0, headR * 0.12);
          const double rx = headR * 0.75 + 3;
          const double ry = headR * 0.81 + 3;

          int outside = 0;
          int skinInside = 0;
          for (
            int y = math.max(0, (head.dy - headR * 1.6).round());
            y < (head.dy + headR * 1.1).round();
            y++
          ) {
            for (
              int x = math.max(0, (head.dx - headR * 1.8).round());
              x < math.min(size, (head.dx + headR * 1.8).round());
              x++
            ) {
              final (int, int, int, int) p = _pixel(img, x, y);
              if (p.$4 < 250) continue; // background or antialiased edge
              if (_near(p, scarf, 14) || _near(p, shade, 14)) continue;
              final double dx = (x - face.dx) / rx;
              final double dy = (y - face.dy) / ry;
              if (dx * dx + dy * dy <= 1) {
                skinInside++;
              } else {
                outside++;
              }
            }
          }
          expect(skinInside, greaterThan(500), reason: 'the face is visible');
          expect(
            outside,
            0,
            reason: 'nothing but scarf outside the face opening',
          );
        }
      },
    );
  }

  testWidgets('the dress is long: no legs are drawn, only the shoes show', (
    tester,
  ) async {
    final _Image img = (await tester.runAsync(
      () => _render((Canvas canvas) {
        paintCoveredChild(
          canvas,
          feet,
          height,
          scarf: const Color(0xFFC9B3EA),
          dress: const Color(0xFFB39BD8),
        );
      }, size),
    ))!;
    const Color skin = Color(0xFFF6D3B3);
    // Between the legs' place and the hem nothing is skin coloured.
    for (
      double y = feet.dy - height * 0.2;
      y < feet.dy - height * 0.06;
      y += 3
    ) {
      for (
        double x = feet.dx - height * 0.14;
        x <= feet.dx + height * 0.14;
        x += 3
      ) {
        expect(
          _near(_pixel(img, x.round(), y.round()), skin, 10),
          isFalse,
          reason: 'skin at ($x, $y)',
        );
      }
    }
  });
}
