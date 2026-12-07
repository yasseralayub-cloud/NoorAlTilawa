import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/settings/settings_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../khatma/khatma_providers.dart' show reminderSchedulerProvider;
import '../adhan_schedule_service.dart';
import '../prayer_providers.dart';

class AdhanSettingsScreen extends ConsumerStatefulWidget {
  const AdhanSettingsScreen({super.key});

  @override
  ConsumerState<AdhanSettingsScreen> createState() =>
      _AdhanSettingsScreenState();
}

class _AdhanSettingsScreenState extends ConsumerState<AdhanSettingsScreen> {
  late final dynamic _preferences;
  bool _enabled = false;
  bool _loading = false;
  String? _previewing;
  String _mode = 'notification';
  String _audioKey = 'ali_mulla';

  static const _muadhins = [
    (key: 'ali_mulla', name: 'الشيخ أحمد علي ملا'),
    (key: 'abdul_majid_surehi', name: 'الشيخ عبد المجيد السريحي'),
    (key: 'nasser_al_qatami', name: 'الشيخ ناصر القطامي'),
  ];

  static const _prayers = [
    (key: 'fajr', icon: Icons.wb_twilight_outlined),
    (key: 'dhuhr', icon: Icons.wb_sunny_outlined),
    (key: 'asr', icon: Icons.sunny_snowing),
    (key: 'maghrib', icon: Icons.wb_twilight),
    (key: 'isha', icon: Icons.nights_stay_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _preferences = ref.read(sharedPreferencesProvider);
    _enabled = _preferences.getBool('adhan.enabled') ?? false;
    _mode = _preferences.getString('adhan.mode') ?? 'notification';
    final savedAudioKey = _preferences.getString('adhan.muadhin');
    _audioKey = _muadhins.any((voice) => voice.key == savedAudioKey)
        ? savedAudioKey!
        : 'ali_mulla';
  }

  static const _adhanAudioChannel = MethodChannel('app.tibyan/adhan_audio');

  Future<void> _togglePreview(String name) async {
    try {
      if (_previewing == name) {
        await _adhanAudioChannel.invokeMethod<void>('stop');
        if (mounted) setState(() => _previewing = null);
        return;
      }

      await _adhanAudioChannel.invokeMethod<void>('stop');
      await _adhanAudioChannel.invokeMethod<void>('playBundled', {
        'name': name,
      });
      if (mounted) setState(() => _previewing = name);
    } catch (_) {
      if (!mounted) return;
      setState(() => _previewing = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تشغيل التسجيل الصوتي')),
      );
    }
  }

  Future<void> _setAudioKey(String value) async {
    if (_audioKey == value) return;
    await _preferences.setString('adhan.muadhin', value);
    if (mounted) setState(() => _audioKey = value);
    await _refreshSchedule();
  }

  Future<void> _setEnabled(bool value) async {
    final l = AppLocalizations.of(context);

    if (value) {
      setState(() => _loading = true);
      try {
        final scheduler = ref.read(reminderSchedulerProvider);
        final notificationsAllowed = await scheduler.requestPermission();

        if (!notificationsAllowed) {
          if (mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(l.adhanPermissionDenied)));
          }
          return;
        }

        final exactAllowed = await scheduler.requestExactPermission();
        if (!exactAllowed) {
          if (mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(l.adhanExactPermission)));
          }
          return;
        }

        ref.invalidate(prayerLocationProvider);
        final position = await ref.read(prayerLocationProvider.future);
        await _preferences.setDouble('prayer.lastLatitude', position.latitude);
        await _preferences.setDouble(
          'prayer.lastLongitude',
          position.longitude,
        );

        await _preferences.setBool('adhan.enabled', true);
        if (mounted) setState(() => _enabled = true);
        await _refreshSchedule();
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l.adhanPermissionDenied)));
        }
      } finally {
        if (mounted) setState(() => _loading = false);
      }
    } else {
      await _preferences.setBool('adhan.enabled', false);
      if (mounted) setState(() => _enabled = false);
      await _refreshSchedule();
    }
  }

  Future<void> _setPrayer(String key, bool value) async {
    await _preferences.setBool('adhan.enabled.$key', value);
    await _refreshSchedule();
    if (mounted) setState(() {});
  }

  Future<void> _refreshSchedule() async {
    if (!_enabled) {
      await ref.read(reminderSchedulerProvider).replaceAdhan(const []);
      return;
    }

    final l = AppLocalizations.of(context);
    final service = AdhanScheduleService(
      preferences: _preferences,
      prayerService: ref.read(prayerServiceProvider),
      reminderScheduler: ref.read(reminderSchedulerProvider),
    );

    try {
      await service.refresh(l);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.adhanExactPermission)));
      }
    }
  }

  String _prayerLabel(AppLocalizations l, String key) {
    return switch (key) {
      'fajr' => l.adhanFajr,
      'dhuhr' => l.adhanDhuhr,
      'asr' => l.adhanAsr,
      'maghrib' => l.adhanMaghrib,
      'isha' => l.adhanIsha,
      _ => key,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasLocation = ref.watch(cachedPrayerScheduleProvider) != null;

    return Scaffold(
      appBar: AppBar(title: Text(l.adhanSettingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Card(
            child: SwitchListTile(
              value: _enabled,
              onChanged: _loading ? null : _setEnabled,
              secondary: const Icon(Icons.notifications_active_outlined),
              title: Text(l.adhanEnabled),
              subtitle: _loading
                  ? const LinearProgressIndicator()
                  : Text(l.adhanModeNotification),
            ),
          ),
          const SizedBox(height: 16),
          Text(l.adhanModeTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                RadioGroup<String>(
                  groupValue: _mode,
                  onChanged: (value) async {
                    if (value == null || value == _mode) return;
                    setState(() => _mode = value);
                    await _preferences.setString('adhan.mode', value);
                    await _refreshSchedule();
                  },
                  child: Column(
                    children: [
                      RadioListTile<String>(
                        value: 'notification',
                        title: Text(l.adhanModeNotification),
                        secondary: const Icon(Icons.notifications_outlined),
                      ),
                      const Divider(height: 1),
                      RadioListTile<String>(
                        value: 'full',
                        title: Text(l.adhanModeFull),
                        secondary: const Icon(Icons.volume_up_outlined),
                        subtitle: const Text(
                          'تشغيل الأذان كاملًا عند دخول وقت الصلاة',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(l.adhanVoiceTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: RadioGroup<String>(
              groupValue: _audioKey,
              onChanged: (value) {
                if (value != null) _setAudioKey(value);
              },
              child: Column(
                children: [
                  for (var i = 0; i < _muadhins.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    Builder(
                      builder: (context) {
                        final voice = _muadhins[i];
                        return RadioListTile<String>(
                          value: voice.key,
                          title: Text(voice.name),
                          subtitle: voice.key == 'ali_mulla'
                              ? const Text(
                                  'لبقية الصلوات، مع الاحتفاظ بتسجيل الفجر الحالي',
                                )
                              : null,
                          secondary: IconButton(
                            tooltip: _previewing == voice.key
                                ? 'إيقاف'
                                : 'استماع',
                            icon: Icon(
                              _previewing == voice.key
                                  ? Icons.stop_circle_outlined
                                  : Icons.play_circle_outline,
                            ),
                            onPressed: () => _togglePreview(voice.key),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(l.adhanPrayerSelection, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < _prayers.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  Builder(
                    builder: (context) {
                      final prayer = _prayers[i];
                      return CheckboxListTile(
                        value:
                            _preferences.getBool(
                              'adhan.enabled.${prayer.key}',
                            ) ??
                            true,
                        onChanged: _enabled
                            ? (value) {
                                if (value != null) {
                                  _setPrayer(prayer.key, value);
                                }
                              }
                            : null,
                        secondary: Icon(prayer.icon),
                        title: Text(_prayerLabel(l, prayer.key)),
                        controlAffinity: ListTileControlAffinity.trailing,
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (!hasLocation)
            Card(
              color: colors.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.location_off_outlined, color: colors.secondary),
                    const SizedBox(width: 12),
                    Expanded(child: Text(l.adhanNoLocation)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
