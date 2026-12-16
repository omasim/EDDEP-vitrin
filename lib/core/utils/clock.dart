import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The current time. Tests replace it to control the day and the hour.
final clockProvider = Provider<DateTime Function()>((Ref ref) => DateTime.now);
