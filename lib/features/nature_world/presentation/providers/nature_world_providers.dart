import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/nature_world_controller.dart';

/// State of the Allah'ın Güzel Dünyası activity selection.
final natureWorldControllerProvider =
    NotifierProvider.autoDispose<NatureWorldController, NatureWorldState>(
      NatureWorldController.new,
    );
