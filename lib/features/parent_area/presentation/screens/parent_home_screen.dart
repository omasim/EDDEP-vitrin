import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/settings/age_group.dart';
import '../../../../core/settings/app_settings.dart';
import '../../../../core/settings/settings_providers.dart';
import '../../domain/notification_content.dart';
import '../../domain/notification_planner.dart';
import '../providers/parent_providers.dart';
import 'parent_format.dart';
import 'parent_guard.dart';

/// Settings for parents: age group, sounds, reduced motion, notifications and
/// the way to the story history. Plain and text based on purpose; it looks
/// nothing like the children's world.
class ParentHomeScreen extends ConsumerWidget {
  const ParentHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ParentGuard(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Ebeveyn Alanı'),
          leading: IconButton(
            tooltip: 'Çocuk alanına dön',
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go(AppRoutes.map),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: const <Widget>[
                  _PrivacyNote(),
                  SizedBox(height: 16),
                  _AgeSection(),
                  SizedBox(height: 16),
                  _SoundSection(),
                  SizedBox(height: 16),
                  _MotionSection(),
                  SizedBox(height: 16),
                  _NotificationSection(),
                  SizedBox(height: 16),
                  _HistoryLink(),
                  SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) {
    return Text(
      'Bu ayarlar yalnızca bu cihazda saklanır. EDDEP hesap, mikrofon, kişisel bilgi '
      'veya sunucuya veri gönderimi kullanmaz.',
      style: Theme.of(context).textTheme.bodyMedium,
    );
  }
}

class _AgeSection extends ConsumerWidget {
  const _AgeSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AgeGroup age = ref.watch(
      appSettingsProvider.select((s) => s.ageGroup),
    );
    return _Section(
      title: 'Yaş grubu',
      children: <Widget>[
        SegmentedButton<AgeGroup>(
          segments: const <ButtonSegment<AgeGroup>>[
            ButtonSegment<AgeGroup>(
              value: AgeGroup.threeToFour,
              label: Text('3–4 yaş'),
            ),
            ButtonSegment<AgeGroup>(
              value: AgeGroup.fiveToSix,
              label: Text('5–6 yaş'),
            ),
          ],
          selected: <AgeGroup>{age},
          onSelectionChanged: (Set<AgeGroup> chosen) => unawaited(
            ref
                .read(appSettingsProvider.notifier)
                .update((AppSettings s) => s.copyWith(ageGroup: chosen.single)),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          age == AgeGroup.threeToFour
              ? 'İpuçları daha çabuk gelir ve nereye dokunulacağını doğrudan söyler.'
              : 'Çocuğa daha çok zaman tanınır; ilk ipucu bir soru olur ("Sence şimdi hangisine dokunalım?"), doğrudan ipucu biraz sonra gelir.',
        ),
        const SizedBox(height: 8),
        Text(
          'Değişiklik, açık olan hikâyeyi bozmaz; bir sonraki soruda uygulanır.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _SoundSection extends ConsumerWidget {
  const _SoundSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSettings settings = ref.watch(appSettingsProvider);
    void set(AppSettings Function(AppSettings) change) =>
        unawaited(ref.read(appSettingsProvider.notifier).update(change));
    return _Section(
      title: 'Ses',
      children: <Widget>[
        _VolumeTile(
          label: 'Lila’nın konuşması',
          value: settings.speechVolume,
          onChanged: (double v) =>
              set((AppSettings s) => s.copyWith(speechVolume: v)),
        ),
        _VolumeTile(
          label: 'Şarkılar',
          value: settings.songVolume,
          onChanged: (double v) =>
              set((AppSettings s) => s.copyWith(songVolume: v)),
        ),
        _VolumeTile(
          label: 'Ortam sesleri',
          value: settings.ambienceVolume,
          onChanged: (double v) =>
              set((AppSettings s) => s.copyWith(ambienceVolume: v)),
        ),
        const SizedBox(height: 4),
        Text(
          'Ezan kaydı bu ayarlardan etkilenmez; cihazın ses düzeyiyle çalar. '
          'Konuşma sesi bir sonraki cümlede, diğerleri hemen uygulanır.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _VolumeTile extends StatefulWidget {
  const _VolumeTile({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  State<_VolumeTile> createState() => _VolumeTileState();
}

class _VolumeTileState extends State<_VolumeTile> {
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    final double shown = _dragging ?? widget.value;
    return Row(
      children: <Widget>[
        Expanded(flex: 3, child: Text(widget.label)),
        Expanded(
          flex: 4,
          child: Slider(
            value: shown,
            divisions: 20,
            label: '%${(shown * 100).round()}',
            semanticFormatterCallback: (double v) => '%${(v * 100).round()}',
            onChanged: (double v) => setState(() => _dragging = v),
            onChangeEnd: (double v) {
              setState(() => _dragging = null);
              widget.onChanged(v);
            },
          ),
        ),
        SizedBox(
          width: 44,
          child: Text('%${(shown * 100).round()}', textAlign: TextAlign.end),
        ),
      ],
    );
  }
}

class _MotionSection extends ConsumerWidget {
  const _MotionSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool reduce = ref.watch(
      appSettingsProvider.select((s) => s.reduceMotion),
    );
    return _Section(
      title: 'Hareket',
      children: <Widget>[
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Hareketi azalt'),
          subtitle: const Text(
            'Kamera hareketleri ve süs hareketleri azalır; hikâyelerin sırası ve dokunma aynı kalır. '
            'Cihazın kendi “hareketi azalt” ayarı da her zaman geçerlidir.',
          ),
          value: reduce,
          onChanged: (bool v) => unawaited(
            ref
                .read(appSettingsProvider.notifier)
                .update((AppSettings s) => s.copyWith(reduceMotion: v)),
          ),
        ),
      ],
    );
  }
}

class _NotificationSection extends ConsumerWidget {
  const _NotificationSection();

  Future<void> _toggle(BuildContext context, WidgetRef ref, bool on) async {
    final NotificationCenter center = ref.read(notificationCenterProvider);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    if (!on) {
      await center.disable();
      return;
    }
    final bool? agreed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Bildirimleri açalım mı?'),
        content: const Text(
          'Tamamlanan hikâyeler hakkında kısa, samimi bildirimler hazırlanır.\n\n'
          '• Günde en fazla bir bildirim gelir.\n'
          '• Yalnızca uygulama arka plandayken gösterilir; çocuk uygulamayı kullanırken hiçbir şey görünmez.\n'
          '• Çocuğunuzun adı veya kişisel bilgisi kullanılmaz.\n'
          '• Bildirimler bu cihazda oluşturulur; hiçbir veri gönderilmez.\n\n'
          'Devam ederseniz cihaz bildirim izni isteyebilir.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('İzin iste ve aç'),
          ),
        ],
      ),
    );
    if (agreed != true) return;
    final bool granted = await center.enable();
    if (!granted) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Bildirim izni verilmedi. İsterseniz cihaz ayarlarından izin verip tekrar deneyebilirsiniz.',
          ),
        ),
      );
    }
  }

  Future<int?> _pickTime(BuildContext context, int minutes) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    return picked == null ? null : picked.hour * 60 + picked.minute;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final NotificationSettings n = ref.watch(
      appSettingsProvider.select((s) => s.notifications),
    );
    ref.watch(notificationStateProvider);
    ref.watch(appSettingsProvider);
    void set(NotificationSettings Function(NotificationSettings) change) =>
        unawaited(
          ref
              .read(appSettingsProvider.notifier)
              .update(
                (AppSettings s) =>
                    s.copyWith(notifications: change(s.notifications)),
              ),
        );
    final NotificationPlan? next = n.enabled
        ? ref.read(notificationCenterProvider).preview()
        : null;

    return _Section(
      title: 'Bildirimler',
      children: <Widget>[
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Hikâye bildirimleri'),
          subtitle: const Text(
            'Tamamlanan hikâyeler hakkında günde en fazla bir kısa haber.',
          ),
          value: n.enabled,
          onChanged: (bool v) => unawaited(_toggle(context, ref, v)),
        ),
        if (n.enabled) ...<Widget>[
          const SizedBox(height: 8),
          Text('Ne zaman?', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          SegmentedButton<DeliveryMode>(
            segments: const <ButtonSegment<DeliveryMode>>[
              ButtonSegment<DeliveryMode>(
                value: DeliveryMode.afterLeaving,
                label: Text('Uygulama kapanınca'),
              ),
              ButtonSegment<DeliveryMode>(
                value: DeliveryMode.atTime,
                label: Text('Belirli saatte'),
              ),
            ],
            selected: <DeliveryMode>{n.deliveryMode},
            onSelectionChanged: (Set<DeliveryMode> v) => set(
              (NotificationSettings s) => s.copyWith(deliveryMode: v.single),
            ),
          ),
          if (n.deliveryMode == DeliveryMode.atTime)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Saat'),
              trailing: Text(formatMinutes(n.deliveryMinutes)),
              onTap: () async {
                final int? m = await _pickTime(context, n.deliveryMinutes);
                if (m != null) {
                  set(
                    (NotificationSettings s) => s.copyWith(deliveryMinutes: m),
                  );
                }
              },
            ),
          const Divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Sessiz saatler'),
            subtitle: const Text(
              'Bu aralıkta bildirim gelmez; sonrasına ertelenir.',
            ),
            value: n.quietEnabled,
            onChanged: (bool v) =>
                set((NotificationSettings s) => s.copyWith(quietEnabled: v)),
          ),
          if (n.quietEnabled) ...<Widget>[
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Başlangıç'),
              trailing: Text(formatMinutes(n.quietStartMinutes)),
              onTap: () async {
                final int? m = await _pickTime(context, n.quietStartMinutes);
                if (m != null) {
                  set(
                    (NotificationSettings s) =>
                        s.copyWith(quietStartMinutes: m),
                  );
                }
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Bitiş'),
              trailing: Text(formatMinutes(n.quietEndMinutes)),
              onTap: () async {
                final int? m = await _pickTime(context, n.quietEndMinutes);
                if (m != null) {
                  set(
                    (NotificationSettings s) => s.copyWith(quietEndMinutes: m),
                  );
                }
              },
            ),
          ],
          const Divider(),
          Text(
            next == null ? 'Örnek bildirim' : 'Sıradaki bildirim',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          Text(next?.content.body ?? NotificationTexts.seed),
          if (next != null) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              'Planlanan zaman: ${formatDateTime(next.deliverAt)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 8),
          Text(
            'Bir hikâyenin tamamlanması, çocuğun mesajı öğrendiği anlamına gelmez; '
            'metinler bunu iddia etmez, konuşmak için bir fırsat sunar.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}

class _HistoryLink extends StatelessWidget {
  const _HistoryLink();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.history),
        title: const Text('Tamamlanan hikâyeler'),
        subtitle: const Text('Resimli geçmiş ve yeniden oynatma'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => unawaited(context.push<void>(AppRoutes.parentHistory)),
      ),
    );
  }
}
