import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_settings.dart';
import 'settings_repository.dart';

/// Where settings are stored. `main` overrides this with the persistent store.
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (Ref ref) => InMemorySettingsRepository(),
);

/// The parents' settings. Changing one never interrupts a running story: each
/// part of the app reads the value it needs when it next needs it.
final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);

class AppSettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(settingsRepositoryProvider).load();

  Future<void> update(AppSettings Function(AppSettings current) change) async {
    state = change(state);
    await ref.read(settingsRepositoryProvider).save(state);
  }
}
