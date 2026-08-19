import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const AvengersFinderApp());
}

// =====================================================================
// DESIGN SYSTEM
// =====================================================================

class AppColors {
  static const bg = Color(0xFF07070A);
  static const bgAlt = Color(0xFF0C0C10);
  static const panel = Color(0xFF141418);
  static const panelAlt = Color(0xFF1B1B21);
  static const panelBorder = Color(0xFF2A2A32);
  static const divider = Color(0xFF232329);

  static const crimson = Color(0xFFE0263F);
  static const crimsonGlow = Color(0xFFFF4D63);
  static const gold = Color(0xFFD8A94A);
  static const goldGlow = Color(0xFFF2C868);
  static const tacticalBlue = Color(0xFF3E8BE0);
  static const blueGlow = Color(0xFF6BB2FF);
  static const coolWhite = Color(0xFFEDEEF2);

  static const textPrimary = Color(0xFFF2F2F4);
  static const textSecondary = Color(0xFF8D8D96);
  static const textFaint = Color(0xFF54545C);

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
    splashFactory: NoSplash.splashFactory,
  );
}

TextStyle labelStyle({
  Color color = AppColors.textSecondary,
  double size = 11,
  double spacing = 2,
  FontWeight weight = FontWeight.w600,
}) =>
    TextStyle(
      color: color,
      fontSize: size,
      letterSpacing: spacing,
      fontWeight: weight,
    );

// =====================================================================
// ENUMS
// =====================================================================

enum SignalStatus { active, weak, dormant }

enum SightingStatus { confirmed, rumored, unverified, event }

enum EventType {
  appearance,
  mission,
  emergency,
  training,
  anomaly,
  cityLevel,
  global
}

enum EventStatus { active, monitoring, resolved }

enum ThreatLevel { low, medium, high, critical }

enum MessagePriority { normal, high, classified }

enum MapMode { global, regional }

enum MarkerKind { hero, confirmed, rumored, event, anomaly }

extension ThreatX on ThreatLevel {
  String get label => switch (this) {
        ThreatLevel.low => 'LOW',
        ThreatLevel.medium => 'MEDIUM',
        ThreatLevel.high => 'HIGH',
        ThreatLevel.critical => 'CRITICAL',
      };
  Color get color => switch (this) {
        ThreatLevel.low => AppColors.success,
        ThreatLevel.medium => AppColors.warning,
        ThreatLevel.high => AppColors.crimson,
        ThreatLevel.critical => AppColors.crimsonGlow,
      };
}

extension SignalStatusX on SignalStatus {
  String get label => switch (this) {
        SignalStatus.active => 'ACTIVE',
        SignalStatus.weak => 'WEAK SIGNAL',
        SignalStatus.dormant => 'DORMANT',
      };
  Color get color => switch (this) {
        SignalStatus.active => AppColors.success,
        SignalStatus.weak => AppColors.warning,
        SignalStatus.dormant => AppColors.textFaint,
      };
}

extension SightingStatusX on SightingStatus {
  String get label => switch (this) {
        SightingStatus.confirmed => 'CONFIRMED',
        SightingStatus.rumored => 'RUMORED',
        SightingStatus.unverified => 'UNVERIFIED',
        SightingStatus.event => 'EVENT',
      };
  Color get color => switch (this) {
        SightingStatus.confirmed => AppColors.success,
        SightingStatus.rumored => AppColors.gold,
        SightingStatus.unverified => AppColors.textSecondary,
        SightingStatus.event => AppColors.tacticalBlue,
      };
}

extension EventTypeX on EventType {
  String get label => switch (this) {
        EventType.appearance => 'PUBLIC APPEARANCE',
        EventType.mission => 'MISSION ACTIVITY',
        EventType.emergency => 'EMERGENCY RESPONSE',
        EventType.training => 'TRAINING ACTIVITY',
        EventType.anomaly => 'UNKNOWN ANOMALY',
        EventType.cityLevel => 'CITY-LEVEL EVENT',
        EventType.global => 'GLOBAL EVENT',
      };
}

extension EventStatusX on EventStatus {
  String get label => switch (this) {
        EventStatus.active => 'ACTIVE',
        EventStatus.monitoring => 'MONITORING',
        EventStatus.resolved => 'RESOLVED',
      };
  Color get color => switch (this) {
        EventStatus.active => AppColors.crimson,
        EventStatus.monitoring => AppColors.gold,
        EventStatus.resolved => AppColors.textFaint,
      };
}

extension MessagePriorityX on MessagePriority {
  String get label => switch (this) {
        MessagePriority.normal => 'NORMAL',
        MessagePriority.high => 'HIGH',
        MessagePriority.classified => 'CLASSIFIED',
      };
  Color get color => switch (this) {
        MessagePriority.normal => AppColors.tacticalBlue,
        MessagePriority.high => AppColors.crimson,
        MessagePriority.classified => AppColors.gold,
      };
}

extension MarkerKindX on MarkerKind {
  String get label => switch (this) {
        MarkerKind.hero => 'HERO',
        MarkerKind.confirmed => 'CONFIRMED',
        MarkerKind.rumored => 'RUMORED',
        MarkerKind.event => 'EVENT',
        MarkerKind.anomaly => 'ANOMALY',
      };
  Color get color => switch (this) {
        MarkerKind.hero => AppColors.crimson,
        MarkerKind.confirmed => AppColors.success,
        MarkerKind.rumored => AppColors.gold,
        MarkerKind.event => AppColors.tacticalBlue,
        MarkerKind.anomaly => AppColors.goldGlow,
      };
}

// =====================================================================
// MODELS
// =====================================================================

class GeoPoint {
  final double x; // normalized 0..1 (longitude)
  final double y; // normalized 0..1 (latitude, 0 = north pole)
  const GeoPoint(this.x, this.y);
}

GeoPoint _fromLonLat(double lon, double lat) {
  return GeoPoint((lon + 180) / 360, (90 - lat) / 180);
}

class CityRef {
  final String name;
  final GeoPoint point;
  const CityRef(this.name, this.point);
}

const List<CityRef> kCities = [
  CityRef('New York', GeoPoint(0.263, 0.323)),
  CityRef('Washington', GeoPoint(0.256, 0.335)),
  CityRef('London', GeoPoint(0.4997, 0.222)),
  CityRef('Paris', GeoPoint(0.5065, 0.230)),
  CityRef('Berlin', GeoPoint(0.5372, 0.219)),
  CityRef('Oslo', GeoPoint(0.5299, 0.194)),
  CityRef('Tokyo', GeoPoint(0.888, 0.303)),
  CityRef('Mumbai', GeoPoint(0.7025, 0.394)),
  CityRef('Cairo', GeoPoint(0.5867, 0.333)),
  CityRef('Sydney', GeoPoint(0.92, 0.688)),
  CityRef('Queens', GeoPoint(0.267, 0.320)),
  CityRef('Brooklyn', GeoPoint(0.265, 0.328)),
  CityRef('Wakanda', GeoPoint(0.560, 0.420)),
  CityRef('Sokovia', GeoPoint(0.545, 0.235)),
  CityRef('Deep Space', GeoPoint(0.5, 0.5)),
];

GeoPoint _cityPoint(String name) => kCities
    .firstWhere((c) => c.name == name, orElse: () => kCities.first)
    .point;

class HeroProfile {
  final String id;
  final String name;
  final String codename;
  final Color accent;
  String region;
  double x;
  double y;
  double signal; // 0-100
  SignalStatus status;
  ThreatLevel threat;
  String activity; // HIGH / MEDIUM / LOW
  String missionStatus;
  DateTime lastSighting;

  HeroProfile({
    required this.id,
    required this.name,
    required this.codename,
    required this.accent,
    required this.region,
    required this.x,
    required this.y,
    required this.signal,
    required this.status,
    required this.threat,
    required this.activity,
    required this.missionStatus,
    required this.lastSighting,
  });

  String get initials {
    final parts = name.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.length == 1)
      return parts.first.substring(0, min(2, parts.first.length)).toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}

class Sighting {
  final String id;
  final String heroId;
  final String heroName;
  final Color accent;
  final String location;
  final DateTime time;
  final SightingStatus status;
  final double confidence;
  final String source;

  Sighting({
    required this.id,
    required this.heroId,
    required this.heroName,
    required this.accent,
    required this.location,
    required this.time,
    required this.status,
    required this.confidence,
    required this.source,
  });
}

class FinderEvent {
  final String id;
  final String title;
  final EventType type;
  final String location;
  final double x;
  final double y;
  EventStatus status;
  final DateTime time;
  final List<String> relatedHeroes;
  final String summary;

  FinderEvent({
    required this.id,
    required this.title,
    required this.type,
    required this.location,
    required this.x,
    required this.y,
    required this.status,
    required this.time,
    required this.relatedHeroes,
    required this.summary,
  });
}

class IntelligenceMessage {
  final String id;
  final String title;
  final MessagePriority priority;
  final DateTime time;
  final String sender;
  final String body;
  final String? relatedLocation;
  final String? relatedHeroId;
  final String? relatedEventId;
  bool read;

  IntelligenceMessage({
    required this.id,
    required this.title,
    required this.priority,
    required this.time,
    required this.sender,
    required this.body,
    this.relatedLocation,
    this.relatedHeroId,
    this.relatedEventId,
    this.read = false,
  });
}

class AppSettings {
  bool soundOn = true;
  bool hapticsOn = true;
  bool hudGlowOn = true;
  bool animationsOn = true;
  bool reducedMotion = false;
  bool autoCenter = true;
  double simulationSpeed = 1.0;
}

class AlertBanner {
  final String id;
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  AlertBanner({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
  });
}

// =====================================================================
// SEED DATA
// =====================================================================

const List<Color> _accentCycle = [
  AppColors.crimson,
  AppColors.tacticalBlue,
  AppColors.gold,
  AppColors.coolWhite,
  AppColors.crimsonGlow,
  AppColors.blueGlow,
];

// =====================================================================
// CENTRAL APP CONTROLLER
// =====================================================================

class AvengersFinderEngine extends ChangeNotifier {
  final Random _rng = Random();
  final AppSettings settings = AppSettings();

  final List<HeroProfile> heroes = [];
  final List<Sighting> sightings = [];
  final List<FinderEvent> events = [];
  final List<IntelligenceMessage> messages = [];
  final List<AlertBanner> alerts = [];

  MapMode mapMode = MapMode.global;
  GeoPoint regionFocus = const GeoPoint(0.5, 0.4);
  double zoom = 1.0;

  Set<MarkerKind> activeFilters = MarkerKind.values.toSet();
  final Set<String> heroNameFilters = {}; // empty == all heroes shown
  String searchQuery = '';

  String? selectedHeroId;
  String? selectedEventId;

  bool classifiedUnlocked = false;
  int _titleTaps = 0;

  Timer? _timer;
  int _idCounter = 1000;

  AvengersFinderEngine() {
    _seed();
    _startLoop();
  }

  String _nextId(String prefix) => '$prefix-${_idCounter++}';

  // ---------------- derived metrics ----------------
  int get activeHeroCount =>
      heroes.where((h) => h.status != SignalStatus.dormant).length;
  int get confirmedSightingCount =>
      sightings.where((s) => s.status == SightingStatus.confirmed).length;
  int get activeEventCount =>
      events.where((e) => e.status == EventStatus.active).length;
  int get anomalyCount =>
      events.where((e) => e.type == EventType.anomaly).length;
  int get unreadMessageCount => messages.where((m) => !m.read).length;

  List<HeroProfile> get sortedActiveSignals {
    final list = heroes.where((h) => h.status != SignalStatus.dormant).toList();
    list.sort((a, b) => b.signal.compareTo(a.signal));
    return list;
  }

  HeroProfile? get selectedHero => selectedHeroId == null
      ? null
      : heroes.where((h) => h.id == selectedHeroId).firstOrNull;

  FinderEvent? get selectedEvent => selectedEventId == null
      ? null
      : events.where((e) => e.id == selectedEventId).firstOrNull;

  bool _matchesFilters(HeroProfile h) {
    if (!activeFilters.contains(MarkerKind.hero)) return false;
    if (heroNameFilters.isNotEmpty && !heroNameFilters.contains(h.id))
      return false;
    if (searchQuery.isNotEmpty &&
        !h.name.toLowerCase().contains(searchQuery.toLowerCase()) &&
        !h.region.toLowerCase().contains(searchQuery.toLowerCase())) {
      return false;
    }
    return true;
  }

  List<HeroProfile> get visibleHeroMarkers =>
      heroes.where(_matchesFilters).toList();

  bool _eventMatchesFilter(FinderEvent e) {
    final kind =
        e.type == EventType.anomaly ? MarkerKind.anomaly : MarkerKind.event;
    if (!activeFilters.contains(kind)) return false;
    if (searchQuery.isNotEmpty &&
        !e.title.toLowerCase().contains(searchQuery.toLowerCase()) &&
        !e.location.toLowerCase().contains(searchQuery.toLowerCase())) {
      return false;
    }
    return true;
  }

  List<FinderEvent> get visibleEventMarkers =>
      events.where(_eventMatchesFilter).toList();

  bool _sightingMatchesFilter(Sighting s) {
    final kind = switch (s.status) {
      SightingStatus.confirmed => MarkerKind.confirmed,
      SightingStatus.rumored => MarkerKind.rumored,
      SightingStatus.unverified => MarkerKind.rumored,
      SightingStatus.event => MarkerKind.event,
    };
    if (!activeFilters.contains(kind)) return false;
    return true;
  }

  List<Sighting> get visibleSightingMarkers => sightings
      .where(_sightingMatchesFilter)
      .toList()
      .reversed
      .take(14)
      .toList();

  // ---------------- seeding ----------------

  void _seed() {
    final roster = <(String name, String codename, String region)>[
      ('Iron Man', 'MARK-OMEGA', 'New York'),
      ('Captain America', 'SENTINEL', 'Washington'),
      ('Thor', 'STORMBRINGER', 'Oslo'),
      ('Hulk', 'GREEN SIGNAL', 'New York'),
      ('Black Widow', 'RED ROOM', 'Paris'),
      ('Hawkeye', 'LONGBOW', 'London'),
      ('Scarlet Witch', 'CHAOS THEORY', 'Sokovia'),
      ('Vision', 'MIND STONE', 'London'),
      ('Spider-Man', 'WEB LINE', 'Queens'),
      ('Black Panther', 'WAKANDA PRIME', 'Wakanda'),
      ('Doctor Strange', 'SANCTUM', 'New York'),
      ('Ant-Man', 'PYM PARTICLE', 'Berlin'),
      ('Captain Marvel', 'BINARY', 'Deep Space'),
      ('Falcon', 'REDWING', 'Washington'),
      ('Winter Soldier', 'ASSET', 'Berlin'),
    ];

    for (var i = 0; i < roster.length; i++) {
      final (name, codename, region) = roster[i];
      final pt = _cityPoint(region);
      final signal = 35 + _rng.nextInt(60).toDouble();
      heroes.add(HeroProfile(
        id: 'HERO-${1000 + i}',
        name: name,
        codename: codename,
        accent: _accentCycle[i % _accentCycle.length],
        region: region,
        x: pt.x,
        y: pt.y,
        signal: signal,
        status: signal > 60
            ? SignalStatus.active
            : (signal > 30 ? SignalStatus.weak : SignalStatus.dormant),
        threat: ThreatLevel.values[_rng.nextInt(ThreatLevel.values.length)],
        activity: ['HIGH', 'MEDIUM', 'LOW'][_rng.nextInt(3)],
        missionStatus: [
          'STANDBY',
          'DEPLOYED',
          'PATROL',
          'RECON'
        ][_rng.nextInt(4)],
        lastSighting:
            DateTime.now().subtract(Duration(minutes: _rng.nextInt(180))),
      ));
    }

    // initial sightings
    for (var i = 0; i < 24; i++) {
      final h = heroes[_rng.nextInt(heroes.length)];
      sightings.insert(
        0,
        Sighting(
          id: _nextId('SGT'),
          heroId: h.id,
          heroName: h.name,
          accent: h.accent,
          location: h.region,
          time: DateTime.now().subtract(Duration(minutes: _rng.nextInt(600))),
          status: SightingStatus
              .values[_rng.nextInt(3)], // confirmed / rumored / unverified
          confidence: 55 + _rng.nextInt(45).toDouble(),
          source: [
            'SATELLITE',
            'FIELD AGENT',
            'CIVILIAN REPORT',
            'DRONE SWEEP'
          ][_rng.nextInt(4)],
        ),
      );
    }

    // initial events
    events.add(FinderEvent(
      id: _nextId('EVT'),
      title: 'AVENGERS ACTIVITY SPIKE',
      type: EventType.cityLevel,
      location: 'London',
      x: _cityPoint('London').x,
      y: _cityPoint('London').y,
      status: EventStatus.active,
      time: DateTime.now().subtract(const Duration(minutes: 42)),
      relatedHeroes: ['Hawkeye', 'Vision'],
      summary:
          'Coordinated hero signals detected converging near central London. Cause under review.',
    ));
    events.add(FinderEvent(
      id: _nextId('EVT'),
      title: 'EMERGENCY RESPONSE DEPLOYED',
      type: EventType.emergency,
      location: 'New York',
      x: _cityPoint('New York').x,
      y: _cityPoint('New York').y,
      status: EventStatus.monitoring,
      time: DateTime.now().subtract(const Duration(hours: 2)),
      relatedHeroes: ['Iron Man', 'Spider-Man'],
      summary: 'Rapid-response signal spike logged over lower Manhattan.',
    ));
    events.add(FinderEvent(
      id: _nextId('EVT'),
      title: 'UNKNOWN ENERGY SIGNATURE',
      type: EventType.anomaly,
      location: 'Deep Space',
      x: _cityPoint('Deep Space').x,
      y: _cityPoint('Deep Space').y,
      status: EventStatus.monitoring,
      time: DateTime.now().subtract(const Duration(hours: 5)),
      relatedHeroes: ['Captain Marvel'],
      summary:
          'Unclassified energy reading picked up outside standard orbit range.',
    ));

    // initial messages
    messages.add(IntelligenceMessage(
      id: _nextId('MSG'),
      title: 'SYSTEM ALERT',
      priority: MessagePriority.high,
      time: DateTime.now().subtract(const Duration(minutes: 12)),
      sender: 'FINDER NETWORK',
      body:
          'A new confirmed signal has been logged on the global grid. Review the Finder map for details.',
      relatedLocation: 'New York',
    ));
    messages.add(IntelligenceMessage(
      id: _nextId('MSG'),
      title: 'INTELLIGENCE UPDATE',
      priority: MessagePriority.normal,
      time: DateTime.now().subtract(const Duration(hours: 1)),
      sender: 'REGIONAL DESK',
      body:
          'Activity has increased across the Eastern network. Signal density remains within normal range.',
      relatedLocation: 'New York',
    ));
    messages.add(IntelligenceMessage(
      id: _nextId('MSG'),
      title: 'CLASSIFIED',
      priority: MessagePriority.classified,
      time: DateTime.now().subtract(const Duration(hours: 3)),
      sender: 'OMEGA DESK',
      body:
          'An unknown energy signature has been logged outside standard orbit parameters. Access restricted pending review.',
      relatedEventId: events.last.id,
    ));
    messages.add(IntelligenceMessage(
      id: _nextId('MSG'),
      title: 'MISSION UPDATE',
      priority: MessagePriority.normal,
      time: DateTime.now().subtract(const Duration(hours: 6)),
      sender: 'FIELD COMMAND',
      body:
          'Multiple hero signals are converging near a single coordinate. Monitoring for further movement.',
      read: true,
    ));
  }

  // ---------------- simulation loop ----------------

  int _scaled(int ms) =>
      (ms / settings.simulationSpeed).round().clamp(200, 20000);

  void _startLoop() {
    _timer?.cancel();
    _timer =
        Timer.periodic(Duration(milliseconds: _scaled(1500)), (_) => _tick());
  }

  void restartLoop() => _startLoop();

  void _tick() {
    for (final h in heroes) {
      if (h.status == SignalStatus.dormant && _rng.nextDouble() > 0.05)
        continue;

      final delta = (_rng.nextDouble() * 14 - 7);
      h.signal = (h.signal + delta).clamp(5, 100);
      h.status = h.signal > 60
          ? SignalStatus.active
          : (h.signal > 25 ? SignalStatus.weak : SignalStatus.dormant);

      if (_rng.nextDouble() < 0.35) {
        h.x = (h.x + (_rng.nextDouble() * 0.03 - 0.015)).clamp(0.03, 0.97);
        h.y = (h.y + (_rng.nextDouble() * 0.02 - 0.01)).clamp(0.08, 0.92);
      }

      if (_rng.nextDouble() < 0.16) {
        h.lastSighting = DateTime.now();
        _addSighting(h);
      }
    }

    if (_rng.nextDouble() < 0.05) _spawnRandomEvent();
    if (_rng.nextDouble() < 0.02) _triggerSpecialEvent();

    notifyListeners();
  }

  void _addSighting(HeroProfile h) {
    final status = SightingStatus.values[_rng.nextInt(3)];
    sightings.insert(
      0,
      Sighting(
        id: _nextId('SGT'),
        heroId: h.id,
        heroName: h.name,
        accent: h.accent,
        location: h.region,
        time: DateTime.now(),
        status: status,
        confidence: 50 + _rng.nextInt(50).toDouble(),
        source: [
          'SATELLITE',
          'FIELD AGENT',
          'CIVILIAN REPORT',
          'DRONE SWEEP'
        ][_rng.nextInt(4)],
      ),
    );
    if (sightings.length > 200) sightings.removeRange(200, sightings.length);

    if (status == SightingStatus.confirmed && _rng.nextDouble() < 0.3) {
      _pushAlert(
        title: 'NEW SIGNAL',
        subtitle: '${h.name.toUpperCase()} DETECTED',
        color: h.accent,
        icon: Icons.podcasts_rounded,
      );
    }
  }

  void _spawnRandomEvent() {
    final city = kCities[_rng.nextInt(kCities.length - 1)];
    final types = [
      EventType.appearance,
      EventType.mission,
      EventType.training,
      EventType.cityLevel,
    ];
    final type = types[_rng.nextInt(types.length)];
    final related = (heroes..shuffle(_rng))
        .take(1 + _rng.nextInt(2))
        .map((h) => h.name)
        .toList();
    final evt = FinderEvent(
      id: _nextId('EVT'),
      title: '${type.label} REPORTED',
      type: type,
      location: city.name,
      x: city.point.x,
      y: city.point.y,
      status: EventStatus.active,
      time: DateTime.now(),
      relatedHeroes: related,
      summary:
          'Simulated ${type.label.toLowerCase()} logged near ${city.name}.',
    );
    events.insert(0, evt);
    if (events.length > 80) events.removeRange(80, events.length);

    messages.insert(
      0,
      IntelligenceMessage(
        id: _nextId('MSG'),
        title: 'INTELLIGENCE UPDATE',
        priority: MessagePriority.normal,
        time: DateTime.now(),
        sender: 'REGIONAL DESK',
        body:
            '${type.label} logged near ${city.name}. Related signals: ${related.join(', ')}.',
        relatedLocation: city.name,
        relatedEventId: evt.id,
      ),
    );
  }

  void _triggerSpecialEvent() {
    final kind = _rng.nextInt(4);
    switch (kind) {
      case 0:
        triggerConvergence();
        break;
      case 1:
        triggerGlobalEnergySpike();
        break;
      case 2:
        triggerUnknownEntity();
        break;
      default:
        triggerOffWorldTransmission();
    }
  }

  void _pushAlert({
    required String title,
    required String subtitle,
    required Color color,
    required IconData icon,
  }) {
    final alert = AlertBanner(
      id: _nextId('ALT'),
      title: title,
      subtitle: subtitle,
      color: color,
      icon: icon,
    );
    alerts.add(alert);
    if (alerts.length > 3) alerts.removeAt(0);
    Timer(const Duration(seconds: 4), () {
      alerts.removeWhere((a) => a.id == alert.id);
      notifyListeners();
    });
    _haptic();
  }

  void _haptic({bool warning = false}) {
    if (settings.hapticsOn) {
      warning ? HapticFeedback.heavyImpact() : HapticFeedback.mediumImpact();
    }
    if (settings.soundOn) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  // ---------------- title tap / classified unlock ----------------

  bool tapTitle() {
    _titleTaps++;
    if (_titleTaps >= 7 && !classifiedUnlocked) {
      classifiedUnlocked = true;
      _titleTaps = 0;
      _pushAlert(
        title: 'CLASSIFIED ACCESS GRANTED',
        subtitle: 'OMEGA CLEARANCE UNLOCKED',
        color: AppColors.gold,
        icon: Icons.lock_open_rounded,
      );
      notifyListeners();
      return true;
    }
    return false;
  }

  // ---------------- special / rare events (easter eggs) ----------------

  void triggerConvergence() {
    final chosen = (heroes.toList()..shuffle(_rng)).take(3).toList();
    final city = kCities[_rng.nextInt(kCities.length - 1)];
    for (final h in chosen) {
      h.x = city.point.x + (_rng.nextDouble() * 0.02 - 0.01);
      h.y = city.point.y + (_rng.nextDouble() * 0.02 - 0.01);
      h.signal = 85 + _rng.nextInt(15).toDouble();
      h.status = SignalStatus.active;
      h.region = city.name;
    }
    final evt = FinderEvent(
      id: _nextId('EVT'),
      title: 'MULTIPLE HERO SIGNALS CONVERGING',
      type: EventType.global,
      location: city.name,
      x: city.point.x,
      y: city.point.y,
      status: EventStatus.active,
      time: DateTime.now(),
      relatedHeroes: chosen.map((h) => h.name).toList(),
      summary:
          'Several independent hero signals have converged on a single coordinate near ${city.name}.',
    );
    events.insert(0, evt);
    _pushAlert(
      title: 'GLOBAL EVENT',
      subtitle: 'MULTIPLE HERO SIGNALS',
      color: AppColors.tacticalBlue,
      icon: Icons.hub_rounded,
    );
    notifyListeners();
  }

  void triggerGlobalEnergySpike() {
    final evt = FinderEvent(
      id: _nextId('EVT'),
      title: 'GLOBAL ENERGY SPIKE',
      type: EventType.global,
      location: 'Multiple Regions',
      x: 0.5,
      y: 0.35,
      status: EventStatus.active,
      time: DateTime.now(),
      relatedHeroes: const [],
      summary:
          'A simultaneous energy spike has been detected across several monitoring stations worldwide.',
    );
    events.insert(0, evt);
    _pushAlert(
      title: 'GLOBAL EVENT',
      subtitle: 'ENERGY SPIKE DETECTED',
      color: AppColors.gold,
      icon: Icons.flash_on_rounded,
    );
    notifyListeners();
  }

  void triggerUnknownEntity() {
    final city = kCities[_rng.nextInt(kCities.length - 1)];
    final evt = FinderEvent(
      id: _nextId('EVT'),
      title: 'UNKNOWN ENTITY SIGNAL',
      type: EventType.anomaly,
      location: city.name,
      x: city.point.x,
      y: city.point.y,
      status: EventStatus.monitoring,
      time: DateTime.now(),
      relatedHeroes: const [],
      summary:
          'An unidentified signal pattern has appeared near ${city.name}. Origin unknown.',
    );
    events.insert(0, evt);
    _pushAlert(
      title: 'ANOMALY',
      subtitle: 'UNKNOWN SIGNAL DETECTED',
      color: AppColors.goldGlow,
      icon: Icons.warning_amber_rounded,
    );
    notifyListeners();
  }

  void triggerOffWorldTransmission() {
    final evt = FinderEvent(
      id: _nextId('EVT'),
      title: 'OFF-WORLD TRANSMISSION',
      type: EventType.anomaly,
      location: 'Deep Space',
      x: _cityPoint('Deep Space').x,
      y: _cityPoint('Deep Space').y,
      status: EventStatus.monitoring,
      time: DateTime.now(),
      relatedHeroes: const ['Captain Marvel'],
      summary:
          'A transmission of non-terrestrial origin has been intercepted by the satellite grid.',
    );
    events.insert(0, evt);
    messages.insert(
      0,
      IntelligenceMessage(
        id: _nextId('MSG'),
        title: 'CLASSIFIED',
        priority: MessagePriority.classified,
        time: DateTime.now(),
        sender: 'OMEGA DESK',
        body:
            'Off-world transmission intercepted. Analysis in progress. Access restricted.',
        relatedEventId: evt.id,
      ),
    );
    _pushAlert(
      title: 'ANOMALY',
      subtitle: 'OFF-WORLD SIGNAL',
      color: AppColors.blueGlow,
      icon: Icons.satellite_alt_rounded,
    );
    notifyListeners();
  }

  // ---------------- filters / search / selection ----------------

  void toggleFilter(MarkerKind kind) {
    if (activeFilters.contains(kind)) {
      if (activeFilters.length == 1) return;
      activeFilters.remove(kind);
    } else {
      activeFilters.add(kind);
    }
    notifyListeners();
  }

  void setAllFilters() {
    activeFilters = MarkerKind.values.toSet();
    notifyListeners();
  }

  void toggleHeroFilter(String heroId) {
    if (heroNameFilters.contains(heroId)) {
      heroNameFilters.remove(heroId);
    } else {
      heroNameFilters.add(heroId);
    }
    notifyListeners();
  }

  void clearHeroFilters() {
    heroNameFilters.clear();
    notifyListeners();
  }

  void setSearch(String q) {
    searchQuery = q;
    notifyListeners();
  }

  void selectHero(String? id) {
    selectedHeroId = id;
    selectedEventId = null;
    notifyListeners();
  }

  void selectEvent(String? id) {
    selectedEventId = id;
    selectedHeroId = null;
    notifyListeners();
  }

  void setMapMode(MapMode mode) {
    mapMode = mode;
    notifyListeners();
  }

  void focusRegion(GeoPoint point) {
    regionFocus = point;
    mapMode = MapMode.regional;
    zoom = 2.2;
    notifyListeners();
  }

  void centerMap() {
    mapMode = MapMode.global;
    zoom = 1.0;
    regionFocus = const GeoPoint(0.5, 0.4);
    notifyListeners();
  }

  void zoomIn() {
    zoom = (zoom + 0.4).clamp(1.0, 3.5);
    if (zoom > 1.05) mapMode = MapMode.regional;
    notifyListeners();
  }

  void zoomOut() {
    zoom = (zoom - 0.4).clamp(1.0, 3.5);
    if (zoom <= 1.05) mapMode = MapMode.global;
    notifyListeners();
  }

  void markMessageRead(String id) {
    final m = messages.where((m) => m.id == id).firstOrNull;
    if (m != null && !m.read) {
      m.read = true;
      notifyListeners();
    }
  }

  void markAllRead() {
    for (final m in messages) {
      m.read = true;
    }
    notifyListeners();
  }

  // ---------------- settings mutators ----------------

  void updateSettings(void Function(AppSettings s) mutate) {
    mutate(settings);
    notifyListeners();
  }

  void setSimulationSpeed(double v) {
    settings.simulationSpeed = v;
    restartLoop();
    notifyListeners();
  }

  // ---------------- debug controls ----------------

  void debugSpawnHeroSignal() {
    final h = heroes[_rng.nextInt(heroes.length)];
    h.signal = 90 + _rng.nextInt(10).toDouble();
    h.status = SignalStatus.active;
    h.lastSighting = DateTime.now();
    _addSighting(h);
    notifyListeners();
  }

  void debugSpawnMultipleSignals() {
    for (var i = 0; i < 4; i++) {
      debugSpawnHeroSignal();
    }
  }

  void debugTriggerEvent() => _spawnRandomEvent();

  void debugTriggerAnomaly() => triggerUnknownEntity();

  void debugTriggerGlobalAlert() => triggerConvergence();

  void debugTriggerOffWorldSignal() => triggerOffWorldTransmission();

  void debugClearAll() {
    sightings.clear();
    events.clear();
    messages.clear();
    alerts.clear();
    notifyListeners();
  }

  void debugSetSignalStrength(String heroId, double value) {
    final h = heroes.where((h) => h.id == heroId).firstOrNull;
    if (h != null) {
      h.signal = value.clamp(0, 100);
      h.status = h.signal > 60
          ? SignalStatus.active
          : (h.signal > 25 ? SignalStatus.weak : SignalStatus.dormant);
      notifyListeners();
    }
  }

  void debugMoveSelectedHero() {
    final h = selectedHero ?? heroes.first;
    final city = kCities[_rng.nextInt(kCities.length - 1)];
    h.x = city.point.x;
    h.y = city.point.y;
    h.region = city.name;
    notifyListeners();
  }

  void resetSimulation() {
    heroes.clear();
    sightings.clear();
    events.clear();
    messages.clear();
    alerts.clear();
    _titleTaps = 0;
    _seed();
    restartLoop();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

// =====================================================================
// SHARED WIDGETS
// =====================================================================

class SectionLabel extends StatelessWidget {
  final String text;
  final Color color;
  const SectionLabel(this.text,
      {super.key, this.color = AppColors.textSecondary});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 3, height: 12, color: AppColors.crimson),
        const SizedBox(width: 8),
        Text(text, style: labelStyle(color: color, size: 12, spacing: 3)),
      ],
    );
  }
}

class HudPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? borderColor;
  const HudPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.panel.withOpacity(0.9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor ?? AppColors.panelBorder),
      ),
      child: child,
    );
  }
}

class TacticalButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool primary;
  final IconData? icon;
  final Color accent;
  const TacticalButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = true,
    this.icon,
    this.accent = AppColors.crimson,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: primary ? accent.withOpacity(0.16) : AppColors.panelAlt,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: primary ? accent.withOpacity(0.6) : AppColors.panelBorder,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon,
                    size: 15,
                    color: primary ? accent : AppColors.textSecondary),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: labelStyle(
                    color: primary
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                    size: 12,
                    spacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  final String text;
  final Color color;
  const StatusPill({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(text, style: labelStyle(color: color, size: 10, spacing: 1)),
    );
  }
}

/// Abstract, non-copyrighted hero emblem: geometric shape + initials.
class HeroEmblem extends StatelessWidget {
  final HeroProfile hero;
  final double size;
  const HeroEmblem({super.key, required this.hero, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [hero.accent.withOpacity(0.35), AppColors.panelAlt],
        ),
        border: Border.all(color: hero.accent.withOpacity(0.7), width: 1.4),
      ),
      child: Center(
        child: Text(
          hero.initials,
          style: TextStyle(
            color: hero.accent,
            fontSize: size * 0.34,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  const EmptyState(
      {super.key,
      required this.title,
      required this.subtitle,
      this.icon = Icons.wifi_tethering_off});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(icon, color: AppColors.textFaint, size: 34),
          const SizedBox(height: 14),
          Text(title,
              style: labelStyle(
                  color: AppColors.textSecondary, size: 13, spacing: 2)),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: labelStyle(
                color: AppColors.textFaint,
                size: 11,
                spacing: 0.5,
                weight: FontWeight.w400),
          ),
        ],
      ),
    );
  }
}

String timeAgo(DateTime t) {
  final diff = DateTime.now().difference(t);
  if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  return '${diff.inDays}d ago';
}

String clock(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

// =====================================================================
// WORLD MAP PAINTER
// =====================================================================

class WorldMapPainter extends CustomPainter {
  final double gridPhase;
  final double pulsePhase;
  final List<HeroProfile> heroMarkers;
  final List<FinderEvent> eventMarkers;
  final List<Sighting> sightingMarkers;
  final String? selectedHeroId;
  final String? selectedEventId;
  final MapMode mode;
  final GeoPoint focus;
  final double zoom;
  final bool glow;

  WorldMapPainter({
    required this.gridPhase,
    required this.pulsePhase,
    required this.heroMarkers,
    required this.eventMarkers,
    required this.sightingMarkers,
    required this.selectedHeroId,
    required this.selectedEventId,
    required this.mode,
    required this.focus,
    required this.zoom,
    required this.glow,
  });

  Offset _project(double nx, double ny, Size size) {
    double x = nx;
    double y = ny;
    if (mode == MapMode.regional) {
      x = 0.5 + (nx - focus.x) * zoom;
      y = 0.5 + (ny - focus.y) * zoom;
    }
    return Offset(x * size.width, y * size.height);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.clipRect(rect);

    // background
    final bgPaint = Paint()
      ..shader = const RadialGradient(
        colors: [AppColors.bgAlt, AppColors.bg],
        radius: 1.1,
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // grid (lat/long lines)
    final gridPaint = Paint()
      ..color = AppColors.panelBorder.withOpacity(0.5)
      ..strokeWidth = 0.6;
    const cols = 12;
    const rows = 7;
    for (var i = 0; i <= cols; i++) {
      final nx = i / cols;
      final p1 = _project(nx, 0, size);
      final p2 = _project(nx, 1, size);
      canvas.drawLine(p1, p2, gridPaint);
    }
    for (var j = 0; j <= rows; j++) {
      final ny = j / rows;
      final p1 = _project(0, ny, size);
      final p2 = _project(1, ny, size);
      canvas.drawLine(p1, p2, gridPaint);
    }

    // stylized continent blobs (abstract, not geographically traced)
    final landPaint = Paint()
      ..color = AppColors.panelAlt.withOpacity(0.9)
      ..style = PaintingStyle.fill;
    final landBorder = Paint()
      ..color = AppColors.tacticalBlue.withOpacity(0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    void blob(List<Offset> normPoints) {
      final path = Path();
      final pts = normPoints.map((o) => _project(o.dx, o.dy, size)).toList();
      if (pts.length < 3) return;
      path.moveTo(pts[0].dx, pts[0].dy);
      for (var i = 1; i < pts.length; i++) {
        final prev = pts[i - 1];
        final cur = pts[i];
        path.quadraticBezierTo(
          prev.dx + (cur.dx - prev.dx) * 0.5,
          prev.dy + (cur.dy - prev.dy) * 0.5,
          cur.dx,
          cur.dy,
        );
      }
      path.close();
      canvas.drawPath(path, landPaint);
      canvas.drawPath(path, landBorder);
    }

    // North America
    blob([
      const Offset(0.12, 0.16),
      const Offset(0.30, 0.14),
      const Offset(0.33, 0.28),
      const Offset(0.26, 0.42),
      const Offset(0.16, 0.40),
      const Offset(0.08, 0.28),
    ]);
    // South America
    blob([
      const Offset(0.22, 0.48),
      const Offset(0.30, 0.50),
      const Offset(0.28, 0.72),
      const Offset(0.20, 0.74),
      const Offset(0.17, 0.55),
    ]);
    // Europe
    blob([
      const Offset(0.46, 0.15),
      const Offset(0.58, 0.14),
      const Offset(0.58, 0.26),
      const Offset(0.48, 0.28),
      const Offset(0.44, 0.20),
    ]);
    // Africa
    blob([
      const Offset(0.48, 0.30),
      const Offset(0.60, 0.30),
      const Offset(0.60, 0.55),
      const Offset(0.52, 0.62),
      const Offset(0.46, 0.48),
    ]);
    // Asia
    blob([
      const Offset(0.60, 0.12),
      const Offset(0.92, 0.14),
      const Offset(0.94, 0.36),
      const Offset(0.78, 0.42),
      const Offset(0.62, 0.34),
    ]);
    // Australia
    blob([
      const Offset(0.86, 0.62),
      const Offset(0.97, 0.62),
      const Offset(0.96, 0.74),
      const Offset(0.86, 0.74),
    ]);

    // atmospheric glow center
    if (glow) {
      final glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [AppColors.crimson.withOpacity(0.05), Colors.transparent],
        ).createShader(Rect.fromCircle(
            center: rect.center, radius: size.shortestSide * 0.7));
      canvas.drawRect(rect, glowPaint);
    }

    // sighting markers (small dots)
    for (final s in sightingMarkers) {
      final pt = _cityPoint(s.location);
      final o = _project(pt.x, pt.y, size);
      if (!rect.contains(o)) continue;
      final color = s.status.color;
      canvas.drawCircle(o, 3.2, Paint()..color = color.withOpacity(0.7));
    }

    // event markers (diamonds)
    for (final e in eventMarkers) {
      final o = _project(e.x, e.y, size);
      if (!rect.contains(o)) continue;
      final isAnomaly = e.type == EventType.anomaly;
      final color =
          isAnomaly ? MarkerKind.anomaly.color : MarkerKind.event.color;
      final selected = e.id == selectedEventId;
      final pulse = 0.5 + 0.5 * sin(pulsePhase * 2 * pi);

      if (selected || e.status == EventStatus.active) {
        canvas.drawCircle(
          o,
          14 + pulse * 6,
          Paint()..color = color.withOpacity(0.15 * (selected ? 1.4 : 1)),
        );
      }
      final size2 = selected ? 9.0 : 7.0;
      final path = Path()
        ..moveTo(o.dx, o.dy - size2)
        ..lineTo(o.dx + size2, o.dy)
        ..lineTo(o.dx, o.dy + size2)
        ..lineTo(o.dx - size2, o.dy)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.black.withOpacity(0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }

    // hero markers (circles with pulse rings)
    for (final h in heroMarkers) {
      final o = _project(h.x, h.y, size);
      if (!rect.contains(o.translate(0, 0)) &&
          (o.dx < -20 ||
              o.dy < -20 ||
              o.dx > size.width + 20 ||
              o.dy > size.height + 20)) {
        continue;
      }
      final selected = h.id == selectedHeroId;
      final pulse = 0.5 + 0.5 * sin(pulsePhase * 2 * pi + h.x * 10);
      final baseColor =
          h.status == SignalStatus.dormant ? AppColors.textFaint : h.accent;

      if (h.status == SignalStatus.active) {
        canvas.drawCircle(
          o,
          12 + pulse * 8,
          Paint()..color = baseColor.withOpacity(0.14),
        );
      }
      if (selected) {
        canvas.drawCircle(
          o,
          18,
          Paint()
            ..color = baseColor.withOpacity(0.9)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      }
      canvas.drawCircle(o, selected ? 7.5 : 6, Paint()..color = baseColor);
      canvas.drawCircle(
        o,
        selected ? 7.5 : 6,
        Paint()
          ..color = Colors.black.withOpacity(0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }

    // outer vignette border
    canvas.drawRect(
      rect,
      Paint()
        ..color = AppColors.panelBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant WorldMapPainter oldDelegate) => true;
}

// =====================================================================
// BOOT SCREEN
// =====================================================================

class BootScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const BootScreen({super.key, required this.onComplete});

  @override
  State<BootScreen> createState() => _BootScreenState();
}

class _BootScreenState extends State<BootScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final List<String> _lines = const [
    'INITIALIZING GLOBAL NETWORK...',
    'CONNECTING SATELLITE GRID...',
    'LOADING HERO DATABASE...',
    'SYNCING SIGHTING ARCHIVE...',
    'ANALYZING ACTIVE SIGNALS...',
    'ESTABLISHING SECURE CHANNEL...',
    'SYSTEM ONLINE',
  ];
  int _visibleLines = 0;
  Timer? _lineTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..forward();

    _lineTimer = Timer.periodic(const Duration(milliseconds: 360), (t) {
      setState(() => _visibleLines = min(_visibleLines + 1, _lines.length));
      if (_visibleLines >= _lines.length) t.cancel();
    });

    Timer(const Duration(milliseconds: 2800), widget.onComplete);
  }

  @override
  void dispose() {
    _controller.dispose();
    _lineTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: _BootGridPainter(progress: _controller.value),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 74,
                      height: 74,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: AppColors.crimson, width: 1.5),
                      ),
                      child: Center(
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.crimson,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text('AVENGERS FINDER',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 4,
                        )),
                    const SizedBox(height: 6),
                    Text('A-FINDER // GLOBAL HERO INTELLIGENCE NETWORK',
                        style: labelStyle(
                            color: AppColors.textFaint, size: 9, spacing: 1.4)),
                    const SizedBox(height: 34),
                    SizedBox(
                      width: 240,
                      child: LinearProgressIndicator(
                        value: _controller.value,
                        backgroundColor: AppColors.panelBorder,
                        color: AppColors.crimson,
                        minHeight: 2,
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      height: 130,
                      width: 280,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0; i < _visibleLines; i++)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Text(
                                _lines[i],
                                style: labelStyle(
                                  color: i == _lines.length - 1
                                      ? AppColors.success
                                      : AppColors.textSecondary,
                                  size: 10,
                                  spacing: 1,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BootGridPainter extends CustomPainter {
  final double progress;
  _BootGridPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.panelBorder.withOpacity(0.4)
      ..strokeWidth = 0.5;
    const step = 34.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    final scanY = size.height * progress;
    canvas.drawLine(
      Offset(0, scanY),
      Offset(size.width, scanY),
      Paint()
        ..color = AppColors.crimson.withOpacity(0.5)
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(covariant _BootGridPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// =====================================================================
// WELCOME SCREEN
// =====================================================================

class WelcomeScreen extends StatelessWidget {
  final VoidCallback onStart;
  const WelcomeScreen({super.key, required this.onStart});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(),
              labelText('WELCOME TO', size: 12, spacing: 3),
              const SizedBox(height: 8),
              const Text(
                'AVENGERS\nFINDER',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  height: 1.1,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'TRACK HERO ACTIVITY WORLDWIDE.',
                textAlign: TextAlign.center,
                style: labelStyle(
                    color: AppColors.textSecondary, size: 12, spacing: 1.4),
              ),
              const SizedBox(height: 36),
              Row(
                children: [
                  Expanded(
                      child: _featureChip('LIVE SIGNALS', AppColors.crimson)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _featureChip('SIGHTINGS', AppColors.tacticalBlue)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                      child: _featureChip('ACTIVE EVENTS', AppColors.gold)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _featureChip(
                          'CLASSIFIED INTEL', AppColors.coolWhite)),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: TacticalButton(
                    label: 'START FINDER',
                    onPressed: onStart,
                    icon: Icons.travel_explore_rounded),
              ),
              const SizedBox(height: 16),
              Text(
                'INTERACT WITH THE MAP TO EXPLORE ACTIVE SIGNALS',
                textAlign: TextAlign.center,
                style: labelStyle(
                    color: AppColors.textFaint, size: 9.5, spacing: 1),
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  Widget _featureChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Column(
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(height: 6),
          Text(label,
              style: labelStyle(
                  color: AppColors.textSecondary, size: 9.5, spacing: 0.8),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget labelText(String text, {double size = 11, double spacing = 1}) => Text(
      text,
      style:
          labelStyle(color: AppColors.textFaint, size: size, spacing: spacing));
}

// =====================================================================
// ROOT APP + FLOW
// =====================================================================

class AvengersFinderApp extends StatelessWidget {
  const AvengersFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Avengers Finder',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const AppFlowRoot(),
    );
  }
}

enum _FlowStage { boot, welcome, main }

class AppFlowRoot extends StatefulWidget {
  const AppFlowRoot({super.key});

  @override
  State<AppFlowRoot> createState() => _AppFlowRootState();
}

class _AppFlowRootState extends State<AppFlowRoot> {
  _FlowStage _stage = _FlowStage.boot;
  late final AvengersFinderEngine engine;

  @override
  void initState() {
    super.initState();
    engine = AvengersFinderEngine();
  }

  @override
  void dispose() {
    engine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    switch (_stage) {
      case _FlowStage.boot:
        return BootScreen(
            onComplete: () => setState(() => _stage = _FlowStage.welcome));
      case _FlowStage.welcome:
        return WelcomeScreen(
            onStart: () => setState(() => _stage = _FlowStage.main));
      case _FlowStage.main:
        return MainShell(engine: engine);
    }
  }
}

// =====================================================================
// MAIN SHELL (BOTTOM NAV)
// =====================================================================

class MainShell extends StatefulWidget {
  final AvengersFinderEngine engine;
  const MainShell({super.key, required this.engine});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  static const _titles = ['FINDER', 'ACTIVITY', 'HEROES', 'EVENTS', 'MESSAGES'];
  static const _icons = [
    Icons.travel_explore_rounded,
    Icons.timeline_rounded,
    Icons.shield_moon_rounded,
    Icons.bolt_rounded,
    Icons.mail_outline_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final engine = widget.engine;
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        final screens = [
          FinderScreen(engine: engine),
          ActivityScreen(engine: engine),
          HeroesScreen(engine: engine),
          EventsScreen(engine: engine),
          MessagesScreen(engine: engine),
        ];

        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.bg,
            elevation: 0,
            automaticallyImplyLeading: false,
            titleSpacing: 16,
            title: GestureDetector(
              onTap: () => engine.tapTitle(),
              child: Row(
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: const BoxDecoration(
                        color: AppColors.crimson, shape: BoxShape.circle),
                  ),
                  Text(_titles[_tab],
                      style: labelStyle(
                          color: AppColors.textPrimary, size: 14, spacing: 3)),
                ],
              ),
            ),
            actions: [
              if (engine.classifiedUnlocked)
                IconButton(
                  icon: const Icon(Icons.security_rounded,
                      color: AppColors.gold, size: 20),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => ClassifiedScreen(engine: engine)),
                  ),
                ),
              IconButton(
                icon: const Icon(Icons.settings_outlined,
                    color: AppColors.textSecondary, size: 20),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => SettingsScreen(engine: engine)),
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Stack(
            children: [
              IndexedStack(index: _tab, children: screens),
              Positioned(
                top: 6,
                left: 0,
                right: 0,
                child: _AlertStack(engine: engine),
              ),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: AppColors.bgAlt,
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: SafeArea(
              child: SizedBox(
                height: 60,
                child: Row(
                  children: List.generate(_titles.length, (i) {
                    final selected = i == _tab;
                    final badge = i == 4 ? engine.unreadMessageCount : 0;
                    return Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _tab = i),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Icon(_icons[i],
                                    size: 20,
                                    color: selected
                                        ? AppColors.crimson
                                        : AppColors.textFaint),
                                if (badge > 0)
                                  Positioned(
                                    right: -6,
                                    top: -4,
                                    child: Container(
                                      padding: const EdgeInsets.all(3),
                                      decoration: const BoxDecoration(
                                        color: AppColors.crimson,
                                        shape: BoxShape.circle,
                                      ),
                                      constraints: const BoxConstraints(
                                          minWidth: 14, minHeight: 14),
                                      child: Text(
                                        '$badge',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                            color: Colors.white, fontSize: 8),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(_titles[i],
                                style: labelStyle(
                                  color: selected
                                      ? AppColors.crimson
                                      : AppColors.textFaint,
                                  size: 8.5,
                                  spacing: 0.6,
                                )),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AlertStack extends StatelessWidget {
  final AvengersFinderEngine engine;
  const _AlertStack({required this.engine});

  @override
  Widget build(BuildContext context) {
    if (engine.alerts.isEmpty) return const SizedBox.shrink();
    return Column(
      children: engine.alerts.reversed.map((a) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.panel.withOpacity(0.97),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: a.color.withOpacity(0.6)),
            boxShadow: [
              BoxShadow(color: a.color.withOpacity(0.25), blurRadius: 12)
            ],
          ),
          child: Row(
            children: [
              Icon(a.icon, color: a.color, size: 16),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.title,
                        style: labelStyle(
                            color: a.color, size: 10.5, spacing: 1.4)),
                    Text(a.subtitle,
                        style: labelStyle(
                            color: AppColors.textSecondary,
                            size: 10,
                            spacing: 0.6,
                            weight: FontWeight.w400)),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// =====================================================================
// FINDER SCREEN
// =====================================================================

class FinderScreen extends StatefulWidget {
  final AvengersFinderEngine engine;
  const FinderScreen({super.key, required this.engine});

  @override
  State<FinderScreen> createState() => _FinderScreenState();
}

class _FinderScreenState extends State<FinderScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  final TextEditingController _searchCtrl = TextEditingController();
  final GlobalKey _mapAreaKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _pulseController =
        AnimationController(vsync: this, duration: const Duration(seconds: 3))
          ..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openMarkerSheet({HeroProfile? hero, FinderEvent? event}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) =>
          MarkerDetailSheet(engine: widget.engine, hero: hero, event: event),
    );
  }

  void _openFilters() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => FilterSheet(engine: widget.engine),
    );
  }

  @override
  Widget build(BuildContext context) {
    final engine = widget.engine;
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                      color: AppColors.success, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Text('GLOBAL NETWORK ONLINE',
                    style: labelStyle(
                        color: AppColors.success, size: 10, spacing: 1.2)),
                const Spacer(),
                Text('${engine.activeHeroCount} ACTIVE HEROES',
                    style: labelStyle(size: 10, spacing: 0.6)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.panel,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.panelBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search,
                            color: AppColors.textFaint, size: 17),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            onChanged: engine.setSearch,
                            style: labelStyle(
                                color: AppColors.textPrimary,
                                size: 12,
                                spacing: 0.4,
                                weight: FontWeight.w400),
                            decoration: InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              hintText: 'SEARCH HEROES, EVENTS, LOCATIONS...',
                              hintStyle: labelStyle(
                                  color: AppColors.textFaint,
                                  size: 10.5,
                                  spacing: 0.4,
                                  weight: FontWeight.w400),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: _openFilters,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.panel,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.panelBorder),
                    ),
                    child: const Icon(Icons.tune_rounded,
                        color: AppColors.textSecondary, size: 18),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: GestureDetector(
                        key: _mapAreaKey,
                        onScaleUpdate: (details) {
                          if (details.scale > 1.03) engine.zoomIn();
                          if (details.scale < 0.97) engine.zoomOut();
                        },
                        onTapUp: (details) =>
                            _handleMapTap(details.localPosition),
                        child: AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, _) {
                            return CustomPaint(
                              painter: WorldMapPainter(
                                gridPhase: 0,
                                pulsePhase: _pulseController.value,
                                heroMarkers: engine.visibleHeroMarkers,
                                eventMarkers: engine.visibleEventMarkers,
                                sightingMarkers: engine.visibleSightingMarkers,
                                selectedHeroId: engine.selectedHeroId,
                                selectedEventId: engine.selectedEventId,
                                mode: engine.mapMode,
                                focus: engine.regionFocus,
                                zoom: engine.zoom,
                                glow: engine.settings.hudGlowOn,
                              ),
                              size: Size.infinite,
                            );
                          },
                        ),
                      ),
                    ),
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Column(
                        children: [
                          _mapCtrlBtn(Icons.add, engine.zoomIn),
                          const SizedBox(height: 6),
                          _mapCtrlBtn(Icons.remove, engine.zoomOut),
                          const SizedBox(height: 6),
                          _mapCtrlBtn(
                              Icons.gps_fixed_rounded, engine.centerMap),
                          const SizedBox(height: 6),
                          _mapCtrlBtn(Icons.public_rounded,
                              () => engine.setMapMode(MapMode.global)),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 10,
                      bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.bg.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          engine.mapMode == MapMode.global
                              ? 'GLOBAL MAP'
                              : 'REGIONAL MAP',
                          style: labelStyle(
                              color: AppColors.textSecondary,
                              size: 9,
                              spacing: 1),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            flex: 4,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                          child: _counterTile(
                              'CONFIRMED',
                              '${engine.confirmedSightingCount}',
                              AppColors.success)),
                      const SizedBox(width: 10),
                      Expanded(
                          child: _counterTile(
                              'ACTIVE EVENTS',
                              '${engine.activeEventCount}',
                              AppColors.tacticalBlue)),
                      const SizedBox(width: 10),
                      Expanded(
                          child: _counterTile('ANOMALIES',
                              '${engine.anomalyCount}', AppColors.gold)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SectionLabel('ACTIVE SIGNALS'),
                  ),
                  const SizedBox(height: 10),
                  HudPanel(
                    padding:
                        const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
                    child: Column(
                      children: [
                        if (engine.sortedActiveSignals.isEmpty)
                          const EmptyState(
                            title: 'NO ACTIVE SIGNALS',
                            subtitle:
                                'THE NETWORK IS QUIET.\nTRY CHANGING YOUR FILTERS.',
                          )
                        else
                          for (final h in engine.sortedActiveSignals.take(6))
                            _signalRow(context, engine, h),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleMapTap(Offset local) {
    final box = _mapAreaKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final size = box.size;
    final engine = widget.engine;

    // Convert screen-space tap into normalized map coordinates, inverse of
    // WorldMapPainter._project.
    double nx = local.dx / size.width;
    double ny = local.dy / size.height;
    if (engine.mapMode == MapMode.regional) {
      nx = engine.regionFocus.x + (local.dx / size.width - 0.5) / engine.zoom;
      ny = engine.regionFocus.y + (local.dy / size.height - 0.5) / engine.zoom;
    }

    const hitRadiusNorm = 0.045;
    HeroProfile? bestHero;
    double bestHeroDist = double.infinity;
    for (final h in engine.visibleHeroMarkers) {
      final d = sqrt(pow(h.x - nx, 2) + pow(h.y - ny, 2));
      if (d < hitRadiusNorm && d < bestHeroDist) {
        bestHeroDist = d;
        bestHero = h;
      }
    }

    FinderEvent? bestEvent;
    double bestEventDist = double.infinity;
    for (final e in engine.visibleEventMarkers) {
      final d = sqrt(pow(e.x - nx, 2) + pow(e.y - ny, 2));
      if (d < hitRadiusNorm && d < bestEventDist) {
        bestEventDist = d;
        bestEvent = e;
      }
    }

    if (bestHero != null &&
        (bestEvent == null || bestHeroDist <= bestEventDist)) {
      engine.selectHero(bestHero.id);
      _openMarkerSheet(hero: bestHero);
    } else if (bestEvent != null) {
      engine.selectEvent(bestEvent.id);
      _openMarkerSheet(event: bestEvent);
    }
  }

  Widget _mapCtrlBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.bg.withOpacity(0.75),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.panelBorder),
        ),
        child: Icon(icon, size: 15, color: AppColors.textSecondary),
      ),
    );
  }

  Widget _counterTile(String label, String value, Color color) {
    return HudPanel(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label,
              textAlign: TextAlign.center,
              style: labelStyle(
                  color: AppColors.textSecondary, size: 8.5, spacing: 0.6)),
        ],
      ),
    );
  }

  Widget _signalRow(
      BuildContext context, AvengersFinderEngine engine, HeroProfile h) {
    return InkWell(
      onTap: () {
        engine.selectHero(h.id);
        _openMarkerSheet(hero: h);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            HeroEmblem(hero: h, size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Text(h.name.toUpperCase(),
                  style: labelStyle(
                      color: AppColors.textPrimary, size: 11.5, spacing: 0.8)),
            ),
            SizedBox(
              width: 90,
              child: LinearProgressIndicator(
                value: h.signal / 100,
                backgroundColor: AppColors.panelBorder,
                color: h.accent,
                minHeight: 4,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 34,
              child: Text('${h.signal.round()}%',
                  textAlign: TextAlign.right,
                  style: labelStyle(
                      color: AppColors.textSecondary,
                      size: 10.5,
                      spacing: 0.4)),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// MARKER DETAIL SHEET
// =====================================================================

class MarkerDetailSheet extends StatelessWidget {
  final AvengersFinderEngine engine;
  final HeroProfile? hero;
  final FinderEvent? event;
  const MarkerDetailSheet(
      {super.key, required this.engine, this.hero, this.event});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      decoration: const BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(top: BorderSide(color: AppColors.panelBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: AppColors.panelBorder,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 18),
            if (hero != null) _heroContent(context, hero!),
            if (event != null) _eventContent(context, event!),
          ],
        ),
      ),
    );
  }

  Widget _heroContent(BuildContext context, HeroProfile h) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            HeroEmblem(hero: h, size: 46),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(h.name.toUpperCase(),
                      style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 3),
                  StatusPill(text: h.status.label, color: h.status.color),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
                child: _statChip('SIGNAL', '${h.signal.round()}%', h.accent)),
            const SizedBox(width: 8),
            Expanded(
                child: _statChip('CONFIDENCE',
                    '${(70 + h.signal / 4).round()}%', AppColors.tacticalBlue)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _statChip('REGION', h.region, AppColors.coolWhite)),
            const SizedBox(width: 8),
            Expanded(
                child: _statChip('THREAT', h.threat.label, h.threat.color)),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: TacticalButton(
                label: 'VIEW HERO',
                icon: Icons.badge_outlined,
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) =>
                            HeroDetailScreen(engine: engine, heroId: h.id)),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TacticalButton(
                label: 'CENTER MAP',
                primary: false,
                icon: Icons.center_focus_strong_rounded,
                onPressed: () {
                  engine.focusRegion(GeoPoint(h.x, h.y));
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _eventContent(BuildContext context, FinderEvent e) {
    final color = e.type == EventType.anomaly
        ? MarkerKind.anomaly.color
        : MarkerKind.event.color;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StatusPill(text: e.type.label, color: color),
        const SizedBox(height: 10),
        Text(e.title,
            style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(e.location,
            style: labelStyle(
                color: AppColors.textSecondary, size: 11, spacing: 0.6)),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
                child: _statChip('STATUS', e.status.label, e.status.color)),
            const SizedBox(width: 8),
            Expanded(
                child: _statChip('TIME', clock(e.time), AppColors.coolWhite)),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: TacticalButton(
                label: 'VIEW EVENT',
                icon: Icons.article_outlined,
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) =>
                            EventDetailScreen(engine: engine, eventId: e.id)),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TacticalButton(
                label: 'CENTER MAP',
                primary: false,
                icon: Icons.center_focus_strong_rounded,
                onPressed: () {
                  engine.focusRegion(GeoPoint(e.x, e.y));
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _statChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.panelAlt,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.panelBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: labelStyle(
                  color: AppColors.textFaint, size: 8.5, spacing: 0.8)),
          const SizedBox(height: 3),
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 13, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// =====================================================================
// FILTER SHEET
// =====================================================================

class FilterSheet extends StatelessWidget {
  final AvengersFinderEngine engine;
  const FilterSheet({super.key, required this.engine});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          decoration: const BoxDecoration(
            color: AppColors.panel,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                        color: AppColors.panelBorder,
                        borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 18),
                const SectionLabel('MAP FILTERS'),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _chip(
                        context,
                        'ALL',
                        null,
                        engine.activeFilters.length ==
                            MarkerKind.values.length),
                    for (final k in MarkerKind.values)
                      _chip(context, k.label, k,
                          engine.activeFilters.contains(k)),
                  ],
                ),
                const SizedBox(height: 22),
                const SectionLabel('HERO FILTER'),
                const SizedBox(height: 6),
                Text('SELECT SPECIFIC HEROES (LEAVE EMPTY FOR ALL)',
                    style: labelStyle(
                        color: AppColors.textFaint, size: 9, spacing: 0.6)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 180,
                  child: ListView.builder(
                    itemCount: engine.heroes.length,
                    itemBuilder: (context, i) {
                      final h = engine.heroes[i];
                      final selected = engine.heroNameFilters.contains(h.id);
                      return CheckboxListTile(
                        value: selected,
                        onChanged: (_) => engine.toggleHeroFilter(h.id),
                        activeColor: AppColors.crimson,
                        checkColor: Colors.white,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: Text(h.name.toUpperCase(),
                            style: labelStyle(
                                color: AppColors.textPrimary,
                                size: 11.5,
                                spacing: 0.6)),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TacticalButton(
                        label: 'CLEAR HERO FILTERS',
                        primary: false,
                        onPressed: engine.clearHeroFilters,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TacticalButton(
                        label: 'DONE',
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _chip(
      BuildContext context, String label, MarkerKind? kind, bool selected) {
    final color = kind?.color ?? AppColors.coolWhite;
    return InkWell(
      onTap: () {
        if (kind == null) {
          engine.setAllFilters();
        } else {
          engine.toggleFilter(kind);
        }
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.16) : AppColors.panelAlt,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected ? color.withOpacity(0.7) : AppColors.panelBorder),
        ),
        child: Text(label,
            style: labelStyle(
                color: selected ? color : AppColors.textSecondary,
                size: 10.5,
                spacing: 0.8)),
      ),
    );
  }
}

// =====================================================================
// HEROES SCREEN
// =====================================================================

class HeroesScreen extends StatefulWidget {
  final AvengersFinderEngine engine;
  const HeroesScreen({super.key, required this.engine});

  @override
  State<HeroesScreen> createState() => _HeroesScreenState();
}

class _HeroesScreenState extends State<HeroesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final engine = widget.engine;
    final list = engine.heroes.where((h) {
      if (_query.isEmpty) return true;
      return h.name.toLowerCase().contains(_query.toLowerCase()) ||
          h.region.toLowerCase().contains(_query.toLowerCase());
    }).toList();

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.panel,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.panelBorder),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search,
                      color: AppColors.textFaint, size: 17),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => _query = v),
                      style: labelStyle(
                          color: AppColors.textPrimary,
                          size: 12,
                          spacing: 0.4,
                          weight: FontWeight.w400),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: 'SEARCH HEROES...',
                        hintStyle: labelStyle(
                            color: AppColors.textFaint,
                            size: 10.5,
                            spacing: 0.4,
                            weight: FontWeight.w400),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const EmptyState(
                    title: 'NO HEROES FOUND',
                    subtitle: 'TRY A DIFFERENT SEARCH TERM.')
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final h = list[i];
                      return InkWell(
                        onTap: () {
                          engine.selectHero(h.id);
                          Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => HeroDetailScreen(
                                    engine: engine, heroId: h.id)),
                          );
                        },
                        child: HudPanel(
                          child: Row(
                            children: [
                              HeroEmblem(hero: h),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(h.name.toUpperCase(),
                                        style: labelStyle(
                                            color: AppColors.textPrimary,
                                            size: 12.5,
                                            spacing: 0.8)),
                                    const SizedBox(height: 4),
                                    Text(
                                        '${h.region} · ${timeAgo(h.lastSighting)}',
                                        style: labelStyle(
                                            color: AppColors.textFaint,
                                            size: 9.5,
                                            spacing: 0.4,
                                            weight: FontWeight.w400)),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  StatusPill(
                                      text: h.status.label,
                                      color: h.status.color),
                                  const SizedBox(height: 6),
                                  Text('${h.signal.round()}%',
                                      style: TextStyle(
                                          color: h.accent,
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// HERO DETAIL SCREEN
// =====================================================================

class HeroDetailScreen extends StatelessWidget {
  final AvengersFinderEngine engine;
  final String heroId;
  const HeroDetailScreen(
      {super.key, required this.engine, required this.heroId});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        final h = engine.heroes.where((h) => h.id == heroId).firstOrNull;
        if (h == null) {
          return Scaffold(
            backgroundColor: AppColors.bg,
            appBar: AppBar(backgroundColor: AppColors.bg),
            body: const EmptyState(
                title: 'SIGNAL DATA UNAVAILABLE',
                subtitle: 'RECALIBRATING NETWORK...'),
          );
        }
        final recentSightings =
            engine.sightings.where((s) => s.heroId == h.id).take(8).toList();
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.bg,
            elevation: 0,
            title: Text(h.name.toUpperCase(),
                style: labelStyle(
                    color: AppColors.textPrimary, size: 13, spacing: 1.5)),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    HeroEmblem(hero: h, size: 62),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(h.codename,
                              style: labelStyle(
                                  color: AppColors.textFaint,
                                  size: 10,
                                  spacing: 1.4)),
                          const SizedBox(height: 4),
                          Text(h.name.toUpperCase(),
                              style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Row(children: [
                            StatusPill(
                                text: 'ACTIVE SIGNAL', color: AppColors.success)
                          ]),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const SectionLabel('STATUS PANEL'),
                const SizedBox(height: 10),
                HudPanel(
                  child: Column(
                    children: [
                      _row('STATUS', h.status.label, h.status.color),
                      _divider(),
                      _row('SIGNAL', '${h.signal.round()}%', h.accent),
                      _divider(),
                      _row('REGION', h.region, AppColors.coolWhite),
                      _divider(),
                      _row('THREAT', h.threat.label, h.threat.color),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const SectionLabel('INTELLIGENCE'),
                const SizedBox(height: 10),
                HudPanel(
                  child: Column(
                    children: [
                      _row('LAST SIGHTING', timeAgo(h.lastSighting),
                          AppColors.textPrimary),
                      _divider(),
                      _row('CURRENT MOVEMENT', 'TRACKING',
                          AppColors.tacticalBlue),
                      _divider(),
                      _row('ACTIVITY INDEX', h.activity, AppColors.textPrimary),
                      _divider(),
                      _row('MISSION STATUS', h.missionStatus, AppColors.gold),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const SectionLabel('RECENT SIGHTINGS'),
                const SizedBox(height: 10),
                HudPanel(
                  padding:
                      const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
                  child: recentSightings.isEmpty
                      ? const EmptyState(
                          title: 'NO RECENT SIGHTINGS',
                          subtitle: 'NO ACTIVITY LOGGED YET FOR THIS HERO.')
                      : Column(
                          children: [
                            for (final s in recentSightings)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  children: [
                                    StatusPill(
                                        text: s.status.label,
                                        color: s.status.color),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(s.location,
                                          style: labelStyle(
                                              color: AppColors.textPrimary,
                                              size: 11,
                                              spacing: 0.5)),
                                    ),
                                    Text(clock(s.time),
                                        style: labelStyle(
                                            color: AppColors.textFaint,
                                            size: 10,
                                            spacing: 0.4)),
                                  ],
                                ),
                              ),
                          ],
                        ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: TacticalButton(
                        label: 'VIEW ON MAP',
                        icon: Icons.map_outlined,
                        onPressed: () {
                          engine.focusRegion(GeoPoint(h.x, h.y));
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TacticalButton(
                        label: 'FOLLOW SIGNAL',
                        primary: false,
                        icon: Icons.notifications_active_outlined,
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: AppColors.panel,
                              content: Text(
                                  'NOW FOLLOWING ${h.name.toUpperCase()}',
                                  style: labelStyle(
                                      color: AppColors.textPrimary,
                                      size: 11,
                                      spacing: 0.6)),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _divider() => Container(
      height: 1,
      color: AppColors.divider,
      margin: const EdgeInsets.symmetric(vertical: 2));

  Widget _row(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: labelStyle(
                  color: AppColors.textSecondary, size: 10.5, spacing: 1)),
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 12.5, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// =====================================================================
// ACTIVITY SCREEN
// =====================================================================

class ActivityScreen extends StatelessWidget {
  final AvengersFinderEngine engine;
  const ActivityScreen({super.key, required this.engine});

  @override
  Widget build(BuildContext context) {
    final list = engine.sightings.take(60).toList();
    return SafeArea(
      child: list.isEmpty
          ? const EmptyState(
              title: 'NO ACTIVITY YET',
              subtitle: 'THE FEED WILL POPULATE AS SIGNALS ARE DETECTED.')
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final s = list[i];
                return InkWell(
                  onTap: () {
                    final h = engine.heroes
                        .where((h) => h.id == s.heroId)
                        .firstOrNull;
                    if (h != null) {
                      engine.selectHero(h.id);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) =>
                                HeroDetailScreen(engine: engine, heroId: h.id)),
                      );
                    }
                  },
                  child: HudPanel(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 14),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 42,
                          child: Text(clock(s.time),
                              style: labelStyle(
                                  color: AppColors.textFaint,
                                  size: 10,
                                  spacing: 0.4)),
                        ),
                        const SizedBox(width: 10),
                        StatusPill(text: s.status.label, color: s.status.color),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  '${s.heroName} signal detected'.toUpperCase(),
                                  style: labelStyle(
                                      color: AppColors.textPrimary,
                                      size: 11,
                                      spacing: 0.4),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 2),
                              Text(s.location,
                                  style: labelStyle(
                                      color: AppColors.textFaint,
                                      size: 9.5,
                                      spacing: 0.4,
                                      weight: FontWeight.w400)),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded,
                            color: AppColors.textFaint, size: 18),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// =====================================================================
// EVENTS SCREEN + DETAIL
// =====================================================================

class EventsScreen extends StatelessWidget {
  final AvengersFinderEngine engine;
  const EventsScreen({super.key, required this.engine});

  @override
  Widget build(BuildContext context) {
    final list = engine.events;
    return SafeArea(
      child: list.isEmpty
          ? const EmptyState(
              title: 'NO EVENTS LOGGED',
              subtitle: 'THE NETWORK HAS NOT DETECTED ANY EVENTS YET.')
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final e = list[i];
                final color = e.type == EventType.anomaly
                    ? MarkerKind.anomaly.color
                    : MarkerKind.event.color;
                return InkWell(
                  onTap: () {
                    engine.selectEvent(e.id);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) =>
                              EventDetailScreen(engine: engine, eventId: e.id)),
                    );
                  },
                  child: HudPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            StatusPill(text: e.type.label, color: color),
                            const Spacer(),
                            StatusPill(
                                text: e.status.label, color: e.status.color),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(e.title,
                            style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined,
                                size: 13, color: AppColors.textFaint),
                            const SizedBox(width: 4),
                            Text(e.location,
                                style: labelStyle(
                                    color: AppColors.textSecondary,
                                    size: 10,
                                    spacing: 0.4,
                                    weight: FontWeight.w400)),
                            const SizedBox(width: 12),
                            const Icon(Icons.schedule,
                                size: 13, color: AppColors.textFaint),
                            const SizedBox(width: 4),
                            Text(clock(e.time),
                                style: labelStyle(
                                    color: AppColors.textSecondary,
                                    size: 10,
                                    spacing: 0.4,
                                    weight: FontWeight.w400)),
                          ],
                        ),
                        if (e.relatedHeroes.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(e.relatedHeroes.join(' · ').toUpperCase(),
                              style: labelStyle(
                                  color: AppColors.textFaint,
                                  size: 9,
                                  spacing: 0.4)),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class EventDetailScreen extends StatelessWidget {
  final AvengersFinderEngine engine;
  final String eventId;
  const EventDetailScreen(
      {super.key, required this.engine, required this.eventId});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        final e = engine.events.where((e) => e.id == eventId).firstOrNull;
        if (e == null) {
          return Scaffold(
            backgroundColor: AppColors.bg,
            appBar: AppBar(backgroundColor: AppColors.bg),
            body: const EmptyState(
                title: 'EVENT DATA UNAVAILABLE',
                subtitle: 'RECALIBRATING NETWORK...'),
          );
        }
        final color = e.type == EventType.anomaly
            ? MarkerKind.anomaly.color
            : MarkerKind.event.color;
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.bg,
            elevation: 0,
            title: Text('EVENT DETAILS',
                style: labelStyle(
                    color: AppColors.textPrimary, size: 13, spacing: 1.5)),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                StatusPill(text: e.type.label, color: color),
                const SizedBox(height: 12),
                Text(e.title,
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                HudPanel(
                  child: Column(
                    children: [
                      _row('LOCATION', e.location, AppColors.coolWhite),
                      _divider(),
                      _row('TIME', clock(e.time), AppColors.textPrimary),
                      _divider(),
                      _row('STATUS', e.status.label, e.status.color),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const SectionLabel('RELATED HEROES'),
                const SizedBox(height: 10),
                if (e.relatedHeroes.isEmpty)
                  const HudPanel(
                      child: Text('NO HEROES DIRECTLY LINKED TO THIS EVENT.',
                          style: TextStyle(
                              color: AppColors.textFaint, fontSize: 11)))
                else
                  HudPanel(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: e.relatedHeroes
                          .map((n) => StatusPill(
                              text: n.toUpperCase(),
                              color: AppColors.tacticalBlue))
                          .toList(),
                    ),
                  ),
                const SizedBox(height: 20),
                const SectionLabel('INTELLIGENCE SUMMARY'),
                const SizedBox(height: 10),
                HudPanel(
                  child: Text(e.summary,
                      style: labelStyle(
                          color: AppColors.textSecondary,
                          size: 11.5,
                          spacing: 0.4,
                          weight: FontWeight.w400)),
                ),
                const SizedBox(height: 22),
                TacticalButton(
                  label: 'VIEW ON MAP',
                  icon: Icons.map_outlined,
                  onPressed: () {
                    engine.focusRegion(GeoPoint(e.x, e.y));
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _divider() => Container(
      height: 1,
      color: AppColors.divider,
      margin: const EdgeInsets.symmetric(vertical: 2));

  Widget _row(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: labelStyle(
                  color: AppColors.textSecondary, size: 10.5, spacing: 1)),
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 12.5, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// =====================================================================
// MESSAGES SCREEN + DETAIL
// =====================================================================

class MessagesScreen extends StatelessWidget {
  final AvengersFinderEngine engine;
  const MessagesScreen({super.key, required this.engine});

  @override
  Widget build(BuildContext context) {
    final list = engine.messages;
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Row(
              children: [
                SectionLabel('MESSAGE CENTER'),
                const Spacer(),
                if (engine.unreadMessageCount > 0)
                  InkWell(
                    onTap: engine.markAllRead,
                    child: Text('MARK ALL READ',
                        style: labelStyle(
                            color: AppColors.tacticalBlue,
                            size: 9.5,
                            spacing: 0.6)),
                  ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const EmptyState(
                    title: 'INBOX EMPTY',
                    subtitle: 'NO INTELLIGENCE REPORTS RECEIVED YET.')
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final m = list[i];
                      return InkWell(
                        onTap: () {
                          engine.markMessageRead(m.id);
                          Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => MessageDetailScreen(
                                    engine: engine, messageId: m.id)),
                          );
                        },
                        child: HudPanel(
                          borderColor: m.read
                              ? AppColors.panelBorder
                              : m.priority.color.withOpacity(0.5),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.only(right: 12),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: m.read
                                      ? Colors.transparent
                                      : m.priority.color,
                                  border: m.read
                                      ? Border.all(color: AppColors.panelBorder)
                                      : null,
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(m.title,
                                              style: labelStyle(
                                                color: m.read
                                                    ? AppColors.textSecondary
                                                    : AppColors.textPrimary,
                                                size: 11.5,
                                                spacing: 1,
                                              )),
                                        ),
                                        Text(timeAgo(m.time),
                                            style: labelStyle(
                                                color: AppColors.textFaint,
                                                size: 9,
                                                spacing: 0.3)),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    Text(m.body,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: labelStyle(
                                            color: AppColors.textFaint,
                                            size: 10,
                                            spacing: 0.3,
                                            weight: FontWeight.w400)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class MessageDetailScreen extends StatelessWidget {
  final AvengersFinderEngine engine;
  final String messageId;
  const MessageDetailScreen(
      {super.key, required this.engine, required this.messageId});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        final m = engine.messages.where((m) => m.id == messageId).firstOrNull;
        if (m == null) {
          return Scaffold(
            backgroundColor: AppColors.bg,
            appBar: AppBar(backgroundColor: AppColors.bg),
            body: const EmptyState(
                title: 'MESSAGE UNAVAILABLE',
                subtitle: 'THIS MESSAGE MAY HAVE BEEN CLEARED.'),
          );
        }
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.bg,
            elevation: 0,
            title: Text(m.title,
                style: labelStyle(
                    color: AppColors.textPrimary, size: 13, spacing: 1.5)),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    StatusPill(text: m.priority.label, color: m.priority.color),
                    const SizedBox(width: 10),
                    Text(clock(m.time),
                        style: labelStyle(
                            color: AppColors.textFaint,
                            size: 10,
                            spacing: 0.6)),
                  ],
                ),
                const SizedBox(height: 14),
                Text('FROM: ${m.sender}',
                    style: labelStyle(
                        color: AppColors.textSecondary,
                        size: 10.5,
                        spacing: 1)),
                const SizedBox(height: 18),
                HudPanel(
                  child: Text(m.body,
                      style: labelStyle(
                          color: AppColors.textPrimary,
                          size: 12.5,
                          spacing: 0.3,
                          weight: FontWeight.w400)),
                ),
                if (m.relatedLocation != null) ...[
                  const SizedBox(height: 16),
                  HudPanel(
                    child: Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            color: AppColors.textFaint, size: 15),
                        const SizedBox(width: 8),
                        Text('RELATED LOCATION: ${m.relatedLocation}',
                            style: labelStyle(
                                color: AppColors.textSecondary,
                                size: 10.5,
                                spacing: 0.6)),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                Row(
                  children: [
                    if (m.relatedLocation != null || m.relatedEventId != null)
                      Expanded(
                        child: TacticalButton(
                          label: 'VIEW ON MAP',
                          icon: Icons.map_outlined,
                          onPressed: () {
                            final pt = m.relatedLocation != null
                                ? _cityPoint(m.relatedLocation!)
                                : const GeoPoint(0.5, 0.4);
                            engine.focusRegion(pt);
                            Navigator.pop(context);
                          },
                        ),
                      ),
                    if (m.relatedLocation != null || m.relatedEventId != null)
                      const SizedBox(width: 10),
                    Expanded(
                      child: TacticalButton(
                        label: 'CLOSE',
                        primary: false,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ],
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
// SETTINGS SCREEN
// =====================================================================

class SettingsScreen extends StatelessWidget {
  final AvengersFinderEngine engine;
  const SettingsScreen({super.key, required this.engine});

  Widget _divider() => Container(
      height: 1,
      color: AppColors.divider,
      margin: const EdgeInsets.symmetric(vertical: 4));

  Widget _switchRow(String label, bool value, ValueChanged<bool> onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style:
                labelStyle(color: AppColors.textPrimary, size: 12, spacing: 1)),
        Switch(
            value: value, onChanged: onChanged, activeColor: AppColors.crimson),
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
              style: labelStyle(
                  color: AppColors.textSecondary, size: 10.5, spacing: 1)),
          Text(value,
              style: labelStyle(
                  color: AppColors.textPrimary,
                  size: 10.5,
                  spacing: 0.4,
                  weight: FontWeight.w700)),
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
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.bg,
            elevation: 0,
            title: Text('SETTINGS',
                style: labelStyle(
                    color: AppColors.textPrimary, size: 13, spacing: 1.5)),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SectionLabel('SYSTEM PREFERENCES'),
                const SizedBox(height: 14),
                HudPanel(
                  child: Column(
                    children: [
                      _switchRow('SOUND', s.soundOn,
                          (v) => engine.updateSettings((s) => s.soundOn = v)),
                      _divider(),
                      _switchRow('HAPTICS', s.hapticsOn,
                          (v) => engine.updateSettings((s) => s.hapticsOn = v)),
                      _divider(),
                      _switchRow(
                          'ANIMATIONS',
                          s.animationsOn,
                          (v) =>
                              engine.updateSettings((s) => s.animationsOn = v)),
                      _divider(),
                      _switchRow(
                          'REDUCED MOTION',
                          s.reducedMotion,
                          (v) => engine
                              .updateSettings((s) => s.reducedMotion = v)),
                      _divider(),
                      _switchRow('HUD EFFECTS', s.hudGlowOn,
                          (v) => engine.updateSettings((s) => s.hudGlowOn = v)),
                      _divider(),
                      _switchRow(
                          'AUTO CENTER',
                          s.autoCenter,
                          (v) =>
                              engine.updateSettings((s) => s.autoCenter = v)),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                HudPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('SIMULATION SPEED',
                          style: labelStyle(
                              color: AppColors.textSecondary,
                              size: 11,
                              spacing: 1)),
                      Slider(
                        value: s.simulationSpeed,
                        min: 0.5,
                        max: 2.0,
                        divisions: 6,
                        activeColor: AppColors.crimson,
                        inactiveColor: AppColors.panelBorder,
                        label: '${s.simulationSpeed.toStringAsFixed(1)}x',
                        onChanged: engine.setSimulationSpeed,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: TacticalButton(
                      label: 'RESET SIMULATION',
                      primary: false,
                      onPressed: engine.resetSimulation),
                ),
                const SizedBox(height: 26),
                const SectionLabel('SYSTEM'),
                const SizedBox(height: 12),
                HudPanel(
                  child: Column(
                    children: [
                      _infoRow('VERSION', '1.0.0'),
                      _divider(),
                      _infoRow('DIAGNOSTICS',
                          engine.classifiedUnlocked ? 'UNLOCKED' : 'LOCKED'),
                    ],
                  ),
                ),
                if (engine.classifiedUnlocked) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: TacticalButton(
                      label: 'OPEN DIAGNOSTICS',
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => DebugPanel(engine: engine)),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'TAP THE SYSTEM TITLE 7x TO UNLOCK DIAGNOSTICS',
                      textAlign: TextAlign.center,
                      style: labelStyle(
                          color: AppColors.textFaint, size: 9, spacing: 0.6),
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
// CLASSIFIED SCREEN
// =====================================================================

class ClassifiedScreen extends StatefulWidget {
  final AvengersFinderEngine engine;
  const ClassifiedScreen({super.key, required this.engine});

  @override
  State<ClassifiedScreen> createState() => _ClassifiedScreenState();
}

class _ClassifiedScreenState extends State<ClassifiedScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final engine = widget.engine;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Text('CLASSIFIED NETWORK',
            style: labelStyle(color: AppColors.gold, size: 13, spacing: 2)),
      ),
      body: AnimatedBuilder(
        animation: Listenable.merge([engine, _controller]),
        builder: (context, _) {
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                    painter: _GlitchScanPainter(phase: _controller.value)),
              ),
              SafeArea(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    HudPanel(
                      borderColor: AppColors.gold.withOpacity(0.4),
                      child: Column(
                        children: [
                          _row('ACCESS LEVEL', 'OMEGA', AppColors.gold),
                          _divider(),
                          _row(
                              'UNKNOWN SIGNALS',
                              '${engine.events.where((e) => e.type == EventType.anomaly).length}',
                              AppColors.crimson),
                          _divider(),
                          _row(
                              'UNIDENTIFIED EVENTS',
                              '${engine.events.where((e) => e.status == EventStatus.monitoring).length}',
                              AppColors.tacticalBlue),
                          _divider(),
                          _row(
                              'OFF-WORLD TRANSMISSIONS',
                              '${engine.events.where((e) => e.location == 'Deep Space').length}',
                              AppColors.blueGlow),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const SectionLabel('CLASSIFIED INTELLIGENCE',
                        color: AppColors.gold),
                    const SizedBox(height: 10),
                    for (final e in engine.events.where((e) =>
                        e.type == EventType.anomaly ||
                        e.location == 'Deep Space'))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: HudPanel(
                          borderColor: AppColors.gold.withOpacity(0.25),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.title,
                                  style: const TextStyle(
                                      color: AppColors.gold,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 6),
                              Text(e.summary,
                                  style: labelStyle(
                                      color: AppColors.textSecondary,
                                      size: 10.5,
                                      spacing: 0.3,
                                      weight: FontWeight.w400)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _divider() => Container(
      height: 1,
      color: AppColors.divider,
      margin: const EdgeInsets.symmetric(vertical: 2));

  Widget _row(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: labelStyle(
                  color: AppColors.textSecondary, size: 10.5, spacing: 1)),
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 13, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _GlitchScanPainter extends CustomPainter {
  final double phase;
  _GlitchScanPainter({required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.gold.withOpacity(0.04);
    final y = size.height * phase;
    canvas.drawRect(Rect.fromLTWH(0, y, size.width, 2),
        paint..color = AppColors.gold.withOpacity(0.12));
  }

  @override
  bool shouldRepaint(covariant _GlitchScanPainter oldDelegate) =>
      oldDelegate.phase != phase;
}

// =====================================================================
// DEBUG / DIAGNOSTICS PANEL
// =====================================================================

class DebugPanel extends StatelessWidget {
  final AvengersFinderEngine engine;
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
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.bg,
            elevation: 0,
            title: Text('DIAGNOSTICS',
                style: labelStyle(
                    color: AppColors.textPrimary, size: 13, spacing: 2)),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SectionLabel('SIMULATION CONTROL'),
                const SizedBox(height: 12),
                _btn('SPAWN HERO SIGNAL', engine.debugSpawnHeroSignal),
                _btn(
                    'SPAWN MULTIPLE SIGNALS', engine.debugSpawnMultipleSignals),
                _btn('TRIGGER EVENT', engine.debugTriggerEvent),
                _btn('TRIGGER ANOMALY', engine.debugTriggerAnomaly),
                _btn('TRIGGER GLOBAL ALERT', engine.debugTriggerGlobalAlert),
                _btn('TRIGGER OFF-WORLD SIGNAL',
                    engine.debugTriggerOffWorldSignal),
                _btn('MOVE SELECTED HERO', engine.debugMoveSelectedHero),
                _btn('CLEAR ALL', engine.debugClearAll),
                _btn('RESET SIMULATION', engine.resetSimulation),
                const SizedBox(height: 20),
                const SectionLabel('SET SIGNAL STRENGTH'),
                const SizedBox(height: 12),
                HudPanel(
                  child: Column(
                    children: [
                      for (final h in engine.heroes.take(6))
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(h.name.toUpperCase(),
                                    style: labelStyle(
                                        color: AppColors.textPrimary,
                                        size: 10.5,
                                        spacing: 0.6)),
                              ),
                              Expanded(
                                flex: 2,
                                child: Slider(
                                  value: h.signal,
                                  min: 0,
                                  max: 100,
                                  activeColor: h.accent,
                                  inactiveColor: AppColors.panelBorder,
                                  onChanged: (v) =>
                                      engine.debugSetSignalStrength(h.id, v),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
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
