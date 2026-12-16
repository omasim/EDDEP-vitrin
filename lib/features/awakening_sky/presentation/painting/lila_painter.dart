import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'lila_artwork.dart';

/// Draws Lila from her illustration layers.
///
/// * [waveAngle] bends the waving arm around the shoulder (radians). The
///   image is drawn as a textured mesh whose vertices near the arm are rotated
///   with a soft falloff, so the arm moves without seams or ghosting.
/// * [mouthOpen] (0..1) cross-fades the open-smile overlay over the closed one.
class LilaPainter extends CustomPainter {
  LilaPainter({
    required this.artwork,
    required this.waveAngle,
    required this.mouthOpen,
  }) : super(repaint: artwork);

  final LilaArtwork artwork;
  final double waveAngle;
  final double mouthOpen;

  static const int _cols = 34;
  static const int _rows = 59;

  static final Uint16List _indices = _buildIndices();
  static final Float32List _texCoords = _buildTexCoords();

  static Uint16List _buildIndices() {
    final Uint16List indices = Uint16List((_cols - 1) * (_rows - 1) * 6);
    int n = 0;
    for (int j = 0; j < _rows - 1; j++) {
      for (int i = 0; i < _cols - 1; i++) {
        final int a = j * _cols + i;
        final int b = a + 1;
        final int c = a + _cols;
        final int d = c + 1;
        indices[n++] = a;
        indices[n++] = b;
        indices[n++] = c;
        indices[n++] = b;
        indices[n++] = d;
        indices[n++] = c;
      }
    }
    return indices;
  }

  static Float32List _buildTexCoords() {
    final Float32List tex = Float32List(_cols * _rows * 2);
    int n = 0;
    for (int j = 0; j < _rows; j++) {
      for (int i = 0; i < _cols; i++) {
        tex[n++] = LilaArtwork.width * i / (_cols - 1);
        tex[n++] = LilaArtwork.height * j / (_rows - 1);
      }
    }
    return tex;
  }

  static double _smoothstep(double edge0, double edge1, double x) {
    final double t = ((x - edge0) / (edge1 - edge0)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  /// 1 on the waving arm, fading to 0 into the torso, head and skirt.
  static double _armWeight(double x, double y) {
    final double horizontal =
        1 - _smoothstep(LilaArtwork.armFullUntilX, LilaArtwork.armNoneFromX, x);
    final double vertical =
        _smoothstep(LilaArtwork.armTopFadeFrom, LilaArtwork.armTopFadeTo, y) *
        (1 -
            _smoothstep(
              LilaArtwork.armBottomFadeFrom,
              LilaArtwork.armBottomFadeTo,
              y,
            ));
    return horizontal * vertical;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final ui.Image? body = artwork.body;
    if (body == null) return;

    final double scale = size.height / LilaArtwork.height;
    canvas.save();
    canvas.translate((size.width - LilaArtwork.width * scale) / 2, 0);
    canvas.scale(scale);

    canvas.drawOval(
      Rect.fromCenter(
        center: LilaArtwork.feetCentre + const Offset(0, 4),
        width: LilaArtwork.feetWidth * 1.05,
        height: 30,
      ),
      Paint()
        ..color = const Color(0xFF3F6B45).withValues(alpha: 0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    if (waveAngle == 0) {
      canvas.drawImage(
        body,
        Offset.zero,
        Paint()..filterQuality = FilterQuality.high,
      );
    } else {
      _paintWarped(canvas, body);
    }

    final ui.Image? mouth = artwork.mouthOpen;
    if (mouth != null && mouthOpen > 0.01) {
      canvas.drawImage(
        mouth,
        LilaArtwork.mouthOrigin,
        Paint()
          ..filterQuality = FilterQuality.high
          ..color = Color.fromRGBO(255, 255, 255, mouthOpen.clamp(0.0, 1.0)),
      );
    }
    canvas.restore();
  }

  void _paintWarped(Canvas canvas, ui.Image body) {
    final Float32List positions = Float32List(_cols * _rows * 2);
    final double px = LilaArtwork.shoulderPivot.dx;
    final double py = LilaArtwork.shoulderPivot.dy;
    for (int n = 0; n < positions.length; n += 2) {
      final double x = _texCoords[n];
      final double y = _texCoords[n + 1];
      final double turn = waveAngle * _armWeight(x, y);
      if (turn == 0) {
        positions[n] = x;
        positions[n + 1] = y;
      } else {
        final double cosT = math.cos(turn);
        final double sinT = math.sin(turn);
        final double dx = x - px;
        final double dy = y - py;
        positions[n] = px + dx * cosT - dy * sinT;
        positions[n + 1] = py + dx * sinT + dy * cosT;
      }
    }

    final ui.Vertices vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      positions,
      textureCoordinates: _texCoords,
      indices: _indices,
    );
    final ui.ImageShader shader = ui.ImageShader(
      body,
      ui.TileMode.clamp,
      ui.TileMode.clamp,
      Matrix4.identity().storage,
      filterQuality: FilterQuality.high,
    );
    canvas.drawVertices(vertices, BlendMode.srcOver, Paint()..shader = shader);
    vertices.dispose();
    shader.dispose();
  }

  @override
  bool shouldRepaint(LilaPainter old) =>
      old.artwork != artwork ||
      old.waveAngle != waveAngle ||
      old.mouthOpen != mouthOpen;
}
