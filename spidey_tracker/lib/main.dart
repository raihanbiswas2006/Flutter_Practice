import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const HeroSignalApp());
}

// =====================================================================
// CONSTANTS / DESIGN SYSTEM
// =====================================================================

class AppColors {
  static const bg = Color(0xFF0A0A0C);
  static const panel = Color(0xFF15151A);
  static const panelBorder = Color(0xFF2A2A30);
  static const crimson = Color(0xFFE0263F);
  static const crimsonGlow = Color(0xFFFF3B54);
  static const textPrimary = Color(0xFFF2F2F3);
  static const textSecondary = Color(0xFF8C8C93);
  static const success = Color(0xFF3DDC84);
  static const warning = Color(0xFFFFB020);
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.crimson,
      brightness: Brightness.dark,
    ),
    fontFamily: 'monospace',
  );
}

// =====================================================================
// ENUMS
// =====================================================================

enum ScanState { idle, scanning, detected, locked, lost }

enum ThreatLevel { low, medium, high, critical }

enum SignalClass { normal, unknown, space }

// =====================================================================
// MODELS
// =====================================================================

class TrackingTarget {
  final String id;
  double latitude;
  double longitude;
  double altitude; // meters
  double speed; // km/h
  double signalStrength; // 0-100
  double bearing; // degrees 0-360
  double distance; // km
  ThreatLevel threatLevel;
  SignalClass signalClass;
  DateTime lastDetected;

  TrackingTarget({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.altitude,
    required this.speed,
    required this.signalStrength,
    required this.bearing,
    required this.distance,
    required this.threatLevel,
    required this.signalClass,
    required this.lastDetected,
  });
}

class AppSettings {
  bool soundOn = true;
  bool hapticsOn = true;
  bool hudGlowOn = true;
  bool animationsOn = true;
  bool reducedMotion = false;
  double simulationSpeed = 1.0; // 0.5x - 2.0x
}

// =====================================================================
// SIMULATION ENGINE
// =====================================================================

class TrackerEngine extends ChangeNotifier {
  ScanState scanState = ScanState.idle;
  TrackingTarget? target;
  final AppSettings settings = AppSettings();
  final Random _rng = Random();

  Timer? _sequenceTimer;
  Timer? _tickTimer;

  bool debugUnlocked = false;
  int _titleTapCount = 0;
  DateTime? _lockedSince;
  bool _rareEventFiredThisLock = false;

  String statusMessage = 'SYSTEM READY';

  static const double _baseLat = 40.7128;
  static const double _baseLng = -73.9060;

  int _scaled(int ms) =>
      (ms / settings.simulationSpeed).round().clamp(200, 20000);

  void _feedback({bool warning = false}) {
    if (settings.hapticsOn) {
      warning ? HapticFeedback.heavyImpact() : HapticFeedback.mediumImpact();
    }
    if (settings.soundOn) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  /// Returns true the exact moment diagnostics gets unlocked (easter egg A).
  bool tapTitle() {
    _titleTapCount++;
    if (_titleTapCount >= 7 && !debugUnlocked) {
      debugUnlocked = true;
      _titleTapCount = 0;
      notifyListeners();
      return true;
    }
    return false;
  }

  void startScan() {
    if (scanState == ScanState.scanning) return;
    _sequenceTimer?.cancel();
    scanState = ScanState.scanning;
    target = null;
    statusMessage = 'SEARCHING SIGNAL';
    notifyListeners();
    _startTicking();

    final searchDelay = _scaled(1600 + _rng.nextInt(1600));
    _sequenceTimer =
        Timer(Duration(milliseconds: searchDelay), _onSignalDetected);
  }

  void _onSignalDetected() {
    if (scanState != ScanState.scanning) return;
    scanState = ScanState.detected;
    statusMessage = 'SIGNAL DETECTED';
    target = _spawnTarget(SignalClass.normal);
    _feedback();
    notifyListeners();

    final lockDelay = _scaled(1200 + _rng.nextInt(1000));
    _sequenceTimer = Timer(Duration(milliseconds: lockDelay), _onTargetLock);
  }

  void _onTargetLock() {
    if (scanState != ScanState.detected) return;
    scanState = ScanState.locked;
    statusMessage = 'TARGET LOCKED';
    _lockedSince = DateTime.now();
    _rareEventFiredThisLock = false;
    _feedback();
    notifyListeners();
  }

  TrackingTarget _spawnTarget(SignalClass cls) {
    final distanceKm = 0.4 + _rng.nextDouble() * 6.5;
    final bearing = _rng.nextDouble() * 360;
    final rad = bearing * pi / 180;
    return TrackingTarget(
      id: 'HS-${100 + _rng.nextInt(900)}',
      latitude: _baseLat + (distanceKm / 111) * cos(rad),
      longitude: _baseLng + (distanceKm / 111) * sin(rad),
      altitude: cls == SignalClass.space
          ? 380000 + _rng.nextInt(9000).toDouble()
          : 20 + _rng.nextInt(180).toDouble(),
      speed: cls == SignalClass.space ? 27000 : 5 + _rng.nextInt(60).toDouble(),
      signalStrength: 55 + _rng.nextInt(40).toDouble(),
      bearing: bearing,
      distance: distanceKm,
      threatLevel:
          ThreatLevel.values[_rng.nextInt(ThreatLevel.values.length)],
      signalClass: cls,
      lastDetected: DateTime.now(),
    );
  }

  void _startTicking() {
    _tickTimer?.cancel();
    _tickTimer =
        Timer.periodic(Duration(milliseconds: _scaled(900)), (_) => _tick());
  }

  void _tick() {
    final t = target;
    if (t == null) return;

    t.signalStrength =
        (t.signalStrength + (_rng.nextDouble() * 10 - 5)).clamp(15, 100);

    if (scanState == ScanState.locked || scanState == ScanState.detected) {
      final headingRad = _rng.nextDouble() * 2 * pi;
      final stepKm = (t.speed / 3600) * (_scaled(900) / 1000) * 40;
      t.latitude += (stepKm / 111) * cos(headingRad) * 0.02;
      t.longitude += (stepKm / 111) * sin(headingRad) * 0.02;
      t.bearing = (t.bearing + (_rng.nextDouble() * 20 - 10)) % 360;
      if (t.bearing < 0) t.bearing += 360;
      t.distance = (t.distance + (_rng.nextDouble() * 0.3 - 0.15)).clamp(0.1, 12);
      t.lastDetected = DateTime.now();
    }

    if (scanState == ScanState.locked &&
        _lockedSince != null &&
        !_rareEventFiredThisLock) {
      final lockedSeconds = DateTime.now().difference(_lockedSince!).inSeconds;
      if (lockedSeconds > 40 && _rng.nextDouble() < 0.08) {
        _rareEventFiredThisLock = true;
        statusMessage = 'UNUSUAL PATTERN NOTED';
      }
    }

    if (scanState == ScanState.locked &&
        t.signalStrength < 20 &&
        _rng.nextDouble() < 0.15) {
      scanState = ScanState.lost;
      statusMessage = 'SIGNAL LOST';
      _feedback(warning: true);
      _tickTimer?.cancel();
    }

    notifyListeners();
  }

  void forceTarget() {
    _sequenceTimer?.cancel();
    scanState = ScanState.locked;
    target = _spawnTarget(SignalClass.normal);
    statusMessage = 'TARGET LOCKED';
    _lockedSince = DateTime.now();
    _rareEventFiredThisLock = false;
    _startTicking();
    _feedback();
    notifyListeners();
  }

  void triggerSignalLost() {
    scanState = ScanState.lost;
    statusMessage = 'SIGNAL LOST';
    _tickTimer?.cancel();
    _sequenceTimer?.cancel();
    _feedback(warning: true);
    notifyListeners();
  }

  void triggerUnknownSignal() {
    _sequenceTimer?.cancel();
    scanState = ScanState.locked;
    target = _spawnTarget(SignalClass.unknown);
    statusMessage = 'ANOMALOUS SIGNAL';
    _lockedSince = DateTime.now();
    _rareEventFiredThisLock = false;
    _startTicking();
    _feedback(warning: true);
    notifyListeners();
  }

  void triggerSpaceSignal() {
    _sequenceTimer?.cancel();
    scanState = ScanState.locked;
    target = _spawnTarget(SignalClass.space);
    statusMessage = 'OFF-WORLD SIGNAL';
    _lockedSince = DateTime.now();
    _rareEventFiredThisLock = false;
    _startTicking();
    _feedback();
    notifyListeners();
  }

  void randomTarget() {
    final classes = SignalClass.values;
    final cls = classes[_rng.nextInt(classes.length)];
    _sequenceTimer?.cancel();
    scanState = ScanState.locked;
    target = _spawnTarget(cls);
    statusMessage = 'TARGET LOCKED';
    _lockedSince = DateTime.now();
    _rareEventFiredThisLock = false;
    _startTicking();
    _feedback();
    notifyListeners();
  }

  void resetSimulation() {
    _sequenceTimer?.cancel();
    _tickTimer?.cancel();
    scanState = ScanState.idle;
    target = null;
    statusMessage = 'SYSTEM READY';
    notifyListeners();
  }

  @override
  void dispose() {
    _sequenceTimer?.cancel();
    _tickTimer?.cancel();
    super.dispose();
  }
}

// =====================================================================
// GLOBAL HUD WIDGETS
// =====================================================================

class HudPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final bool glow;

  const HudPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.glow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.panel,
        border: Border.all(color: AppColors.panelBorder),
        borderRadius: BorderRadius.circular(4),
        boxShadow: glow
            ? [
                BoxShadow(
                  color: AppColors.crimson.withValues(alpha: 0.25),
                  blurRadius: 18,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: child,
    );
  }
}

class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 3, height: 12, color: AppColors.crimson),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            letterSpacing: 2,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class SignalMeter extends StatelessWidget {
  final double value; // 0-100
  const SignalMeter({super.key, required this.value});

  String get _label {
    if (value <= 20) return 'LOST';
    if (value <= 45) return 'WEAK';
    if (value <= 70) return 'STABLE';
    if (value <= 90) return 'STRONG';
    return 'LOCKED';
  }

  @override
  Widget build(BuildContext context) {
    const segments = 10;
    final filled = (value / 100 * segments).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('SIGNAL',
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    letterSpacing: 1.5)),
            Text('${value.round()}%  $_label',
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: List.generate(segments, (i) {
            final on = i < filled;
            return Expanded(
              child: Container(
                margin: const EdgeInsets.only(right: 3),
                height: 8,
                color: on ? AppColors.crimson : AppColors.panelBorder,
              ),
            );
          }),
        ),
      ],
    );
  }
}

class ThreatBadge extends StatelessWidget {
  final ThreatLevel level;
  const ThreatBadge({super.key, required this.level});

  Color get _color {
    switch (level) {
      case ThreatLevel.low:
        return AppColors.success;
      case ThreatLevel.medium:
        return AppColors.warning;
      case ThreatLevel.high:
        return AppColors.crimsonGlow;
      case ThreatLevel.critical:
        return AppColors.crimson;
    }
  }

  String get _label {
    switch (level) {
      case ThreatLevel.low:
        return 'LOW';
      case ThreatLevel.medium:
        return 'MEDIUM';
      case ThreatLevel.high:
        return 'HIGH';
      case ThreatLevel.critical:
        return 'CRITICAL';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: _color),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(_label,
              style: TextStyle(
                  color: _color,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1)),
        ],
      ),
    );
  }
}

class TacticalButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool primary;

  const TacticalButton({
    super.key,
    required this.label,
    this.onPressed,
    this.primary = true,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Material(
      color: primary
          ? (enabled ? AppColors.crimson : AppColors.crimson.withValues(alpha: 0.4))
          : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(2),
        side: BorderSide(
            color: primary ? AppColors.crimson : AppColors.panelBorder),
      ),
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: primary ? Colors.white : AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// CUSTOM PAINTERS
// =====================================================================

class GridPainter extends CustomPainter {
  final Color lineColor;
  GridPainter({this.lineColor = const Color(0x14FFFFFF)});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1;
    const step = 28.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RadarPainter extends CustomPainter {
  final double sweepAngle;
  final TrackingTarget? target;
  final ScanState scanState;

  RadarPainter({
    required this.sweepAngle,
    required this.target,
    required this.scanState,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2;

    final ringPaint = Paint()
      ..color = AppColors.panelBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (int i = 1; i <= 4; i++) {
      canvas.drawCircle(center, radius * i / 4, ringPaint);
    }

    final linePaint = Paint()
      ..color = AppColors.panelBorder
      ..strokeWidth = 1;
    canvas.drawLine(Offset(center.dx - radius, center.dy),
        Offset(center.dx + radius, center.dy), linePaint);
    canvas.drawLine(Offset(center.dx, center.dy - radius),
        Offset(center.dx, center.dy + radius), linePaint);

    if (scanState == ScanState.scanning ||
        scanState == ScanState.detected ||
        scanState == ScanState.locked) {
      final sweepPaint = Paint()
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: pi / 2,
          colors: [
            AppColors.crimson.withValues(alpha: 0.35),
            AppColors.crimson.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(sweepAngle);
      canvas.translate(-center.dx, -center.dy);
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), 0,
          pi / 2, true, sweepPaint);
      canvas.restore();
    }

    if (target != null &&
        scanState != ScanState.idle &&
        scanState != ScanState.scanning) {
      final t = target!;
      final rad = (t.bearing - 90) * pi / 180;
      final distFactor = (t.distance / 12).clamp(0.1, 0.95);
      final blipOffset = Offset(
        center.dx + cos(rad) * radius * distFactor,
        center.dy + sin(rad) * radius * distFactor,
      );

      final blipColor = scanState == ScanState.locked
          ? AppColors.crimsonGlow
          : AppColors.warning;

      final glowPaint = Paint()
        ..color = blipColor.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(blipOffset, 10, glowPaint);

      final dotPaint = Paint()..color = blipColor;
      canvas.drawCircle(blipOffset, 4, dotPaint);

      if (scanState == ScanState.locked) {
        final bracketPaint = Paint()
          ..color = blipColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;
        final rect = Rect.fromCenter(center: blipOffset, width: 20, height: 20);
        _drawCornerBrackets(canvas, rect, bracketPaint);
      }
    }

    final centerDotPaint = Paint()..color = AppColors.textSecondary;
    canvas.drawCircle(center, 2, centerDotPaint);
  }

  void _drawCornerBrackets(Canvas canvas, Rect rect, Paint paint) {
    const len = 5.0;
    canvas.drawLine(rect.topLeft, rect.topLeft + const Offset(len, 0), paint);
    canvas.drawLine(rect.topLeft, rect.topLeft + const Offset(0, len), paint);
    canvas.drawLine(rect.topRight, rect.topRight + const Offset(-len, 0), paint);
    canvas.drawLine(rect.topRight, rect.topRight + const Offset(0, len), paint);
    canvas.drawLine(rect.bottomLeft, rect.bottomLeft + const Offset(len, 0), paint);
    canvas.drawLine(rect.bottomLeft, rect.bottomLeft + const Offset(0, -len), paint);
    canvas.drawLine(rect.bottomRight, rect.bottomRight + const Offset(-len, 0), paint);
    canvas.drawLine(rect.bottomRight, rect.bottomRight + const Offset(0, -len), paint);
  }

  @override
  bool shouldRepaint(covariant RadarPainter oldDelegate) {
    return oldDelegate.sweepAngle != sweepAngle ||
        oldDelegate.target != target ||
        oldDelegate.scanState != scanState;
  }
}

class TacticalMapPainter extends CustomPainter {
  final List<Offset> trail;
  final TrackingTarget? target;
  TacticalMapPainter({required this.trail, required this.target});

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = AppColors.panel;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1;
    const blocks = 8;
    for (int i = 1; i < blocks; i++) {
      final x = size.width * i / blocks;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
      final y = size.height * i / blocks;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (trail.length > 1) {
      final trailPaint = Paint()
        ..color = AppColors.crimson.withValues(alpha: 0.5)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      final path = Path();
      for (int i = 0; i < trail.length; i++) {
        final p = Offset(trail[i].dx * size.width, trail[i].dy * size.height);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      canvas.drawPath(path, trailPaint);
    }

    if (trail.isNotEmpty) {
      final last =
          Offset(trail.last.dx * size.width, trail.last.dy * size.height);

      final scanPaint = Paint()
        ..color = AppColors.crimson.withValues(alpha: 0.12)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(last, 34, scanPaint);

      final glowPaint = Paint()
        ..color = AppColors.crimsonGlow.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(last, 8, glowPaint);

      final dotPaint = Paint()..color = AppColors.crimsonGlow;
      canvas.drawCircle(last, 4, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant TacticalMapPainter oldDelegate) => true;
}

class CompassPainter extends CustomPainter {
  final double bearing;
  CompassPainter({required this.bearing});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final ringPaint = Paint()
      ..color = AppColors.panelBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius - 4, ringPaint);

    final tickPaint = Paint()
      ..color = AppColors.panelBorder
      ..strokeWidth = 1;
    for (int i = 0; i < 36; i++) {
      final angle = i * 10 * pi / 180;
      final major = i % 9 == 0;
      final outer = Offset(center.dx + cos(angle) * (radius - 4),
          center.dy + sin(angle) * (radius - 4));
      final inner = Offset(
          center.dx + cos(angle) * (radius - (major ? 16 : 10)),
          center.dy + sin(angle) * (radius - (major ? 16 : 10)));
      canvas.drawLine(outer, inner, tickPaint);
    }

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate((bearing - 90) * pi / 180);
    final needlePaint = Paint()..color = AppColors.crimsonGlow;
    final path = Path()
      ..moveTo(radius - 20, 0)
      ..lineTo(radius - 40, -10)
      ..lineTo(radius - 40, 10)
      ..close();
    canvas.drawPath(path, needlePaint);
    canvas.restore();

    final centerPaint = Paint()..color = AppColors.textPrimary;
    canvas.drawCircle(center, 4, centerPaint);
  }

  @override
  bool shouldRepaint(covariant CompassPainter oldDelegate) =>
      oldDelegate.bearing != bearing;
}

// =====================================================================
// BOOT SCREEN
// =====================================================================

class BootScreen extends StatefulWidget {
  final TrackerEngine engine;
  const BootScreen({super.key, required this.engine});

  @override
  State<BootScreen> createState() => _BootScreenState();
}

class _BootScreenState extends State<BootScreen>
    with SingleTickerProviderStateMixin {
  static const _messages = [
    'INITIALIZING SENSOR ARRAY...',
    'CALIBRATING SIGNAL MATRIX...',
    'SYNCING TRACKER CORE...',
    'SEARCHING LOCAL FREQUENCIES...',
    'ANALYZING SIGNAL PATTERNS...',
    'SYSTEM ONLINE',
  ];

  late final AnimationController _glowController;
  int _visibleLines = 0;
  Timer? _lineTimer;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _lineTimer = Timer.periodic(const Duration(milliseconds: 420), (timer) {
      if (!mounted) return;
      setState(() => _visibleLines++);
      if (_visibleLines >= _messages.length) {
        timer.cancel();
        Timer(const Duration(milliseconds: 500), () {
          if (mounted) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                  builder: (_) => HomeShell(engine: widget.engine)),
            );
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _glowController.dispose();
    _lineTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: GridPainter())),
          AnimatedBuilder(
            animation: _glowController,
            builder: (context, _) {
              final reduced = widget.engine.settings.reducedMotion;
              final glowValue = reduced ? 0.5 : _glowController.value;
              return Center(
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.crimson
                            .withValues(alpha: 0.15 + glowValue * 0.2),
                        blurRadius: 40 + glowValue * 20,
                        spreadRadius: 4,
                      ),
                    ],
                    border:
                        Border.all(color: AppColors.crimson.withValues(alpha: 0.6), width: 1.5),
                  ),
                  child: const Center(
                    child: Text(
                      'HS',
                      style: TextStyle(
                        color: AppColors.crimsonGlow,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 60,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children:
                  List.generate(_visibleLines.clamp(0, _messages.length), (i) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    _messages[i],
                    style: TextStyle(
                      color: i == _messages.length - 1
                          ? AppColors.crimsonGlow
                          : AppColors.textSecondary,
                      fontSize: 11,
                      letterSpacing: 1,
                      fontFamily: 'monospace',
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// ROOT APP + HOME SHELL
// =====================================================================

class HeroSignalApp extends StatefulWidget {
  const HeroSignalApp({super.key});

  @override
  State<HeroSignalApp> createState() => _HeroSignalAppState();
}

class _HeroSignalAppState extends State<HeroSignalApp> {
  late final TrackerEngine _engine;

  @override
  void initState() {
    super.initState();
    _engine = TrackerEngine();
  }

  @override
  void dispose() {
    _engine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hero Signal',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: BootScreen(engine: _engine),
    );
  }
}

class HomeShell extends StatefulWidget {
  final TrackerEngine engine;
  const HomeShell({super.key, required this.engine});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.engine,
      builder: (context, _) {
        final screens = [
          DashboardScreen(engine: widget.engine),
          TacticalMapScreen(engine: widget.engine),
          ProximitySenseScreen(engine: widget.engine),
          SettingsScreen(engine: widget.engine),
        ];
        return Scaffold(
          backgroundColor: AppColors.bg,
          body: IndexedStack(index: _index, children: screens),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: AppColors.panel,
              border: Border(top: BorderSide(color: AppColors.panelBorder)),
            ),
            child: SafeArea(
              child: SizedBox(
                height: 60,
                child: Row(
                  children: [
                    _navItem(Icons.radar, 'RADAR', 0),
                    _navItem(Icons.map_outlined, 'MAP', 1),
                    _navItem(Icons.explore_outlined, 'SENSE', 2),
                    _navItem(Icons.tune, 'SETTINGS', 3),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _navItem(IconData icon, String label, int index) {
    final selected = _index == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _index = index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 20,
                color: selected ? AppColors.crimson : AppColors.textSecondary),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 9,
                    letterSpacing: 1,
                    color: selected
                        ? AppColors.crimson
                        : AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// RADAR WIDGET (owns its own AnimationController)
// =====================================================================

class RadarWidget extends StatefulWidget {
  final TrackerEngine engine;
  const RadarWidget({super.key, required this.engine});

  @override
  State<RadarWidget> createState() => _RadarWidgetState();
}

class _RadarWidgetState extends State<RadarWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_controller, widget.engine]),
      builder: (context, _) {
        final animate = widget.engine.settings.animationsOn &&
            !widget.engine.settings.reducedMotion;
        if (animate) {
          if (!_controller.isAnimating) _controller.repeat();
        } else {
          if (_controller.isAnimating) _controller.stop();
        }
        final angle = animate ? _controller.value * 2 * pi : 0.0;
        return AspectRatio(
          aspectRatio: 1,
          child: CustomPaint(
            painter: RadarPainter(
              sweepAngle: angle,
              target: widget.engine.target,
              scanState: widget.engine.scanState,
            ),
          ),
        );
      },
    );
  }
}

// =====================================================================
// DASHBOARD SCREEN
// =====================================================================

class DashboardScreen extends StatelessWidget {
  final TrackerEngine engine;
  const DashboardScreen({super.key, required this.engine});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        final target = engine.target;
        return Container(
          color: AppColors.bg,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {
                      final unlocked = engine.tapTitle();
                      if (unlocked) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('CLASSIFIED INTERFACE UNLOCKED'),
                            backgroundColor: AppColors.panel,
                          ),
                        );
                      }
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'HERO SIGNAL',
                          style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 3),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                  color: AppColors.success,
                                  shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 6),
                            const Text('SYSTEM OK',
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11,
                                    letterSpacing: 1)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  HudPanel(
                    glow: engine.settings.hudGlowOn &&
                        engine.scanState == ScanState.locked,
                    child: Column(
                      children: [
                        RadarWidget(engine: engine),
                        const SizedBox(height: 16),
                        Text(
                          engine.statusMessage,
                          style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  HudPanel(child: SignalMeter(value: target?.signalStrength ?? 0)),
                  const SizedBox(height: 16),
                  if (target != null)
                    HudPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(target.id,
                                  style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14)),
                              ThreatBadge(level: target.threatLevel),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _coordRow('LAT', target.latitude.toStringAsFixed(4)),
                          _coordRow('LNG', target.longitude.toStringAsFixed(4)),
                          _coordRow('ALT', '${target.altitude.round()} M'),
                          const SizedBox(height: 12),
                          if (engine.scanState == ScanState.locked)
                            SizedBox(
                              width: double.infinity,
                              child: TacticalButton(
                                label: 'VIEW TARGET DETAILS',
                                primary: false,
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          TargetDetailsScreen(engine: engine),
                                    ),
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: TacticalButton(
                      label: engine.scanState == ScanState.scanning
                          ? 'SCANNING...'
                          : 'START SCAN',
                      onPressed: engine.scanState == ScanState.scanning
                          ? null
                          : () {
                              if (engine.settings.hapticsOn) {
                                HapticFeedback.mediumImpact();
                              }
                              if (engine.settings.soundOn) {
                                SystemSound.play(SystemSoundType.click);
                              }
                              engine.startScan();
                            },
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _coordRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  letterSpacing: 1)),
          Text(value,
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// =====================================================================
// TARGET DETAILS SCREEN
// =====================================================================

class TargetDetailsScreen extends StatelessWidget {
  final TrackerEngine engine;
  const TargetDetailsScreen({super.key, required this.engine});

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 5) return 'JUST NOW';
    return '${diff.inSeconds}S AGO';
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  letterSpacing: 1)),
          Text(value,
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        final t = engine.target;
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.bg,
            elevation: 0,
            title: const Text('TARGET DETAILS',
                style: TextStyle(letterSpacing: 2, fontSize: 14)),
          ),
          body: t == null
              ? const Center(
                  child: Text('NO TARGET DATA',
                      style: TextStyle(color: AppColors.textSecondary)))
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HudPanel(
                          glow: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(t.id,
                                      style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold)),
                                  ThreatBadge(level: t.threatLevel),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                t.signalClass == SignalClass.unknown
                                    ? 'CLASSIFICATION: UNIDENTIFIED'
                                    : t.signalClass == SignalClass.space
                                        ? 'CLASSIFICATION: OFF-WORLD'
                                        : 'CLASSIFICATION: STANDARD',
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11,
                                    letterSpacing: 1),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        HudPanel(child: SignalMeter(value: t.signalStrength)),
                        const SizedBox(height: 16),
                        Expanded(
                          child: HudPanel(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _row('STATUS',
                                      engine.scanState.name.toUpperCase()),
                                  _row('DISTANCE',
                                      '${t.distance.toStringAsFixed(1)} KM'),
                                  _row('BEARING', '${t.bearing.round()}°'),
                                  _row('ALTITUDE', '${t.altitude.round()} M'),
                                  _row('SPEED', '${t.speed.round()} KM/H'),
                                  _row('LATITUDE',
                                      t.latitude.toStringAsFixed(5)),
                                  _row('LONGITUDE',
                                      t.longitude.toStringAsFixed(5)),
                                  _row('LAST DETECTED',
                                      _timeAgo(t.lastDetected)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}

// =====================================================================
// TACTICAL MAP SCREEN
// =====================================================================

class TacticalMapScreen extends StatefulWidget {
  final TrackerEngine engine;
  const TacticalMapScreen({super.key, required this.engine});

  @override
  State<TacticalMapScreen> createState() => _TacticalMapScreenState();
}

class _TacticalMapScreenState extends State<TacticalMapScreen> {
  final List<Offset> _trail = [];

  @override
  void initState() {
    super.initState();
    widget.engine.addListener(_onEngineUpdate);
  }

  @override
  void dispose() {
    widget.engine.removeListener(_onEngineUpdate);
    super.dispose();
  }

  void _onEngineUpdate() {
    final t = widget.engine.target;
    if (t == null) {
      if (_trail.isNotEmpty && mounted) setState(_trail.clear);
      return;
    }
    if (!mounted) return;
    final pos = _normalize(t);
    setState(() {
      _trail.add(pos);
      if (_trail.length > 40) _trail.removeAt(0);
    });
  }

  Offset _normalize(TrackingTarget t) {
    const originLat = 40.7128;
    const originLng = -73.9060;
    final dx = ((t.longitude - originLng) * 800).clamp(-0.9, 0.9);
    final dy = ((t.latitude - originLat) * 800).clamp(-0.9, 0.9);
    return Offset(0.5 + dx / 2, 0.5 - dy / 2);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('TACTICAL MAP'),
              const SizedBox(height: 12),
              Expanded(
                child: HudPanel(
                  padding: EdgeInsets.zero,
                  child: ClipRect(
                    child: CustomPaint(
                      painter: TacticalMapPainter(
                          trail: _trail, target: widget.engine.target),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (widget.engine.target != null)
                _MapInfoRow(target: widget.engine.target!),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapInfoRow extends StatelessWidget {
  final TrackingTarget target;
  const _MapInfoRow({required this.target});

  Widget _stat(String label, String value) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 10,
                letterSpacing: 1)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.bold)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return HudPanel(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _stat('DIST', '${target.distance.toStringAsFixed(1)} KM'),
          _stat('BEARING', '${target.bearing.round()}°'),
          _stat('SPEED', '${target.speed.round()} KM/H'),
        ],
      ),
    );
  }
}

// =====================================================================
// PROXIMITY SENSE SCREEN
// =====================================================================

class ProximitySenseScreen extends StatelessWidget {
  final TrackerEngine engine;
  const ProximitySenseScreen({super.key, required this.engine});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        final target = engine.target;
        return Container(
          color: AppColors.bg,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Align(
                      alignment: Alignment.centerLeft,
                      child: SectionLabel('PROXIMITY SENSE')),
                  const SizedBox(height: 40),
                  Expanded(
                    child: Center(
                      child: target == null
                          ? const Text('NO ACTIVE TARGET',
                              style: TextStyle(
                                  color: AppColors.textSecondary,
                                  letterSpacing: 2))
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 220,
                                  height: 220,
                                  child: CustomPaint(
                                    painter:
                                        CompassPainter(bearing: target.bearing),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Text('${target.bearing.round()}°',
                                    style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                const Text('TARGET BEARING',
                                    style: TextStyle(
                                        color: AppColors.textSecondary,
                                        letterSpacing: 2,
                                        fontSize: 12)),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// =====================================================================
// SETTINGS SCREEN
// =====================================================================

class SettingsScreen extends StatelessWidget {
  final TrackerEngine engine;
  const SettingsScreen({super.key, required this.engine});

  Widget _divider() => Container(
      height: 1,
      color: AppColors.panelBorder,
      margin: const EdgeInsets.symmetric(vertical: 4));

  Widget _switchRow(String label, bool value, ValueChanged<bool> onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                letterSpacing: 1)),
        Switch(
            value: value, onChanged: onChanged, activeThumbColor: AppColors.crimson),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  letterSpacing: 1)),
          Text(value,
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        final s = engine.settings;
        return Container(
          color: AppColors.bg,
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SectionLabel('SETTINGS'),
                const SizedBox(height: 16),
                HudPanel(
                  child: Column(
                    children: [
                      _switchRow('SOUND', s.soundOn, (v) {
                        s.soundOn = v;
                        engine.notifyListeners();
                      }),
                      _divider(),
                      _switchRow('HAPTICS', s.hapticsOn, (v) {
                        s.hapticsOn = v;
                        engine.notifyListeners();
                      }),
                      _divider(),
                      _switchRow('HUD GLOW', s.hudGlowOn, (v) {
                        s.hudGlowOn = v;
                        engine.notifyListeners();
                      }),
                      _divider(),
                      _switchRow('ANIMATIONS', s.animationsOn, (v) {
                        s.animationsOn = v;
                        engine.notifyListeners();
                      }),
                      _divider(),
                      _switchRow('REDUCED MOTION', s.reducedMotion, (v) {
                        s.reducedMotion = v;
                        engine.notifyListeners();
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                HudPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('SIMULATION SPEED',
                          style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                              letterSpacing: 1)),
                      Slider(
                        value: s.simulationSpeed,
                        min: 0.5,
                        max: 2.0,
                        divisions: 6,
                        activeColor: AppColors.crimson,
                        inactiveColor: AppColors.panelBorder,
                        label: '${s.simulationSpeed.toStringAsFixed(1)}x',
                        onChanged: (v) {
                          s.simulationSpeed = v;
                          engine.notifyListeners();
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: TacticalButton(
                    label: 'RESET SIMULATION',
                    primary: false,
                    onPressed: engine.resetSimulation,
                  ),
                ),
                const SizedBox(height: 24),
                const SectionLabel('SYSTEM'),
                const SizedBox(height: 12),
                HudPanel(
                  child: Column(
                    children: [
                      _infoRow('VERSION', '1.0.0'),
                      _divider(),
                      _infoRow('DIAGNOSTICS',
                          engine.debugUnlocked ? 'UNLOCKED' : 'LOCKED'),
                    ],
                  ),
                ),
                if (engine.debugUnlocked) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: TacticalButton(
                      label: 'OPEN DIAGNOSTICS',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => DebugPanel(engine: engine)),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                const Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'TAP SYSTEM TITLE 7x ON DASHBOARD TO UNLOCK DIAGNOSTICS',
                      style:
                          TextStyle(color: AppColors.textSecondary, fontSize: 10),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// =====================================================================
// DEBUG / DIAGNOSTICS PANEL
// =====================================================================

class DebugPanel extends StatelessWidget {
  final TrackerEngine engine;
  const DebugPanel({super.key, required this.engine});

  Widget _btn(String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        width: double.infinity,
        child: TacticalButton(label: label, primary: false, onPressed: onTap),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        title: const Text('DIAGNOSTICS',
            style: TextStyle(letterSpacing: 2, fontSize: 14)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SectionLabel('SIMULATION CONTROL'),
            const SizedBox(height: 12),
            _btn('START SIGNAL', engine.startScan),
            _btn('FORCE TARGET', engine.forceTarget),
            _btn('SIGNAL LOST', engine.triggerSignalLost),
            _btn('UNKNOWN SIGNAL', engine.triggerUnknownSignal),
            _btn('SPACE SIGNAL', engine.triggerSpaceSignal),
            _btn('RANDOM TARGET', engine.randomTarget),
            _btn('RESET', engine.resetSimulation),
          ],
        ),
      ),
    );
  }
}
