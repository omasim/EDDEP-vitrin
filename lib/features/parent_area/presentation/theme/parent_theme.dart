import 'package:flutter/material.dart';

/// The parent area looks plain and adult on purpose: neutral colours, ordinary
/// text and controls. It shares nothing of Lila's picture-book look, so it is
/// clear at a glance that this is not part of the children's world.
class ParentTheme extends StatelessWidget {
  const ParentTheme({super.key, required this.child});

  final Widget child;

  static ThemeData get data => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF3D6A8E),
      brightness: Brightness.light,
    ),
    visualDensity: VisualDensity.standard,
    cardTheme: const CardThemeData(margin: EdgeInsets.zero),
  );

  @override
  Widget build(BuildContext context) => Theme(data: data, child: child);
}
