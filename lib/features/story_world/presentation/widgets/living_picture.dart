import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../painting/living_scene.dart';

/// A picture whose parts move as its [LivingScene] says. It fills the space it
/// is given. Until the picture is decoded, or without a scene or [time], the
/// still picture shows.
class LivingPicture extends StatefulWidget {
  const LivingPicture({
    super.key,
    required this.asset,
    required this.scene,
    required this.time,
  });

  final String asset;
  final LivingScene? scene;

  /// 0..1 over [LivingScene.period]; null for a picture at rest.
  final Animation<double>? time;

  @override
  State<LivingPicture> createState() => _LivingPictureState();
}

class _LivingPictureState extends State<LivingPicture> {
  ImageStream? _stream;
  ImageInfo? _image;
  late final ImageStreamListener _listener = ImageStreamListener(
    (ImageInfo info, bool synchronous) {
      setState(() {
        _image?.dispose();
        _image = info;
      });
    },
    // The still picture below reports the problem.
    onError: (Object error, StackTrace? stack) {},
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(LivingPicture oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset != widget.asset) _resolve();
  }

  void _resolve() {
    final ImageStream stream = AssetImage(
      widget.asset,
    ).resolve(createLocalImageConfiguration(context));
    if (stream.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _stream = stream..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LivingScene? scene = widget.scene;
    final Animation<double>? time = widget.time;
    final ImageInfo? image = _image;
    if (scene == null || time == null || image == null) {
      return Image.asset(widget.asset, fit: BoxFit.fill);
    }
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _LivingPainter(image.image, scene, time),
      ),
    );
  }
}

/// Draws the picture on a fine mesh whose corners move with the scene, then
/// the scene's lights over it.
class _LivingPainter extends CustomPainter {
  _LivingPainter(this.image, this.scene, this.time) : super(repaint: time) {
    _buildMesh();
  }

  final ui.Image image;
  final LivingScene scene;
  final Animation<double> time;

  /// Side of one mesh cell, in picture pixels.
  static const double _cell = 12;

  late final int _columns;
  late final int _rows;
  late final Float32List _rest;
  late final Float32List _now;
  late final Float32List _texture;
  late final Uint16List _triangles;
  Paint? _paint;

  void _buildMesh() {
    _columns = (scene.size.width / _cell).ceil();
    _rows = (scene.size.height / _cell).ceil();
    final int points = (_columns + 1) * (_rows + 1);
    _rest = Float32List(points * 2);
    _now = Float32List(points * 2);
    _texture = Float32List(points * 2);
    final double tx = image.width / scene.size.width;
    final double ty = image.height / scene.size.height;
    int i = 0;
    for (int r = 0; r <= _rows; r++) {
      final double y = scene.size.height * r / _rows;
      for (int c = 0; c <= _columns; c++) {
        final double x = scene.size.width * c / _columns;
        _rest[i] = x;
        _rest[i + 1] = y;
        _texture[i] = x * tx;
        _texture[i + 1] = y * ty;
        i += 2;
      }
    }
    _triangles = Uint16List(_columns * _rows * 6);
    int k = 0;
    for (int r = 0; r < _rows; r++) {
      for (int c = 0; c < _columns; c++) {
        final int a = r * (_columns + 1) + c;
        final int b = a + _columns + 1;
        _triangles[k++] = a;
        _triangles[k++] = a + 1;
        _triangles[k++] = b;
        _triangles[k++] = a + 1;
        _triangles[k++] = b + 1;
        _triangles[k++] = b;
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double t = time.value;
    for (int i = 0; i < _rest.length; i += 2) {
      final Offset shift = scene.shiftAt(_rest[i], _rest[i + 1], t);
      _now[i] = _rest[i] + shift.dx;
      _now[i + 1] = _rest[i + 1] + shift.dy;
    }
    final Paint paint = _paint ??= Paint()
      ..shader = ImageShader(
        image,
        TileMode.clamp,
        TileMode.clamp,
        Matrix4.identity().storage,
        filterQuality: FilterQuality.medium,
      );
    final ui.Vertices vertices = ui.Vertices.raw(
      VertexMode.triangles,
      _now,
      textureCoordinates: _texture,
      indices: _triangles,
    );
    canvas
      ..save()
      ..scale(size.width / scene.size.width, size.height / scene.size.height)
      ..drawVertices(vertices, BlendMode.srcOver, paint);
    for (final Effect effect in scene.effects) {
      effect.paint(canvas, scene, t);
    }
    canvas.restore();
    vertices.dispose();
  }

  @override
  bool shouldRepaint(_LivingPainter old) =>
      old.image != image || old.scene != scene;
}
