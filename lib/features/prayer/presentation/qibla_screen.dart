import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:true_compass/true_compass.dart';

import '../domain/magnetic_declination.dart';
import '../domain/qibla_math.dart';
import '../prayer_providers.dart';

/// Qibla screen. Drop-in replacement for the previous `QiblaScreen`
/// (same class name, same route), reusing the prayer module's location
/// provider and its WMM2025 `magneticDeclination`.
class QiblaScreen extends ConsumerWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final location = ref.watch(prayerLocationProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? 'القبلة' : 'Qibla'),
        actions: [
          IconButton(
            tooltip: isArabic ? 'طريقة استخدام البوصلة' : 'Compass instructions',
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () => _showQiblaHelp(context, isArabic),
          ),
        ],
      ),
      body: location.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.location_off_outlined, size: 52, color: colors.error),
                const SizedBox(height: 16),
                Text(
                  isArabic
                      ? 'تعذر تحديد موقعك'
                      : 'Could not determine your location',
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  isArabic
                      ? 'يرجى السماح للتطبيق بالوصول إلى الموقع ثم المحاولة مجددًا.'
                      : 'Please allow location access and try again.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => ref.invalidate(prayerLocationProvider),
                  icon: const Icon(Icons.refresh),
                  label: Text(isArabic ? 'إعادة المحاولة' : 'Try again'),
                ),
              ],
            ),
          ),
        ),
        data: (position) => _QiblaCompassView(
          latitude: position.latitude,
          longitude: position.longitude,
          isArabic: isArabic,
        ),
      ),
    );
  }
}

void _showQiblaHelp(BuildContext context, bool isArabic) {
  final theme = Theme.of(context);
  final cs = theme.colorScheme;
  final sections = isArabic
      ? <(IconData, String, String)>[
          (Icons.explore_rounded, 'معرفة اتجاه القبلة', 'يشير السهم إلى اتجاه الكعبة من موقعك. حرّك الهاتف يمينًا أو يسارًا حتى يتغير لون مؤشر القبلة، للدلالة على اصطفافك مع الاتجاه.'),
          (Icons.screen_rotation_alt_rounded, 'تحسين دقة البوصلة', 'أمسك الهاتف بشكل أفقي، وحرّكه في الهواء على شكل رقم 8 إذا ظهرت رسالة انخفاض الدقة.'),
          (Icons.tune_rounded, 'تجنب التشويش المغناطيسي', 'ابتعد عن المعادن والأجهزة الإلكترونية ومكبرات الصوت والحوامل المغناطيسية في السيارة. أزل الأغطية المغناطيسية مثل MagSafe وحلقات الإمساك المغناطيسية؛ فقد تؤثر في قراءة البوصلة.'),
          (Icons.refresh_rounded, 'إذا كان الاتجاه غير دقيق', 'ابتعد عن مصادر التشويش، وعاير البوصلة مجددًا. إذا استمرت المشكلة، أغلق التطبيق وافتحه ثم أعد المحاولة.'),
          (Icons.mosque_rounded, 'عند الاقتراب من الكعبة', 'قد لا تكون قراءة البوصلة عملية أو دقيقة بالقرب الشديد من الكعبة وداخل المسجد الحرام. تحقّق من الاتجاه من خارج المسجد أو اتبع العلامات الموثوقة في المكان.'),
          (Icons.info_outline_rounded, 'تنبيه مهم', 'البوصلة وسيلة مساعدة وقد تتأثر بمستشعرات الجهاز والبيئة المحيطة. المطوّر غير مسؤول عن أخطاء القراءة الناتجة عن هذه العوامل؛ تحقّق من مصدر موثوق آخر عند الشك.'),
        ]
      : <(IconData, String, String)>[
          (Icons.explore_rounded, 'Finding the Qibla', 'The arrow points toward the Kaaba from your location. Turn your phone right or left until the Qibla indicator changes color, showing that you are aligned.'),
          (Icons.screen_rotation_alt_rounded, 'Improving compass accuracy', 'Hold your phone flat. If accuracy is low, move it through a figure-eight pattern in the air.'),
          (Icons.tune_rounded, 'Avoid magnetic interference', 'Stay away from metal objects, electronic devices, speakers, and magnetic car mounts. Remove magnetic cases such as MagSafe cases and magnetic grip rings, as they can affect compass readings.'),
          (Icons.refresh_rounded, 'If the direction seems wrong', 'Move away from sources of interference and recalibrate the compass. If the problem continues, close and reopen the app, then try again.'),
          (Icons.mosque_rounded, 'Near the Kaaba', 'Compass readings may be impractical or less reliable very close to the Kaaba and inside the Grand Mosque. Check the direction from outside the mosque or follow trusted on-site markers.'),
          (Icons.info_outline_rounded, 'Important note', 'The compass is a guide and can be affected by your device sensors and surroundings. The developer is not responsible for inaccurate readings caused by these factors. Verify with another trusted source if in doubt.'),
        ];

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      builder: (context, scrollController) => ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Text(
            isArabic ? 'طريقة استخدام البوصلة' : 'How to use the compass',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: isArabic ? TextAlign.right : TextAlign.left,
          ),
          const SizedBox(height: 8),
          Text(
            isArabic
                ? 'اتبع الإرشادات التالية للحصول على قراءة أفضل لاتجاه القبلة.'
                : 'Follow these tips for a more reliable Qibla direction.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          for (final section in sections) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              minLeadingWidth: 32,
              leading: Icon(section.$1, color: cs.primary, size: 25),
              title: Text(
                section.$2,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  section.$3,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
                ),
              ),
            ),
            const Divider(height: 12),
          ],
        ],
      ),
    ),
  );
}
class _QiblaCompassView extends StatefulWidget {
  const _QiblaCompassView({
    required this.latitude,
    required this.longitude,
    required this.isArabic,
  });

  final double latitude;
  final double longitude;
  final bool isArabic;

  @override
  State<_QiblaCompassView> createState() => _QiblaCompassViewState();
}

class _QiblaCompassViewState extends State<_QiblaCompassView>
    with WidgetsBindingObserver {
  static const double _enterTolerance = 3.0; // degrees
  static const double _exitTolerance = 5.0; // hysteresis, avoids flicker

  // Raw MAGNETIC heading from the plugin on every platform (tilt blending and
  // screen-rotation compensation are done inside it). True north is applied
  // below with the app's own WMM2025 declination, identically on Android+iOS.
  final TrueCompass _compass = TrueCompass(
    options: const CompassOptions(
      updateInterval: Duration(milliseconds: 50),
      smoothing: CompassSmoothing.circularAverage(window: 8),
    ),
  );
  StreamSubscription<CompassHeading>? _sub;

  late double _qibla;
  late double _distanceKm;
  late double _declination;

  bool _checking = true;
  bool _noSensor = false;

  double? _lastHeading;
  double _unwrapped = 0; // continuous angle: the dial never spins the long way
  double _delta = 0; // degrees still to turn, + = right
  bool _aligned = false;
  bool _needsCalibration = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _recompute();
    _init();
  }

  @override
  void didUpdateWidget(covariant _QiblaCompassView old) {
    super.didUpdateWidget(old);
    if (old.latitude != widget.latitude || old.longitude != widget.longitude) {
      setState(_recompute);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sub?.cancel();
    unawaited(_compass.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _listen();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _sub?.cancel();
      _sub = null;
    }
  }

  void _recompute() {
    _qibla = QiblaMath.bearingTo(widget.latitude, widget.longitude);
    _distanceKm = QiblaMath.distanceKm(widget.latitude, widget.longitude);
    _declination =
        magneticDeclination(widget.latitude, widget.longitude, DateTime.now());
    _lastHeading = null;
    _aligned = false;
  }

  Future<void> _init() async {
    final availability = await _compass.checkAvailability();
    if (!mounted) return;
    setState(() {
      _noSensor = availability == CompassAvailability.noSensor ||
          availability == CompassAvailability.unsupported;
      _checking = false;
    });
    if (!_noSensor) _listen();
  }

  void _listen() {
    if (_sub != null || _noSensor) return;
    _sub = _compass.headings.listen(
      _onHeading,
      onError: (Object _) {
        if (mounted) setState(() => _noSensor = true);
      },
    );
  }

  void _onHeading(CompassHeading h) {
    if (!mounted) return;
    final value = QiblaMath.normalize360(h.magneticHeading + _declination);
    final last = _lastHeading;
    _unwrapped =
        last == null ? value : _unwrapped + QiblaMath.signedDelta(last, value);
    _lastHeading = value;

    final delta = QiblaMath.signedDelta(value, _qibla);
    final nowAligned = delta.abs() <= (_aligned ? _exitTolerance : _enterTolerance);
    if (nowAligned && !_aligned) HapticFeedback.mediumImpact();

    setState(() {
      _delta = delta;
      _aligned = nowAligned;
      _needsCalibration = h.needsCalibration;
    });
  }

  String _directionName(double bearing, bool ar) {
    final names = ar
        ? const [
            'الشمال', 'الشمال الشرقي', 'الشرق', 'الجنوب الشرقي',
            'الجنوب', 'الجنوب الغربي', 'الغرب', 'الشمال الغربي',
          ]
        : const [
            'North', 'North East', 'East', 'South East',
            'South', 'South West', 'West', 'North West',
          ];
    return names[((bearing + 22.5) ~/ 45) % 8];
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.isArabic;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    if (_checking) return const Center(child: CircularProgressIndicator());
    if (QiblaMath.isAtKaaba(widget.latitude, widget.longitude)) {
      return Center(
        child: Text(ar ? 'أنت في المسجد الحرام' : 'You are at the Holy Mosque'),
      );
    }

    final accent = _aligned ? Colors.green : cs.primary;
    final String guide;
    if (_noSensor) {
      guide = ar
          ? 'لا يوجد مستشعر بوصلة في هذا الجهاز'
          : 'No compass sensor on this device';
    } else if (_aligned) {
      guide = ar ? 'أنت متجه نحو القبلة' : 'You are facing the qibla';
    } else {
      final d = _delta.abs().round();
      guide = _delta > 0
          ? (ar ? 'أدر الجوال $d° نحو اليمين' : 'Turn $d° to the right')
          : (ar ? 'أدر الجوال $d° نحو اليسار' : 'Turn $d° to the left');
    }

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          guide,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge
              ?.copyWith(color: accent, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 20),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: AspectRatio(
              aspectRatio: 1,
              child: LayoutBuilder(builder: (context, box) {
                final size = box.maxWidth;
                final markerSize = size * 0.13;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedRotation(
                      turns: -_unwrapped / 360.0,
                      duration: const Duration(milliseconds: 80),
                      curve: Curves.linear,
                      child: SizedBox.expand(
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _DialPainter(
                                  qibla: _qibla,
                                  ringColor: cs.outlineVariant,
                                  tickColor: cs.onSurfaceVariant,
                                  textColor: cs.onSurface,
                                  northColor: Colors.red,
                                  qiblaColor: accent,
                                  fillColor: cs.surfaceContainerLow,
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: Transform.rotate(
                                angle: _qibla * math.pi / 180.0,
                                child: Align(
                                  alignment: Alignment.topCenter,
                                  child: Padding(
                                    padding: EdgeInsets.only(top: size * 0.075),
                                    child: Container(
                                      width: markerSize,
                                      height: markerSize,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: accent,
                                      ),
                                      child: Icon(Icons.mosque,
                                          size: markerSize * 0.62,
                                          color: Colors.white),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.topCenter,
                      child: Icon(Icons.arrow_drop_down,
                          size: size * 0.14, color: accent),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          '${_qibla.toStringAsFixed(1)}°',
          textAlign: TextAlign.center,
          style: theme.textTheme.displaySmall
              ?.copyWith(fontWeight: FontWeight.bold, color: cs.primary),
        ),
        const SizedBox(height: 4),
        Text(
          ar ? 'اتجاه القبلة من الشمال' : 'Qibla direction from north',
          textAlign: TextAlign.center,
          style:
              theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Text(
              '${_directionName(_qibla, ar)} · ${_distanceKm.round()} ${ar ? 'كم' : 'km'}',
              style: theme.textTheme.titleSmall?.copyWith(
                color: cs.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        if (_needsCalibration && !_noSensor)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Card(
              color: cs.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(Icons.screen_rotation_alt, color: cs.onErrorContainer),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        ar
                            ? 'دقة البوصلة منخفضة. حرّك الجوال في الهواء على شكل رقم 8 وابتعد عن المعادن والمغناطيس.'
                            : 'Compass accuracy is low. Move the phone in a figure 8 and stay away from metal and magnets.',
                        style: TextStyle(color: cs.onErrorContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 20),
        Text(
          ar
              ? 'لأفضل دقة، أمسك الهاتف بشكل أفقي وأبعده عن المعادن والأجهزة المغناطيسية.'
              : 'For best accuracy, hold your phone flat and away from metal objects and magnetic devices.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: cs.onSurfaceVariant, height: 1.6),
        ),
      ],
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.qibla,
    required this.ringColor,
    required this.tickColor,
    required this.textColor,
    required this.northColor,
    required this.qiblaColor,
    required this.fillColor,
  });

  final double qibla;
  final Color ringColor;
  final Color tickColor;
  final Color textColor;
  final Color northColor;
  final Color qiblaColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2;

    canvas.drawCircle(center, radius - 2, Paint()..color = fillColor);
    canvas.drawCircle(
      center,
      radius - 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = ringColor,
    );

    for (var deg = 0; deg < 360; deg += 5) {
      final major = deg % 30 == 0;
      final len = major ? radius * 0.08 : radius * 0.04;
      final a = deg * math.pi / 180.0;
      final dir = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(
        center + dir * (radius - 6 - len),
        center + dir * (radius - 6),
        Paint()
          ..color = tickColor
          ..strokeWidth = major ? 2.5 : 1.2,
      );
    }

    const labels = <int, String>{0: 'N', 90: 'E', 180: 'S', 270: 'W'};
    labels.forEach((deg, text) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: deg == 0 ? northColor : textColor,
            fontSize: radius * 0.11,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(deg * math.pi / 180.0);
      canvas.translate(-tp.width / 2, -(radius * 0.74) - tp.height / 2);
      tp.paint(canvas, Offset.zero);
      canvas.restore();
    });

    final qa = qibla * math.pi / 180.0;
    final qdir = Offset(math.sin(qa), -math.cos(qa));
    canvas.drawLine(
      center,
      center + qdir * (radius * 0.66),
      Paint()
        ..color = qiblaColor
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(center, 5, Paint()..color = qiblaColor);
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.qibla != qibla ||
      old.ringColor != ringColor ||
      old.tickColor != tickColor ||
      old.textColor != textColor ||
      old.qiblaColor != qiblaColor ||
      old.fillColor != fillColor;
}
