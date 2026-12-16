import 'package:flutter/material.dart';

import 'app_shell.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class EddepApp extends StatelessWidget {
  const EddepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'EDDEP',
      theme: AppTheme.light,
      routerConfig: appRouter,
      builder: (BuildContext context, Widget? child) =>
          AppShell(child: child ?? const SizedBox.shrink()),
    );
  }
}
