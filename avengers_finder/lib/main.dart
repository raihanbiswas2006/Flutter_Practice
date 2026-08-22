import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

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

  static const mapTacticalTint = Color(0xFF13202B);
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

enum EventType { appearance, mission, emergency, training, anomaly, cityLevel, global }

enum EventStatus { active, monitoring, resolved }

enum ThreatLevel { low, medium, high, critical }

enum MessagePriority { normal, high, classified }

/// WORLD = full global view. CITY = focused regional view. FOLLOW = camera
/// is actively tracking a followed hero's simulated movement.
enum MapMode { world, city, follow }

enum MarkerKind { hero, confirmed, rumored, event, anomaly }

enum HeroSortMode { signal, recent, name, activity }

enum MapStyleMode { dark, tactical }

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

extension MapModeX on MapMode {
  String get label => switch (this) {
        MapMode.world => 'WORLD',
        MapMode.city => 'CITY',
        MapMode.follow => 'FOLLOW',
      };
}

extension HeroSortModeX on HeroSortMode {
  String get label => switch (this) {
        HeroSortMode.signal => 'SIGNAL',
        HeroSortMode.recent => 'RECENT',
        HeroSortMode.name => 'NAME',
        HeroSortMode.activity => 'ACTIVITY',
      };
}

// =====================================================================
// GEOGRAPHY
// =====================================================================
//
// The app now uses real latitude/longitude for map placement. Hero
// locations remain a fictional/simulated intelligence feed — this is a
// geography-accurate MAP, not a claim about real Avengers sightings.

class CityRef {
  final String name;
  final LatLng point;
  final bool fictional;
  const CityRef(this.name, this.point, {this.fictional = false});
}

/// Seeded city references. Real cities use their real coordinates.
/// Fictional MCU locations (Wakanda, Sokovia) use a plausible real-world
/// reference point purely so they can be placed on the map; "Deep Space"
/// uses a fixed placeholder point representing a satellite uplink station.
const List<CityRef> kCities = [
  CityRef('New York', LatLng(40.7128, -74.0060)),
  CityRef('Washington', LatLng(38.9072, -77.0369)),
  CityRef('London', LatLng(51.5074, -0.1278)),
  CityRef('Paris', LatLng(48.8566, 2.3522)),
  CityRef('Berlin', LatLng(52.5200, 13.4050)),
  CityRef('Oslo', LatLng(59.9139, 10.7522)),
  CityRef('Tokyo', LatLng(35.6762, 139.6503)),
  CityRef('Mumbai', LatLng(19.0760, 72.8777)),
  CityRef('Cairo', LatLng(30.0444, 31.2357)),
  CityRef('Sydney', LatLng(-33.8688, 151.2093)),
  CityRef('Queens', LatLng(40.7282, -73.7949)),
  CityRef('Brooklyn', LatLng(40.6782, -73.9442)),
  CityRef('Wakanda', LatLng(-1.9441, 29.8739), fictional: true),
  CityRef('Sokovia', LatLng(44.7866, 20.4489), fictional: true),
  CityRef('Deep Space', LatLng(78.2232, 15.6267), fictional: true),
];

CityRef cityRef(String name) =>
    kCities.firstWhere((c) => c.name == name, orElse: () => kCities.first);

LatLng cityPoint(String name) => cityRef(name).point;

/// Reference locations for the simulated "current user" position. Using a
/// picklist avoids requesting real GPS permission for what is a fictional
/// simulation.
const List<CityRef> kReferenceCities = [
  CityRef('New York', LatLng(40.7128, -74.0060)),
  CityRef('London', LatLng(51.5074, -0.1278)),
  CityRef('Tokyo', LatLng(35.6762, 139.6503)),
  CityRef('Washington', LatLng(38.9072, -77.0369)),
];

const LatLng kWorldCenter = LatLng(20.0, 10.0);
const double kWorldZoom = 2.4;

double _deg2rad(double deg) => deg * pi / 180;

/// Great-circle distance between two coordinates, in kilometers.
double haversineKm(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371.0;
  final dLat = _deg2rad(lat2 - lat1);
  final dLon = _deg2rad(lon2 - lon1);
  final a = sin(dLat / 2) * sin(dLat / 2) +
      cos(_deg2rad(lat1)) * cos(_deg2rad(lat2)) * sin(dLon / 2) * sin(dLon / 2);
  final c = 2 * atan2(sqrt(a), sqrt(1 - a));
  return r * c;
}

String formatDistance(double km) {
  if (km < 1) return '${(km * 1000).round()} M';
  if (km < 10) return '${km.toStringAsFixed(1)} KM';
  return '${km.round()} KM';
}

// =====================================================================
// MODELS
// =====================================================================

class HeroProfile {
  final String id;
  final String name;
  final String codename;
  final Color accent; // primary hero-specific accent color
  final Color secondaryAccent;
  final int avatarSeed;
  String region;
  double latitude;
  double longitude;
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
    required this.secondaryAccent,
    required this.avatarSeed,
    required this.region,
    required this.latitude,
    required this.longitude,
    required this.signal,
    required this.status,
    required this.threat,
    required this.activity,
    required this.missionStatus,
    required this.lastSighting,
  });

  LatLng get location => LatLng(latitude, longitude);

  /// Deterministic portrait-style headshot. If this ever fails to load,
  /// callers must fall back to hero initials inside the accent ring.
  String get avatarUrl => 'https://i.pravatar.cc/300?img=$avatarSeed';

  String get initials {
    final parts = name.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.length == 1) return parts.first.substring(0, min(2, parts.first.length)).toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}

class Sighting {
  final String id;
  final String heroId;
  final String heroName;
  final Color accent;
  final String location;
  final double latitude;
  final double longitude;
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
    required this.latitude,
    required this.longitude,
    required this.time,
    required this.status,
    required this.confidence,
    required this.source,
  });

  LatLng get point => LatLng(latitude, longitude);
}

class FinderEvent {
  final String id;
  final String title;
  final EventType type;
  final String location;
  final double latitude;
  final double longitude;
  EventStatus status;
  final DateTime time;
  final List<String> relatedHeroes;
  final String summary;

  FinderEvent({
    required this.id,
    required this.title,
    required this.type,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.time,
    required this.relatedHeroes,
    required this.summary,
  });

  LatLng get point => LatLng(latitude, longitude);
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
  bool followModeEnabled = true;
  double simulationSpeed = 1.0;
  MapStyleMode mapStyle = MapStyleMode.dark;
}

class AlertBanner {
  final String id;
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  final int priority; // lower = more urgent (0 = classified ... 4 = normal signal)
  final DateTime createdAt;
  final String? heroId;
  final String? eventId;
  AlertBanner({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
    this.priority = 4,
    DateTime? createdAt,
    this.heroId,
    this.eventId,
  }) : createdAt = createdAt ?? DateTime.now();
}

// =====================================================================
// SEED DATA — CENTRALIZED HERO IDENTITY (color + avatar per hero)
// =====================================================================
//
// Every hero's color identity is defined exactly once, here, and reused
// everywhere (list rows, map markers, profile screens, filters, buttons).

const List<(Color, Color)> _heroPalette = [
  (Color(0xFFE23B3B), Color(0xFFE8B23D)), // Iron Man — red / gold
  (Color(0xFF3E6FE0), Color(0xFFC7CDD6)), // Captain America — blue / white
  (Color(0xFF4FA6FF), Color(0xFFB9E1FF)), // Thor — electric blue
  (Color(0xFF3DDC84), Color(0xFF1F7A46)), // Hulk — green
  (Color(0xFFD81E3F), Color(0xFF1A1A1A)), // Black Widow — crimson
  (Color(0xFF8A5CF6), Color(0xFF4B2E91)), // Hawkeye — violet
  (Color(0xFFE23BD0), Color(0xFF7A1FA0)), // Scarlet Witch — magenta
  (Color(0xFFD8A94A), Color(0xFF3DDC84)), // Vision — gold / green
  (Color(0xFFE0263F), Color(0xFF3E6FE0)), // Spider-Man — red / blue
  (Color(0xFF7A4FE0), Color(0xFF2D2350)), // Black Panther — violet
  (Color(0xFFE8792F), Color(0xFF6B1FA0)), // Doctor Strange — orange
  (Color(0xFFD8433D), Color(0xFF8A2E2E)), // Ant-Man — red
  (Color(0xFFD8A94A), Color(0xFF3E6FE0)), // Captain Marvel — gold / blue
  (Color(0xFF9E2B2B), Color(0xFF1F3A5F)), // Falcon — dark red / blue
  (Color(0xFF6D8AA8), Color(0xFF2E3B47)), // Winter Soldier — steel blue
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

  // ---------------- notification queue ------------------------------
  // activeAlert: the single alert currently shown in the bounded overlay.
  // alertQueue: alerts waiting their turn (never rendered as full cards).
  // alertHistory: recent alerts (for the Alert Center), newest first.
  AlertBanner? activeAlert;
  final List<AlertBanner> alertQueue = [];
  final List<AlertBanner> alertHistory = [];
  Timer? _activeAlertTimer;
  final Set<Timer> _pendingAlertTimers = {};
  final Map<String, DateTime> _recentAlertKeys = {};
  int _pendingProcessingCount = 0;
  String statusLine = 'SIMULATION NETWORK ONLINE';

  static const int _maxQueue = 8;
  static const int _maxHistory = 10;
  static const Duration _alertDisplayDuration = Duration(milliseconds: 5500);
  static const Duration _duplicateWindow = Duration(seconds: 4);

  // ---------------- map / camera state (persists across tab switches) ----
  MapMode mapMode = MapMode.world;
  LatLng mapCenter = kWorldCenter;
  double mapZoom = kWorldZoom;
  int cameraRequestId = 0; // bumped to request an animated camera move

  // ---------------- follow system ----------------
  final Set<String> followedHeroIds = {};
  String? followingHeroId;

  // ---------------- simulated reference location (no GPS permission) -----
  String referenceCityName = 'New York';
  double referenceLatitude = 40.7128;
  double referenceLongitude = -74.0060;

  // ---------------- filters / search / sort ----------------
  Set<MarkerKind> activeFilters = MarkerKind.values.toSet();
  final Set<String> heroNameFilters = {}; // empty == all heroes shown
  bool filterActiveOnly = false;
  bool filterFollowedOnly = false;
  String searchQuery = '';
  HeroSortMode heroSort = HeroSortMode.signal;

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
  int get activeHeroCount => heroes.where((h) => h.status != SignalStatus.dormant).length;
  int get confirmedSightingCount => sightings.where((s) => s.status == SightingStatus.confirmed).length;
  int get activeEventCount => events.where((e) => e.status == EventStatus.active).length;
  int get anomalyCount => events.where((e) => e.type == EventType.anomaly).length;
  int get unreadMessageCount => messages.where((m) => !m.read).length;

  List<HeroProfile> get sortedActiveSignals {
    final list = heroes.where((h) => h.status != SignalStatus.dormant).toList();
    list.sort((a, b) => b.signal.compareTo(a.signal));
    return list;
  }

  List<HeroProfile> get sortedHeroList {
    final list = heroes.toList();
    switch (heroSort) {
      case HeroSortMode.signal:
        list.sort((a, b) => b.signal.compareTo(a.signal));
        break;
      case HeroSortMode.recent:
        list.sort((a, b) => b.lastSighting.compareTo(a.lastSighting));
        break;
      case HeroSortMode.name:
        list.sort((a, b) => a.name.compareTo(b.name));
        break;
      case HeroSortMode.activity:
        const order = {'HIGH': 0, 'MEDIUM': 1, 'LOW': 2};
        list.sort((a, b) => (order[a.activity] ?? 3).compareTo(order[b.activity] ?? 3));
        break;
    }
    return list;
  }

  /// Heroes sorted by distance from the simulated reference location.
  List<({HeroProfile hero, double km})> get nearbyHeroes {
    final list = heroes
        .map((h) => (hero: h, km: haversineKm(referenceLatitude, referenceLongitude, h.latitude, h.longitude)))
        .toList();
    list.sort((a, b) => a.km.compareTo(b.km));
    return list;
  }

  HeroProfile? get selectedHero =>
      selectedHeroId == null ? null : heroes.where((h) => h.id == selectedHeroId).firstOrNull;

  FinderEvent? get selectedEvent =>
      selectedEventId == null ? null : events.where((e) => e.id == selectedEventId).firstOrNull;

  double distanceToReference(double lat, double lon) =>
      haversineKm(referenceLatitude, referenceLongitude, lat, lon);

  bool isFollowing(String heroId) => followedHeroIds.contains(heroId);

  bool _matchesFilters(HeroProfile h) {
    if (!activeFilters.contains(MarkerKind.hero)) return false;
    if (heroNameFilters.isNotEmpty && !heroNameFilters.contains(h.id)) return false;
    if (filterActiveOnly && h.status == SignalStatus.dormant) return false;
    if (filterFollowedOnly && !followedHeroIds.contains(h.id)) return false;
    if (searchQuery.isNotEmpty &&
        !h.name.toLowerCase().contains(searchQuery.toLowerCase()) &&
        !h.region.toLowerCase().contains(searchQuery.toLowerCase())) {
      return false;
    }
    return true;
  }

  List<HeroProfile> get visibleHeroMarkers => heroes.where(_matchesFilters).toList();

  bool _eventMatchesFilter(FinderEvent e) {
    final kind = e.type == EventType.anomaly ? MarkerKind.anomaly : MarkerKind.event;
    if (!activeFilters.contains(kind)) return false;
    if (searchQuery.isNotEmpty &&
        !e.title.toLowerCase().contains(searchQuery.toLowerCase()) &&
        !e.location.toLowerCase().contains(searchQuery.toLowerCase())) {
      return false;
    }
    return true;
  }

  List<FinderEvent> get visibleEventMarkers => events.where(_eventMatchesFilter).toList();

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

  List<Sighting> get visibleSightingMarkers =>
      sightings.where(_sightingMatchesFilter).toList().reversed.take(14).toList();

  bool isKindVisible(MarkerKind k) => activeFilters.contains(k);

  void setKindVisible(MarkerKind k, bool visible) {
    if (visible) {
      activeFilters.add(k);
    } else {
      activeFilters.remove(k);
    }
    notifyListeners();
  }

  bool get showSightings =>
      activeFilters.contains(MarkerKind.confirmed) || activeFilters.contains(MarkerKind.rumored);

  void setShowSightings(bool v) {
    if (v) {
      activeFilters.addAll([MarkerKind.confirmed, MarkerKind.rumored]);
    } else {
      activeFilters.remove(MarkerKind.confirmed);
      activeFilters.remove(MarkerKind.rumored);
    }
    notifyListeners();
  }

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
      final pt = cityPoint(region);
      final jitterLat = (_rng.nextDouble() - 0.5) * 0.6;
      final jitterLon = (_rng.nextDouble() - 0.5) * 0.6;
      final signal = 35 + _rng.nextInt(60).toDouble();
      final palette = _heroPalette[i % _heroPalette.length];
      heroes.add(HeroProfile(
        id: 'HERO-${1000 + i}',
        name: name,
        codename: codename,
        accent: palette.$1,
        secondaryAccent: palette.$2,
        avatarSeed: 1 + (i * 4) % 70,
        region: region,
        latitude: (pt.latitude + jitterLat).clamp(-85.0, 85.0),
        longitude: (pt.longitude + jitterLon).clamp(-179.0, 179.0),
        signal: signal,
        status: signal > 60
            ? SignalStatus.active
            : (signal > 30 ? SignalStatus.weak : SignalStatus.dormant),
        threat: ThreatLevel.values[_rng.nextInt(ThreatLevel.values.length)],
        activity: ['HIGH', 'MEDIUM', 'LOW'][_rng.nextInt(3)],
        missionStatus: ['STANDBY', 'DEPLOYED', 'PATROL', 'RECON'][_rng.nextInt(4)],
        lastSighting: DateTime.now().subtract(Duration(minutes: _rng.nextInt(180))),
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
          latitude: h.latitude + (_rng.nextDouble() - 0.5) * 0.3,
          longitude: h.longitude + (_rng.nextDouble() - 0.5) * 0.3,
          time: DateTime.now().subtract(Duration(minutes: _rng.nextInt(600))),
          status: SightingStatus.values[_rng.nextInt(3)], // confirmed / rumored / unverified
          confidence: 55 + _rng.nextInt(45).toDouble(),
          source: ['SATELLITE', 'FIELD AGENT', 'CIVILIAN REPORT', 'DRONE SWEEP'][_rng.nextInt(4)],
        ),
      );
    }

    // initial events
    events.add(FinderEvent(
      id: _nextId('EVT'),
      title: 'AVENGERS ACTIVITY SPIKE',
      type: EventType.cityLevel,
      location: 'London',
      latitude: cityPoint('London').latitude,
      longitude: cityPoint('London').longitude,
      status: EventStatus.active,
      time: DateTime.now().subtract(const Duration(minutes: 42)),
      relatedHeroes: ['Hawkeye', 'Vision'],
      summary: 'Coordinated hero signals detected converging near central London. Cause under review.',
    ));
    events.add(FinderEvent(
      id: _nextId('EVT'),
      title: 'EMERGENCY RESPONSE DEPLOYED',
      type: EventType.emergency,
      location: 'New York',
      latitude: cityPoint('New York').latitude,
      longitude: cityPoint('New York').longitude,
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
      latitude: cityPoint('Deep Space').latitude,
      longitude: cityPoint('Deep Space').longitude,
      status: EventStatus.monitoring,
      time: DateTime.now().subtract(const Duration(hours: 5)),
      relatedHeroes: ['Captain Marvel'],
      summary: 'Unclassified energy reading picked up outside standard orbit range.',
    ));

    // initial messages
    messages.add(IntelligenceMessage(
      id: _nextId('MSG'),
      title: 'SYSTEM ALERT',
      priority: MessagePriority.high,
      time: DateTime.now().subtract(const Duration(minutes: 12)),
      sender: 'FINDER NETWORK',
      body: 'A new confirmed signal has been logged on the global grid. Review the Finder map for details.',
      relatedLocation: 'New York',
    ));
    messages.add(IntelligenceMessage(
      id: _nextId('MSG'),
      title: 'INTELLIGENCE UPDATE',
      priority: MessagePriority.normal,
      time: DateTime.now().subtract(const Duration(hours: 1)),
      sender: 'REGIONAL DESK',
      body: 'Activity has increased across the Eastern network. Signal density remains within normal range.',
      relatedLocation: 'New York',
    ));
    messages.add(IntelligenceMessage(
      id: _nextId('MSG'),
      title: 'CLASSIFIED',
      priority: MessagePriority.classified,
      time: DateTime.now().subtract(const Duration(hours: 3)),
      sender: 'OMEGA DESK',
      body: 'An unknown energy signature has been logged outside standard orbit parameters. Access restricted pending review.',
      relatedEventId: events.last.id,
    ));
    messages.add(IntelligenceMessage(
      id: _nextId('MSG'),
      title: 'MISSION UPDATE',
      priority: MessagePriority.normal,
      time: DateTime.now().subtract(const Duration(hours: 6)),
      sender: 'FIELD COMMAND',
      body: 'Multiple hero signals are converging near a single coordinate. Monitoring for further movement.',
      read: true,
    ));
  }

  // ---------------- simulation loop ----------------

  int _scaled(int ms) => (ms / settings.simulationSpeed).round().clamp(200, 20000);

  void _startLoop() {
    _timer?.cancel();
    // Slightly slower base cadence than before (was 1500ms) so new signals
    // feel less instantaneous / more deliberate, without harming general
    // responsiveness of the rest of the UI.
    _timer = Timer.periodic(Duration(milliseconds: _scaled(1900)), (_) => _tick());
  }

  void restartLoop() => _startLoop();

  void _tick() {
    for (final h in heroes) {
      if (h.status == SignalStatus.dormant && _rng.nextDouble() > 0.05) continue;

      final delta = (_rng.nextDouble() * 14 - 7);
      h.signal = (h.signal + delta).clamp(5, 100);
      h.status = h.signal > 60
          ? SignalStatus.active
          : (h.signal > 25 ? SignalStatus.weak : SignalStatus.dormant);

      if (_rng.nextDouble() < 0.35) {
        // Small real-world degree increments so markers visibly glide
        // rather than teleport.
        h.latitude = (h.latitude + (_rng.nextDouble() * 0.6 - 0.3)).clamp(-85.0, 85.0);
        h.longitude = (h.longitude + (_rng.nextDouble() * 0.6 - 0.3)).clamp(-179.0, 179.0);
      }

      if (_rng.nextDouble() < 0.16) {
        h.lastSighting = DateTime.now();
        _addSighting(h);
      }

      if (followingHeroId == h.id && mapMode == MapMode.follow && settings.autoCenter && settings.followModeEnabled) {
        mapCenter = h.location;
        _bumpCamera();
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
        latitude: h.latitude + (_rng.nextDouble() - 0.5) * 0.05,
        longitude: h.longitude + (_rng.nextDouble() - 0.5) * 0.05,
        time: DateTime.now(),
        status: status,
        confidence: 50 + _rng.nextInt(50).toDouble(),
        source: ['SATELLITE', 'FIELD AGENT', 'CIVILIAN REPORT', 'DRONE SWEEP'][_rng.nextInt(4)],
      ),
    );
    if (sightings.length > 200) sightings.removeRange(200, sightings.length);

    if (status == SightingStatus.confirmed && _rng.nextDouble() < 0.3) {
      _pushAlert(
        title: 'NEW SIGNAL',
        subtitle: '${h.name.toUpperCase()} DETECTED',
        color: h.accent,
        icon: Icons.podcasts_rounded,
        heroId: h.id,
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
    final related = (heroes..shuffle(_rng)).take(1 + _rng.nextInt(2)).map((h) => h.name).toList();
    final evt = FinderEvent(
      id: _nextId('EVT'),
      title: '${type.label} REPORTED',
      type: type,
      location: city.name,
      latitude: city.point.latitude,
      longitude: city.point.longitude,
      status: EventStatus.active,
      time: DateTime.now(),
      relatedHeroes: related,
      summary: 'Simulated ${type.label.toLowerCase()} logged near ${city.name}.',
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
        body: '${type.label} logged near ${city.name}. Related signals: ${related.join(', ')}.',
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

  int _priorityFor(String title) {
    final t = title.toUpperCase();
    if (t.contains('CLASSIFIED')) return 0;
    if (t.contains('CRITICAL') || t.contains('HIGH')) return 1;
    if (t.contains('GLOBAL')) return 2;
    if (t.contains('ANOMALY') || t.contains('OFF-WORLD') || t.contains('UNKNOWN')) return 3;
    return 4;
  }

  /// Queues a notification. By default there is a small "processing" delay
  /// before it becomes visible (more cinematic, and lets the simulation
  /// avoid firing a flood of instant alerts). Duplicate title+subtitle
  /// pairs within [_duplicateWindow] are suppressed. Pass [immediate] for
  /// alerts that are the direct result of a user action (e.g. classified
  /// unlock) so the user still gets instant feedback.
  void _pushAlert({
    required String title,
    required String subtitle,
    required Color color,
    required IconData icon,
    String? heroId,
    String? eventId,
    bool immediate = false,
  }) {
    final key = '$title|$subtitle';
    final now = DateTime.now();
    final lastSame = _recentAlertKeys[key];
    if (lastSame != null && now.difference(lastSame) < _duplicateWindow) {
      return; // duplicate suppressed
    }
    _recentAlertKeys[key] = now;

    void emit() {
      final alert = AlertBanner(
        id: _nextId('ALT'),
        title: title,
        subtitle: subtitle,
        color: color,
        icon: icon,
        priority: _priorityFor(title),
        heroId: heroId,
        eventId: eventId,
      );

      alertHistory.insert(0, alert);
      if (alertHistory.length > _maxHistory) {
        alertHistory.removeRange(_maxHistory, alertHistory.length);
      }

      if (activeAlert == null) {
        _showAlert(alert);
      } else {
        alertQueue.add(alert);
        alertQueue.sort((a, b) {
          final p = a.priority.compareTo(b.priority);
          return p != 0 ? p : a.createdAt.compareTo(b.createdAt);
        });
        if (alertQueue.length > _maxQueue) {
          // Drop the lowest-priority (highest number), oldest overflow item.
          alertQueue.removeAt(alertQueue.length - 1);
        }
      }
      notifyListeners();
    }

    if (immediate) {
      emit();
      return;
    }

    // Brief "verifying signal" delay so notifications feel like real
    // events rather than instant simulation ticks.
    _pendingProcessingCount++;
    statusLine = _processingPhraseFor(title);
    notifyListeners();
    final delay = Duration(milliseconds: 500 + _rng.nextInt(1000));
    late final Timer pendingTimer;
    pendingTimer = Timer(delay, () {
      _pendingAlertTimers.remove(pendingTimer);
      _pendingProcessingCount = max(0, _pendingProcessingCount - 1);
      if (_pendingProcessingCount == 0) {
        statusLine = 'SIMULATION NETWORK ONLINE';
      }
      emit();
    });
    _pendingAlertTimers.add(pendingTimer);
  }

  String _processingPhraseFor(String title) {
    final t = title.toUpperCase();
    if (t.contains('ANOMALY') || t.contains('OFF-WORLD') || t.contains('UNKNOWN')) return 'VERIFYING SIGNAL...';
    if (t.contains('GLOBAL')) return 'CROSS-REFERENCING GRID...';
    return 'ANALYZING SIGNAL...';
  }

  void _showAlert(AlertBanner alert) {
    activeAlert = alert;
    _haptic(); // fires exactly once per alert that actually becomes visible
    _activeAlertTimer?.cancel();
    _activeAlertTimer = Timer(_alertDisplayDuration, _advanceAlertQueue);
  }

  void _advanceAlertQueue() {
    activeAlert = null;
    if (alertQueue.isNotEmpty) {
      final next = alertQueue.removeAt(0);
      _showAlert(next);
    }
    notifyListeners();
  }

  /// Manually dismiss the currently visible alert (user tap on close).
  void dismissActiveAlert() {
    if (activeAlert == null) return;
    _activeAlertTimer?.cancel();
    _advanceAlertQueue();
  }

  void _clearAllAlerts() {
    _activeAlertTimer?.cancel();
    _activeAlertTimer = null;
    for (final t in _pendingAlertTimers) {
      t.cancel();
    }
    _pendingAlertTimers.clear();
    activeAlert = null;
    alertQueue.clear();
    alertHistory.clear();
    _recentAlertKeys.clear();
    _pendingProcessingCount = 0;
    statusLine = 'SIMULATION NETWORK ONLINE';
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
        immediate: true, // direct result of the user's tap — no processing delay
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
      h.latitude = (city.point.latitude + (_rng.nextDouble() - 0.5) * 0.4).clamp(-85.0, 85.0);
      h.longitude = (city.point.longitude + (_rng.nextDouble() - 0.5) * 0.4).clamp(-179.0, 179.0);
      h.signal = 85 + _rng.nextInt(15).toDouble();
      h.status = SignalStatus.active;
      h.region = city.name;
    }
    final evt = FinderEvent(
      id: _nextId('EVT'),
      title: 'MULTIPLE HERO SIGNALS CONVERGING',
      type: EventType.global,
      location: city.name,
      latitude: city.point.latitude,
      longitude: city.point.longitude,
      status: EventStatus.active,
      time: DateTime.now(),
      relatedHeroes: chosen.map((h) => h.name).toList(),
      summary: 'Several independent hero signals have converged on a single coordinate near ${city.name}.',
    );
    events.insert(0, evt);
    _pushAlert(
      title: 'GLOBAL EVENT',
      subtitle: 'MULTIPLE HERO SIGNALS',
      color: AppColors.tacticalBlue,
      icon: Icons.hub_rounded,
      eventId: evt.id,
    );
    notifyListeners();
  }

  void triggerGlobalEnergySpike() {
    final evt = FinderEvent(
      id: _nextId('EVT'),
      title: 'GLOBAL ENERGY SPIKE',
      type: EventType.global,
      location: 'Multiple Regions',
      latitude: 15,
      longitude: 10,
      status: EventStatus.active,
      time: DateTime.now(),
      relatedHeroes: const [],
      summary: 'A simultaneous energy spike has been detected across several monitoring stations worldwide.',
    );
    events.insert(0, evt);
    _pushAlert(
      title: 'GLOBAL EVENT',
      subtitle: 'ENERGY SPIKE DETECTED',
      color: AppColors.gold,
      icon: Icons.flash_on_rounded,
      eventId: evt.id,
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
      latitude: city.point.latitude,
      longitude: city.point.longitude,
      status: EventStatus.monitoring,
      time: DateTime.now(),
      relatedHeroes: const [],
      summary: 'An unidentified signal pattern has appeared near ${city.name}. Origin unknown.',
    );
    events.insert(0, evt);
    _pushAlert(
      title: 'ANOMALY',
      subtitle: 'UNKNOWN SIGNAL DETECTED',
      color: AppColors.goldGlow,
      icon: Icons.warning_amber_rounded,
      eventId: evt.id,
    );
    notifyListeners();
  }

  void triggerOffWorldTransmission() {
    final city = cityRef('Deep Space');
    final evt = FinderEvent(
      id: _nextId('EVT'),
      title: 'OFF-WORLD TRANSMISSION',
      type: EventType.anomaly,
      location: 'Deep Space',
      latitude: city.point.latitude,
      longitude: city.point.longitude,
      status: EventStatus.monitoring,
      time: DateTime.now(),
      relatedHeroes: const ['Captain Marvel'],
      summary: 'A transmission of non-terrestrial origin has been intercepted by the satellite grid.',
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
        body: 'Off-world transmission intercepted. Analysis in progress. Access restricted.',
        relatedEventId: evt.id,
      ),
    );
    _pushAlert(
      title: 'ANOMALY',
      subtitle: 'OFF-WORLD SIGNAL',
      color: AppColors.blueGlow,
      icon: Icons.satellite_alt_rounded,
      eventId: evt.id,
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

  void setFilterActiveOnly(bool v) {
    filterActiveOnly = v;
    notifyListeners();
  }

  void setFilterFollowedOnly(bool v) {
    filterFollowedOnly = v;
    notifyListeners();
  }

  void setHeroSort(HeroSortMode m) {
    heroSort = m;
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

  // ---------------- map / camera control ----------------

  void _bumpCamera() => cameraRequestId++;

  void focusOnLatLng(LatLng point, {double zoom = 9, MapMode mode = MapMode.city}) {
    mapCenter = point;
    mapZoom = zoom;
    mapMode = mode;
    if (mode != MapMode.follow) followingHeroId = null;
    _bumpCamera();
    notifyListeners();
  }

  void centerMap() {
    mapMode = MapMode.world;
    mapCenter = kWorldCenter;
    mapZoom = kWorldZoom;
    followingHeroId = null;
    _bumpCamera();
    notifyListeners();
  }

  void zoomIn() {
    mapZoom = (mapZoom + 1).clamp(2.0, 16.0);
    _bumpCamera();
    notifyListeners();
  }

  void zoomOut() {
    mapZoom = (mapZoom - 1).clamp(2.0, 16.0);
    _bumpCamera();
    notifyListeners();
  }

  /// Called by the map widget after a user drag/pinch gesture. Keeps
  /// engine state in sync without re-triggering an animated camera jump,
  /// and cancels follow mode per the "manual pan disables follow" rule.
  void notifyManualPan(LatLng center, double zoom) {
    mapCenter = center;
    mapZoom = zoom;
    if (mapMode == MapMode.follow) {
      mapMode = MapMode.city;
      followingHeroId = null;
    }
  }

  void toggleFollow(String heroId) {
    if (followedHeroIds.contains(heroId)) {
      followedHeroIds.remove(heroId);
      if (followingHeroId == heroId) {
        followingHeroId = null;
        if (mapMode == MapMode.follow) mapMode = MapMode.city;
      }
    } else {
      followedHeroIds.add(heroId);
      followingHeroId = heroId;
      if (settings.autoCenter && settings.followModeEnabled) {
        final h = heroes.where((h) => h.id == heroId).firstOrNull;
        if (h != null) {
          mapCenter = h.location;
          mapZoom = max(mapZoom, 8);
          mapMode = MapMode.follow;
          _bumpCamera();
        }
      }
    }
    notifyListeners();
  }

  void setReferenceCity(String name) {
    final c = kReferenceCities.firstWhere((c) => c.name == name, orElse: () => kReferenceCities.first);
    referenceCityName = c.name;
    referenceLatitude = c.point.latitude;
    referenceLongitude = c.point.longitude;
    notifyListeners();
  }

  void cycleReferenceCity() {
    final idx = kReferenceCities.indexWhere((c) => c.name == referenceCityName);
    final next = kReferenceCities[(idx + 1) % kReferenceCities.length];
    setReferenceCity(next.name);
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
    _clearAllAlerts();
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
    h.latitude = city.point.latitude;
    h.longitude = city.point.longitude;
    h.region = city.name;
    notifyListeners();
  }

  void debugSpawnHeroAtCity() {
    final h = heroes[_rng.nextInt(heroes.length)];
    final city = kCities[_rng.nextInt(kCities.length - 1)];
    h.latitude = city.point.latitude;
    h.longitude = city.point.longitude;
    h.region = city.name;
    h.signal = 90 + _rng.nextInt(10).toDouble();
    h.status = SignalStatus.active;
    h.lastSighting = DateTime.now();
    _addSighting(h);
    notifyListeners();
  }

  void debugFollowSelectedHero() {
    final id = selectedHeroId ?? heroes.first.id;
    toggleFollow(id);
  }

  void resetSimulation() {
    heroes.clear();
    sightings.clear();
    events.clear();
    messages.clear();
    _clearAllAlerts();
    followedHeroIds.clear();
    followingHeroId = null;
    _titleTaps = 0;
    _seed();
    centerMap();
    restartLoop();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _activeAlertTimer?.cancel();
    for (final t in _pendingAlertTimers) {
      t.cancel();
    }
    _pendingAlertTimers.clear();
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
  const SectionLabel(this.text, {super.key, this.color = AppColors.textSecondary});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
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
                Icon(icon, size: 15, color: primary ? accent : AppColors.textSecondary),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: labelStyle(
                    color: primary ? AppColors.textPrimary : AppColors.textSecondary,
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

/// Portrait-style hero avatar: a circular headshot inside a hero-colored
/// ring, with a deterministic initials + gradient fallback so the UI never
/// shows a broken-image icon (offline, network failure, etc). This is the
/// single source of hero visual identity — reused across every screen and
/// the map markers.
class HeroEmblem extends StatelessWidget {
  final HeroProfile hero;
  final double size;
  final bool showStatusDot;
  const HeroEmblem({super.key, required this.hero, this.size = 44, this.showStatusDot = false});

  Widget _fallback() {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [hero.accent.withOpacity(0.55), hero.secondaryAccent.withOpacity(0.35)],
        ),
      ),
      child: Center(
        child: Text(
          hero.initials,
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.32,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ring = Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.045),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: SweepGradient(colors: [hero.accent, hero.secondaryAccent, hero.accent]),
      ),
      child: ClipOval(
        child: Container(
          color: AppColors.panelAlt,
          child: Image.network(
            hero.avatarUrl,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) => progress == null ? child : _fallback(),
            errorBuilder: (context, error, stack) => _fallback(),
          ),
        ),
      ),
    );

    if (!showStatusDot) return ring;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        ring,
        Positioned(
          right: -1,
          bottom: -1,
          child: Container(
            width: size * 0.26,
            height: size * 0.26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: hero.status.color,
              border: Border.all(color: AppColors.bg, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  const EmptyState({super.key, required this.title, required this.subtitle, this.icon = Icons.wifi_tethering_off});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(icon, color: AppColors.textFaint, size: 34),
          const SizedBox(height: 14),
          Text(title, style: labelStyle(color: AppColors.textSecondary, size: 13, spacing: 2)),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: labelStyle(color: AppColors.textFaint, size: 11, spacing: 0.5, weight: FontWeight.w400),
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
// REAL-WORLD MAP (flutter_map + OpenStreetMap/CARTO dark tiles)
// =====================================================================

class _MapMarkerData {
  final String id;
  final MarkerKind kind;
  final LatLng point;
  final Color color;
  final String label;
  final bool selected;
  final bool pulsing;
  final VoidCallback onTap;
  final HeroProfile? hero;
  final FinderEvent? event;
  _MapMarkerData({
    required this.id,
    required this.kind,
    required this.point,
    required this.color,
    required this.label,
    required this.selected,
    required this.pulsing,
    required this.onTap,
    this.hero,
    this.event,
  });
}

class _MarkerCluster {
  final LatLng center;
  final List<_MapMarkerData> items;
  _MarkerCluster(this.center, this.items);
}

/// Groups markers of the same kind that fall within a zoom-relative
/// distance of each other, so overlapping signals in the same city remain
/// selectable instead of stacking into an unusable pile.
List<_MarkerCluster> _clusterMarkers(List<_MapMarkerData> items, double zoom) {
  final eps = (6.0 / pow(2, zoom - 2)).clamp(0.03, 10.0);
  final remaining = items.toList();
  final clusters = <_MarkerCluster>[];
  while (remaining.isNotEmpty) {
    final first = remaining.removeAt(0);
    final group = [first];
    remaining.removeWhere((m) {
      if (m.kind != first.kind) return false;
      final d = sqrt(pow(m.point.latitude - first.point.latitude, 2) +
          pow(m.point.longitude - first.point.longitude, 2));
      if (d < eps) {
        group.add(m);
        return true;
      }
      return false;
    });
    final avgLat = group.map((g) => g.point.latitude).reduce((a, b) => a + b) / group.length;
    final avgLon = group.map((g) => g.point.longitude).reduce((a, b) => a + b) / group.length;
    clusters.add(_MarkerCluster(LatLng(avgLat, avgLon), group));
  }
  return clusters;
}

class FinderMap extends StatefulWidget {
  final AvengersFinderEngine engine;
  final void Function({HeroProfile? hero, FinderEvent? event}) onSelect;
  const FinderMap({super.key, required this.engine, required this.onSelect});

  @override
  State<FinderMap> createState() => _FinderMapState();
}

class _FinderMapState extends State<FinderMap> with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  late int _lastCameraRequestId;
  AnimationController? _cameraAnim;
  bool _tilesFailed = false;

  @override
  void initState() {
    super.initState();
    _lastCameraRequestId = widget.engine.cameraRequestId;
  }

  @override
  void dispose() {
    _cameraAnim?.dispose();
    super.dispose();
  }

  (LatLng, double) _currentCamera() {
    try {
      final camera = _mapController.camera;
      return (camera.center, camera.zoom);
    } catch (_) {
      return (widget.engine.mapCenter, widget.engine.mapZoom);
    }
  }

  void _animateCamera(LatLng dest, double destZoom) {
    final (startCenter, startZoom) = _currentCamera();
    _cameraAnim?.dispose();
    final controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
    _cameraAnim = controller;
    final curve = CurvedAnimation(parent: controller, curve: Curves.easeInOutCubic);
    controller.addListener(() {
      final t = curve.value;
      final lat = startCenter.latitude + (dest.latitude - startCenter.latitude) * t;
      final lon = startCenter.longitude + (dest.longitude - startCenter.longitude) * t;
      final zoom = startZoom + (destZoom - startZoom) * t;
      try {
        _mapController.move(LatLng(lat, lon), zoom);
      } catch (_) {}
    });
    controller.forward();
  }

  void _openClusterPicker(BuildContext context, _MarkerCluster cluster) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _ClusterPickerSheet(cluster: cluster),
    );
  }

  @override
  Widget build(BuildContext context) {
    final engine = widget.engine;

    if (engine.cameraRequestId != _lastCameraRequestId) {
      _lastCameraRequestId = engine.cameraRequestId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _animateCamera(engine.mapCenter, engine.mapZoom);
      });
    }

    final markers = <_MapMarkerData>[
      for (final h in engine.visibleHeroMarkers)
        _MapMarkerData(
          id: h.id,
          kind: MarkerKind.hero,
          point: h.location,
          color: h.status == SignalStatus.dormant ? AppColors.textFaint : h.accent,
          label: h.name,
          selected: h.id == engine.selectedHeroId,
          pulsing: h.status == SignalStatus.active,
          onTap: () => widget.onSelect(hero: h),
          hero: h,
        ),
      for (final e in engine.visibleEventMarkers)
        _MapMarkerData(
          id: e.id,
          kind: e.type == EventType.anomaly ? MarkerKind.anomaly : MarkerKind.event,
          point: e.point,
          color: e.type == EventType.anomaly ? MarkerKind.anomaly.color : MarkerKind.event.color,
          label: e.title,
          selected: e.id == engine.selectedEventId,
          pulsing: e.status == EventStatus.active || e.type == EventType.anomaly,
          onTap: () => widget.onSelect(event: e),
          event: e,
        ),
      for (final s in engine.visibleSightingMarkers)
        _MapMarkerData(
          id: s.id,
          kind: s.status == SightingStatus.confirmed ? MarkerKind.confirmed : MarkerKind.rumored,
          point: s.point,
          color: s.status.color,
          label: '${s.heroName} sighting',
          selected: false,
          pulsing: false,
          onTap: () {},
        ),
    ];

    final clusters = _clusterMarkers(markers, engine.mapZoom);

    return Stack(
      fit: StackFit.expand,
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: engine.mapCenter,
            initialZoom: engine.mapZoom,
            minZoom: 2,
            maxZoom: 17,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
            onPositionChanged: (camera, hasGesture) {
              if (hasGesture) {
                engine.notifyManualPan(camera.center, camera.zoom);
              }
            },
            onTap: (_, __) => widget.onSelect(),
          ),
          children: [
            TileLayer(
              urlTemplate: engine.settings.mapStyle == MapStyleMode.dark
                  ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png'
                  : 'https://{s}.basemaps.cartocdn.com/dark_nolabels/{z}/{x}/{y}{r}.png',
              subdomains: const ['a', 'b', 'c', 'd'],
              userAgentPackageName: 'com.avengersfinder.app',
              maxZoom: 19,
              errorTileCallback: (tile, error, stackTrace) {
                if (mounted && !_tilesFailed) setState(() => _tilesFailed = true);
              },
            ),
            MarkerLayer(
              markers: [
                for (final cluster in clusters)
                  Marker(
                    point: cluster.center,
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    child: cluster.items.length == 1
                        ? _SingleMapMarker(data: cluster.items.first)
                        : _ClusterMapMarker(
                            cluster: cluster,
                            onTap: () => _openClusterPicker(context, cluster),
                          ),
                  ),
              ],
            ),
          ],
        ),
        if (engine.settings.mapStyle == MapStyleMode.tactical)
          IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [Colors.transparent, AppColors.mapTacticalTint.withOpacity(0.35)],
                  radius: 1.1,
                ),
              ),
            ),
          ),
        Positioned(
          left: 10,
          bottom: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: AppColors.bg.withOpacity(0.7), borderRadius: BorderRadius.circular(6)),
            child: Text(
              '© OpenStreetMap contributors © CARTO',
              style: labelStyle(color: AppColors.textFaint, size: 7.5, spacing: 0.2, weight: FontWeight.w400),
            ),
          ),
        ),
        if (_tilesFailed)
          Positioned.fill(
            child: Container(
              color: AppColors.bg.withOpacity(0.92),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off_rounded, color: AppColors.textFaint, size: 30),
                    const SizedBox(height: 10),
                    Text('MAP CONNECTION UNAVAILABLE', style: labelStyle(color: AppColors.textSecondary, size: 11, spacing: 1.2)),
                    const SizedBox(height: 4),
                    Text(
                      'SIGNALS ARE STILL AVAILABLE',
                      textAlign: TextAlign.center,
                      style: labelStyle(color: AppColors.textFaint, size: 9.5, spacing: 0.6, weight: FontWeight.w400),
                    ),
                    const SizedBox(height: 14),
                    TacticalButton(
                      label: 'RETRY',
                      primary: false,
                      onPressed: () {
                        setState(() => _tilesFailed = false);
                        try {
                          final (c, z) = _currentCamera();
                          _mapController.move(c, z);
                        } catch (_) {}
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ClusterPickerSheet extends StatelessWidget {
  final _MarkerCluster cluster;
  const _ClusterPickerSheet({required this.cluster});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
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
                decoration: BoxDecoration(color: AppColors.panelBorder, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            SectionLabel('${cluster.items.length} SIGNALS AT THIS LOCATION'),
            const SizedBox(height: 12),
            for (final item in cluster.items)
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                  item.onTap();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    children: [
                      Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: item.color)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(item.label.toUpperCase(), style: labelStyle(color: AppColors.textPrimary, size: 11.5, spacing: 0.6)),
                      ),
                      Text(item.kind.label, style: labelStyle(color: AppColors.textFaint, size: 9, spacing: 0.5)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SingleMapMarker extends StatelessWidget {
  final _MapMarkerData data;
  const _SingleMapMarker({required this.data});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: data.onTap,
      behavior: HitTestBehavior.translucent,
      child: switch (data.kind) {
        MarkerKind.hero => _HeroMapMarker(data: data),
        MarkerKind.event || MarkerKind.anomaly => _EventMapMarker(data: data),
        MarkerKind.confirmed || MarkerKind.rumored => _SightingMapMarker(data: data),
      },
    );
  }
}

class _HeroMapMarker extends StatefulWidget {
  final _MapMarkerData data;
  const _HeroMapMarker({required this.data});

  @override
  State<_HeroMapMarker> createState() => _HeroMapMarkerState();
}

class _HeroMapMarkerState extends State<_HeroMapMarker> with SingleTickerProviderStateMixin {
  AnimationController? _pulse;

  @override
  void initState() {
    super.initState();
    if (widget.data.pulsing) {
      _pulse = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
    }
  }

  @override
  void dispose() {
    _pulse?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    final size = d.selected ? 44.0 : 34.0;
    return SizedBox(
      width: 64,
      height: 64,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (_pulse != null)
            AnimatedBuilder(
              animation: _pulse!,
              builder: (context, _) {
                final t = _pulse!.value;
                return Container(
                  width: size + t * 26,
                  height: size + t * 26,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: d.color.withOpacity(0.18 * (1 - t))),
                );
              },
            ),
          if (d.selected)
            Container(
              width: size + 8,
              height: size + 8,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: d.color, width: 2)),
            ),
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: d.color, width: 2),
              boxShadow: [BoxShadow(color: d.color.withOpacity(0.5), blurRadius: 6)],
            ),
            child: ClipOval(
              child: d.hero != null
                  ? Image.network(
                      d.hero!.avatarUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.panelAlt,
                        child: Center(
                          child: Text(
                            d.hero!.initials,
                            style: TextStyle(color: Colors.white, fontSize: size * 0.32, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    )
                  : Container(color: d.color),
            ),
          ),
        ],
      ),
    );
  }
}

class _EventMapMarker extends StatefulWidget {
  final _MapMarkerData data;
  const _EventMapMarker({required this.data});

  @override
  State<_EventMapMarker> createState() => _EventMapMarkerState();
}

class _EventMapMarkerState extends State<_EventMapMarker> with SingleTickerProviderStateMixin {
  AnimationController? _pulse;

  @override
  void initState() {
    super.initState();
    if (widget.data.pulsing) {
      _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();
    }
  }

  @override
  void dispose() {
    _pulse?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    final size = d.selected ? 22.0 : 16.0;
    final isAnomaly = d.kind == MarkerKind.anomaly;
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (_pulse != null)
            AnimatedBuilder(
              animation: _pulse!,
              builder: (context, _) {
                final t = _pulse!.value;
                return Container(
                  width: size + t * 20,
                  height: size + t * 20,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: d.color.withOpacity(0.16 * (1 - t))),
                );
              },
            ),
          Transform.rotate(
            angle: pi / 4,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: d.color,
                border: Border.all(color: Colors.black.withOpacity(0.4)),
                boxShadow: isAnomaly ? [BoxShadow(color: d.color.withOpacity(0.6), blurRadius: 8)] : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SightingMapMarker extends StatelessWidget {
  final _MapMarkerData data;
  const _SightingMapMarker({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: data.color.withOpacity(0.75),
        border: Border.all(color: Colors.black.withOpacity(0.3)),
      ),
    );
  }
}

class _ClusterMapMarker extends StatelessWidget {
  final _MarkerCluster cluster;
  final VoidCallback onTap;
  const _ClusterMapMarker({required this.cluster, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = cluster.items.first.color;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.translucent,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.bg.withOpacity(0.9),
          border: Border.all(color: color, width: 2),
        ),
        child: Center(
          child: Text('${cluster.items.length}', style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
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

class _BootScreenState extends State<BootScreen> with SingleTickerProviderStateMixin {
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
                        border: Border.all(color: AppColors.crimson, width: 1.5),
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
                        style: labelStyle(color: AppColors.textFaint, size: 9, spacing: 1.4)),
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
  bool shouldRepaint(covariant _BootGridPainter oldDelegate) => oldDelegate.progress != progress;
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
                'TRACK HERO ACTIVITY WORLDWIDE ON A REAL MAP.',
                textAlign: TextAlign.center,
                style: labelStyle(color: AppColors.textSecondary, size: 12, spacing: 1.4),
              ),
              const SizedBox(height: 36),
              Row(
                children: [
                  Expanded(child: _featureChip('LIVE SIGNALS', AppColors.crimson)),
                  const SizedBox(width: 10),
                  Expanded(child: _featureChip('SIGHTINGS', AppColors.tacticalBlue)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _featureChip('ACTIVE EVENTS', AppColors.gold)),
                  const SizedBox(width: 10),
                  Expanded(child: _featureChip('CLASSIFIED INTEL', AppColors.coolWhite)),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: TacticalButton(label: 'START FINDER', onPressed: onStart, icon: Icons.travel_explore_rounded),
              ),
              const SizedBox(height: 16),
              Text(
                'INTERACT WITH THE MAP TO EXPLORE ACTIVE SIGNALS',
                textAlign: TextAlign.center,
                style: labelStyle(color: AppColors.textFaint, size: 9.5, spacing: 1),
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
          Text(label, style: labelStyle(color: AppColors.textSecondary, size: 9.5, spacing: 0.8),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget labelText(String text, {double size = 11, double spacing = 1}) =>
      Text(text, style: labelStyle(color: AppColors.textFaint, size: size, spacing: spacing));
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
        return BootScreen(onComplete: () => setState(() => _stage = _FlowStage.welcome));
      case _FlowStage.welcome:
        return WelcomeScreen(onStart: () => setState(() => _stage = _FlowStage.main));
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
                    decoration: const BoxDecoration(color: AppColors.crimson, shape: BoxShape.circle),
                  ),
                  Text(_titles[_tab], style: labelStyle(color: AppColors.textPrimary, size: 14, spacing: 3)),
                ],
              ),
            ),
            actions: [
              if (engine.classifiedUnlocked)
                IconButton(
                  icon: const Icon(Icons.security_rounded, color: AppColors.gold, size: 20),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => ClassifiedScreen(engine: engine)),
                  ),
                ),
              IconButton(
                icon: const Icon(Icons.settings_outlined, color: AppColors.textSecondary, size: 20),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => SettingsScreen(engine: engine)),
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Real layout space (not a floating overlay): this pushes the
              // screen content down by exactly the alert's height instead of
              // covering it, which is the only way to *guarantee* the search
              // bar / map / map controls are never obstructed. It collapses
              // to zero height automatically when there's no active alert.
              AnimatedSize(
                duration: engine.settings.reducedMotion ? const Duration(milliseconds: 1) : const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                alignment: Alignment.topCenter,
                child: LiveAlertOverlay(
                  engine: engine,
                  onOpenTarget: (heroId, eventId) {
                    if (heroId != null) engine.selectHero(heroId);
                    if (eventId != null) engine.selectEvent(eventId);
                    if ((heroId != null || eventId != null) && _tab != 0) {
                      setState(() => _tab = 0);
                    }
                  },
                ),
              ),
              Expanded(child: IndexedStack(index: _tab, children: screens)),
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
                                    color: selected ? AppColors.crimson : AppColors.textFaint),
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
                                      constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                                      child: Text(
                                        '$badge',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(color: Colors.white, fontSize: 8),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(_titles[i],
                                style: labelStyle(
                                  color: selected ? AppColors.crimson : AppColors.textFaint,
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

// =====================================================================
// LIVE ALERT OVERLAY — bounded, single-alert notification system
// =====================================================================
//
// Replaces the old vertical-Column alert stack (which could grow tall
// enough to cover the search bar / map). This overlay has a strict
// maximum footprint: one compact card, plus an optional "+N MORE
// ALERTS" chip beneath it. Everything else queues silently.

class LiveAlertOverlay extends StatelessWidget {
  final AvengersFinderEngine engine;
  final void Function(String? heroId, String? eventId) onOpenTarget;
  const LiveAlertOverlay({super.key, required this.engine, required this.onOpenTarget});

  void _openAlertCenter(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => AlertCenterSheet(engine: engine, onOpenTarget: onOpenTarget),
    );
  }

  @override
  Widget build(BuildContext context) {
    final alert = engine.activeAlert;
    final queued = engine.alertQueue.length;
    final reduced = engine.settings.reducedMotion;
    final duration = reduced ? const Duration(milliseconds: 1) : const Duration(milliseconds: 300);

    // Sits in normal layout flow now (see MainShell), so it never overlaps
    // anything below it — it just pushes content down while visible and
    // collapses back to zero height when dismissed. The maxHeight is still
    // capped defensively so a single card + chip can never grow unbounded.
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 108),
      child: Padding(
        padding: alert == null ? EdgeInsets.zero : const EdgeInsets.fromLTRB(14, 4, 14, 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnimatedSwitcher(
              duration: duration,
              transitionBuilder: (child, anim) {
                if (reduced) return child;
                final slide = Tween<Offset>(begin: const Offset(0, -0.22), end: Offset.zero).animate(anim);
                return SlideTransition(position: slide, child: FadeTransition(opacity: anim, child: child));
              },
              child: alert == null
                  ? const SizedBox.shrink(key: ValueKey('no-alert'))
                  : _LiveAlertCard(
                      key: ValueKey(alert.id),
                      alert: alert,
                      onDismiss: engine.dismissActiveAlert,
                      onTap: (alert.heroId != null || alert.eventId != null)
                          ? () => onOpenTarget(alert.heroId, alert.eventId)
                          : null,
                    ),
            ),
            if (alert != null && queued > 0) ...[
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.center,
                child: _MoreAlertsChip(count: queued, onTap: () => _openAlertCenter(context)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LiveAlertCard extends StatelessWidget {
  final AlertBanner alert;
  final VoidCallback onDismiss;
  final VoidCallback? onTap;
  const _LiveAlertCard({super.key, required this.alert, required this.onDismiss, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.panel.withOpacity(0.97),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: alert.color.withOpacity(0.6)),
            boxShadow: [BoxShadow(color: alert.color.withOpacity(0.25), blurRadius: 12)],
          ),
          child: Row(
            children: [
              Icon(alert.icon, color: alert.color, size: 15),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(alert.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: labelStyle(color: alert.color, size: 10, spacing: 1.2)),
                    Text(alert.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: labelStyle(color: AppColors.textSecondary, size: 9.5, spacing: 0.5, weight: FontWeight.w400)),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: onDismiss,
                child: const Padding(
                  padding: EdgeInsets.all(2),
                  child: Icon(Icons.close_rounded, color: AppColors.textFaint, size: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoreAlertsChip extends StatelessWidget {
  final int count;
  final VoidCallback onTap;
  const _MoreAlertsChip({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.bg.withOpacity(0.85),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.panelBorder),
          ),
          child: Text('+$count MORE ALERT${count == 1 ? '' : 'S'}',
              style: labelStyle(color: AppColors.textSecondary, size: 8.5, spacing: 1)),
        ),
      ),
    );
  }
}

// =====================================================================
// ALERT CENTER — compact queued/history sheet (not the Messages screen)
// =====================================================================

class AlertCenterSheet extends StatefulWidget {
  final AvengersFinderEngine engine;
  final void Function(String? heroId, String? eventId) onOpenTarget;
  const AlertCenterSheet({super.key, required this.engine, required this.onOpenTarget});

  @override
  State<AlertCenterSheet> createState() => _AlertCenterSheetState();
}

class _AlertCenterSheetState extends State<AlertCenterSheet> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    // Refresh the "X sec ago" labels while the sheet is open.
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inSeconds < 60) return '${d.inSeconds} sec ago';
    if (d.inMinutes < 60) return '${d.inMinutes} min ago';
    return '${d.inHours} hr ago';
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.engine.alertHistory; // newest first
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.85,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.bgAlt,
            borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
            border: Border(top: BorderSide(color: AppColors.panelBorder)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(color: AppColors.panelBorder, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const SizedBox(width: 16),
                  Text('ALERT CENTER', style: labelStyle(color: AppColors.textPrimary, size: 12, spacing: 2)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppColors.textFaint, size: 18),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 4),
                ],
              ),
              const Divider(color: AppColors.divider, height: 1),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Text('NO ALERTS YET', style: labelStyle(color: AppColors.textFaint, size: 10.5, spacing: 1)),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: items.length,
                        itemBuilder: (context, i) {
                          final a = items[i];
                          final tappable = a.heroId != null || a.eventId != null;
                          return InkWell(
                            onTap: tappable
                                ? () {
                                    Navigator.of(context).pop();
                                    widget.onOpenTarget(a.heroId, a.eventId);
                                  }
                                : null,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(color: a.color, shape: BoxShape.circle),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(a.title, style: labelStyle(color: a.color, size: 10.5, spacing: 1)),
                                        const SizedBox(height: 2),
                                        Text(a.subtitle,
                                            style: labelStyle(
                                                color: AppColors.textPrimary, size: 10, spacing: 0.4, weight: FontWeight.w400)),
                                        const SizedBox(height: 2),
                                        Text(_ago(a.createdAt),
                                            style: labelStyle(
                                                color: AppColors.textFaint, size: 9, spacing: 0.4, weight: FontWeight.w400)),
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
              SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
            ],
          ),
        );
      },
    );
  }
}


// =====================================================================
// FINDER SCREEN — real map is the primary visual element
// =====================================================================

class FinderScreen extends StatefulWidget {
  final AvengersFinderEngine engine;
  const FinderScreen({super.key, required this.engine});

  @override
  State<FinderScreen> createState() => _FinderScreenState();
}

class _FinderScreenState extends State<FinderScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _traySection = true;

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _openMarkerSheet({HeroProfile? hero, FinderEvent? event}) {
    if (hero == null && event == null) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => MarkerDetailSheet(engine: widget.engine, hero: hero, event: event),
    );
  }

  void _selectAndFocus({HeroProfile? hero, FinderEvent? event}) {
    final engine = widget.engine;
    if (hero != null) {
      engine.selectHero(hero.id);
      engine.focusOnLatLng(hero.location, zoom: max(engine.mapZoom, 6));
    } else if (event != null) {
      engine.selectEvent(event.id);
      engine.focusOnLatLng(event.point, zoom: max(engine.mapZoom, 6));
    }
    _searchFocus.unfocus();
    _searchCtrl.clear();
    engine.setSearch('');
    setState(() {});
    _openMarkerSheet(hero: hero, event: event);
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
    final query = _searchCtrl.text.trim();
    final searching = query.isNotEmpty;
    final heroResults = searching
        ? engine.heroes
            .where((h) => h.name.toLowerCase().contains(query.toLowerCase()) || h.region.toLowerCase().contains(query.toLowerCase()))
            .take(5)
            .toList()
        : <HeroProfile>[];
    final eventResults = searching
        ? engine.events
            .where((e) => e.title.toLowerCase().contains(query.toLowerCase()) || e.location.toLowerCase().contains(query.toLowerCase()))
            .take(5)
            .toList()
        : <FinderEvent>[];

    final isScanning = engine.statusLine != 'SIMULATION NETWORK ONLINE';

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isScanning ? AppColors.gold : AppColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(engine.statusLine,
                    style: labelStyle(color: isScanning ? AppColors.gold : AppColors.success, size: 9.5, spacing: 1)),
                const Spacer(),
                Text('${engine.activeHeroCount} ACTIVE HEROES', style: labelStyle(size: 9.5, spacing: 0.5)),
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
                      border: Border.all(
                          color: _searchFocus.hasFocus ? AppColors.crimson.withOpacity(0.6) : AppColors.panelBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: AppColors.textFaint, size: 17),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            focusNode: _searchFocus,
                            onChanged: (v) {
                              engine.setSearch(v);
                              setState(() {});
                            },
                            style: labelStyle(color: AppColors.textPrimary, size: 12, spacing: 0.4, weight: FontWeight.w400),
                            decoration: InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              hintText: 'SEARCH HEROES, EVENTS, LOCATIONS...',
                              hintStyle: labelStyle(color: AppColors.textFaint, size: 10, spacing: 0.4, weight: FontWeight.w400),
                            ),
                          ),
                        ),
                        if (searching)
                          InkWell(
                            onTap: () {
                              _searchCtrl.clear();
                              engine.setSearch('');
                              setState(() {});
                            },
                            child: const Icon(Icons.close_rounded, color: AppColors.textFaint, size: 16),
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
                    decoration: BoxDecoration(color: AppColors.panel, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.panelBorder)),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Icon(Icons.tune_rounded, color: AppColors.textSecondary, size: 18),
                        if (engine.activeFilters.length < MarkerKind.values.length || engine.heroNameFilters.isNotEmpty)
                          Positioned(
                            right: 6,
                            top: 6,
                            child: Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.crimson, shape: BoxShape.circle)),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: FinderMap(
                        engine: engine,
                        onSelect: ({hero, event}) => _openMarkerSheet(hero: hero, event: event),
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
                          _mapCtrlBtn(Icons.gps_fixed_rounded, () {
                            final h = engine.selectedHero;
                            if (h != null) {
                              engine.focusOnLatLng(h.location, zoom: max(engine.mapZoom, 7));
                            } else {
                              engine.centerMap();
                            }
                          }),
                          const SizedBox(height: 6),
                          _mapCtrlBtn(Icons.public_rounded, engine.centerMap),
                          const SizedBox(height: 6),
                          _mapCtrlBtn(
                            Icons.track_changes_rounded,
                            () {
                              final id = engine.selectedHeroId;
                              if (id != null) engine.toggleFollow(id);
                            },
                            active: engine.mapMode == MapMode.follow,
                          ),
                        ],
                      ),
                    ),
                    Positioned(left: 10, top: 10, child: _mapLegend(engine)),
                    Positioned(
                      left: 10,
                      bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: AppColors.bg.withOpacity(0.7), borderRadius: BorderRadius.circular(6)),
                        child: Text('${engine.mapMode.label} MAP', style: labelStyle(color: AppColors.textSecondary, size: 9, spacing: 1)),
                      ),
                    ),
                    if (searching)
                      Positioned(
                        left: 8,
                        right: 8,
                        top: 8,
                        child: (heroResults.isNotEmpty || eventResults.isNotEmpty)
                            ? _searchOverlay(heroResults, eventResults)
                            : HudPanel(
                                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                                child: Text('NO RESULTS', style: labelStyle(color: AppColors.textFaint, size: 10.5, spacing: 1)),
                              ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _signalTray(engine),
        ],
      ),
    );
  }

  Widget _searchOverlay(List<HeroProfile> heroResults, List<FinderEvent> eventResults) {
    final count = heroResults.length + eventResults.length;
    return HudPanel(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$count RESULTS', style: labelStyle(color: AppColors.textFaint, size: 9, spacing: 1)),
          const SizedBox(height: 6),
          for (final h in heroResults)
            InkWell(
              onTap: () => _selectAndFocus(hero: h),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    HeroEmblem(hero: h, size: 26),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(h.name.toUpperCase(), style: labelStyle(color: AppColors.textPrimary, size: 11, spacing: 0.6)),
                          Text(h.region, style: labelStyle(color: AppColors.textFaint, size: 9, spacing: 0.4, weight: FontWeight.w400)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          for (final e in eventResults)
            InkWell(
              onTap: () => _selectAndFocus(event: e),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    Icon(Icons.bolt_rounded, size: 20, color: e.type == EventType.anomaly ? MarkerKind.anomaly.color : MarkerKind.event.color),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.title.toUpperCase(), style: labelStyle(color: AppColors.textPrimary, size: 11, spacing: 0.6)),
                          Text(e.location, style: labelStyle(color: AppColors.textFaint, size: 9, spacing: 0.4, weight: FontWeight.w400)),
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

  Widget _mapLegend(AvengersFinderEngine engine) {
    Widget item(MarkerKind k, String shape) {
      final on = engine.activeFilters.contains(k);
      return Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: Opacity(
          opacity: on ? 1 : 0.3,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(shape, style: TextStyle(color: k.color, fontSize: 10)),
              const SizedBox(width: 5),
              Text(k.label, style: labelStyle(color: AppColors.textSecondary, size: 8, spacing: 0.6)),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(color: AppColors.bg.withOpacity(0.78), borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.panelBorder)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          item(MarkerKind.hero, '●'),
          item(MarkerKind.confirmed, '●'),
          item(MarkerKind.event, '◆'),
          item(MarkerKind.anomaly, '◆'),
        ],
      ),
    );
  }

  Widget _mapCtrlBtn(IconData icon, VoidCallback onTap, {bool active = false}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: active ? AppColors.crimson.withOpacity(0.25) : AppColors.bg.withOpacity(0.75),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: active ? AppColors.crimson : AppColors.panelBorder),
        ),
        child: Icon(icon, size: 15, color: active ? AppColors.crimson : AppColors.textSecondary),
      ),
    );
  }

  Widget _signalTray(AvengersFinderEngine engine) {
    return Container(
      constraints: BoxConstraints(maxHeight: _traySection ? 260 : 64),
      decoration: const BoxDecoration(
        color: AppColors.bgAlt,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SingleChildScrollView(
        physics: _traySection ? const AlwaysScrollableScrollPhysics() : const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => setState(() => _traySection = !_traySection),
              child: Row(
                children: [
                  const SectionLabel('ACTIVE SIGNALS'),
                  const Spacer(),
                  Icon(_traySection ? Icons.expand_more_rounded : Icons.expand_less_rounded, color: AppColors.textFaint, size: 18),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 74,
              child: engine.sortedActiveSignals.isEmpty
                  ? const EmptyState(title: 'NO ACTIVE SIGNALS', subtitle: 'THE NETWORK IS QUIET.')
                  : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: engine.sortedActiveSignals.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, i) {
                        final h = engine.sortedActiveSignals[i];
                        return InkWell(
                          onTap: () => _selectAndFocus(hero: h),
                          child: Container(
                            width: 84,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.panel,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: h.id == engine.selectedHeroId ? h.accent : AppColors.panelBorder),
                            ),
                            child: Column(
                              children: [
                                HeroEmblem(hero: h, size: 30, showStatusDot: true),
                                const SizedBox(height: 6),
                                Text(h.name.toUpperCase(),
                                    maxLines: 1, overflow: TextOverflow.ellipsis, style: labelStyle(color: AppColors.textPrimary, size: 8.5, spacing: 0.3)),
                                Text('${h.signal.round()}%', style: TextStyle(color: h.accent, fontSize: 10, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            if (_traySection) ...[
              const SizedBox(height: 16),
              const SectionLabel('NEARBY SIGNALS'),
              const SizedBox(height: 4),
              Text('FROM ${engine.referenceCityName.toUpperCase()} (SIMULATED REFERENCE)',
                  style: labelStyle(color: AppColors.textFaint, size: 8, spacing: 0.4, weight: FontWeight.w400)),
              const SizedBox(height: 8),
              for (final n in engine.nearbyHeroes.take(5))
                InkWell(
                  onTap: () => _selectAndFocus(hero: n.hero),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        HeroEmblem(hero: n.hero, size: 26),
                        const SizedBox(width: 10),
                        Expanded(child: Text(n.hero.name.toUpperCase(), style: labelStyle(color: AppColors.textPrimary, size: 11, spacing: 0.5))),
                        Text(formatDistance(n.km), style: labelStyle(color: AppColors.textSecondary, size: 10, spacing: 0.4)),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// MARKER DETAIL SHEET — premium profile card
// =====================================================================

class MarkerDetailSheet extends StatelessWidget {
  final AvengersFinderEngine engine;
  final HeroProfile? hero;
  final FinderEvent? event;
  const MarkerDetailSheet({super.key, required this.engine, this.hero, this.event});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        final liveHero = hero == null ? null : engine.heroes.where((h) => h.id == hero!.id).firstOrNull;
        final liveEvent = event == null ? null : engine.events.where((e) => e.id == event!.id).firstOrNull;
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
                    decoration: BoxDecoration(color: AppColors.panelBorder, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 18),
                if (liveHero != null) _heroContent(context, liveHero),
                if (liveEvent != null) _eventContent(context, liveEvent),
                if (liveHero == null && liveEvent == null)
                  const EmptyState(title: 'SIGNAL LOST', subtitle: 'THIS MARKER IS NO LONGER AVAILABLE.'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _heroContent(BuildContext context, HeroProfile h) {
    final km = engine.distanceToReference(h.latitude, h.longitude);
    final following = engine.isFollowing(h.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            HeroEmblem(hero: h, size: 54, showStatusDot: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(h.name.toUpperCase(),
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
                  Text(h.codename, style: labelStyle(color: AppColors.textFaint, size: 9.5, spacing: 1)),
                  const SizedBox(height: 5),
                  StatusPill(text: h.status.label, color: h.status.color),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _statChip('SIGNAL', '${h.signal.round()}%', h.accent)),
            const SizedBox(width: 8),
            Expanded(child: _statChip('LOCATION', h.region, AppColors.coolWhite)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _statChip('DISTANCE', formatDistance(km), AppColors.tacticalBlue)),
            const SizedBox(width: 8),
            Expanded(child: _statChip('ACTIVITY', h.activity, AppColors.gold)),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: TacticalButton(
                label: 'VIEW PROFILE',
                icon: Icons.badge_outlined,
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => HeroDetailScreen(engine: engine, heroId: h.id)));
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TacticalButton(
                label: following ? 'FOLLOWING' : 'FOLLOW',
                primary: following,
                accent: h.accent,
                icon: following ? Icons.notifications_active_rounded : Icons.notifications_none_rounded,
                onPressed: () => engine.toggleFollow(h.id),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: TacticalButton(
            label: 'CENTER MAP',
            primary: false,
            icon: Icons.center_focus_strong_rounded,
            onPressed: () {
              engine.focusOnLatLng(h.location, zoom: max(engine.mapZoom, 8));
              Navigator.pop(context);
            },
          ),
        ),
      ],
    );
  }

  Widget _eventContent(BuildContext context, FinderEvent e) {
    final color = e.type == EventType.anomaly ? MarkerKind.anomaly.color : MarkerKind.event.color;
    final km = engine.distanceToReference(e.latitude, e.longitude);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StatusPill(text: e.type.label, color: color),
        const SizedBox(height: 10),
        Text(e.title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(e.location, style: labelStyle(color: AppColors.textSecondary, size: 11, spacing: 0.6)),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _statChip('STATUS', e.status.label, e.status.color)),
            const SizedBox(width: 8),
            Expanded(child: _statChip('DISTANCE', formatDistance(km), AppColors.tacticalBlue)),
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
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => EventDetailScreen(engine: engine, eventId: e.id)));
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
                  engine.focusOnLatLng(e.point, zoom: max(engine.mapZoom, 8));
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
          Text(label, style: labelStyle(color: AppColors.textFaint, size: 8.5, spacing: 0.8)),
          const SizedBox(height: 3),
          Text(value, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w700)),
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
        final activeCount = engine.activeFilters.length + (engine.heroNameFilters.isNotEmpty ? 1 : 0);
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.82),
          decoration: const BoxDecoration(color: AppColors.panel, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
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
                    decoration: BoxDecoration(color: AppColors.panelBorder, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const SectionLabel('MAP FILTERS'),
                    const Spacer(),
                    Text('$activeCount ACTIVE', style: labelStyle(color: AppColors.textFaint, size: 9, spacing: 0.6)),
                  ],
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: ListView(
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _chip(context, 'ALL', null, engine.activeFilters.length == MarkerKind.values.length),
                          for (final k in MarkerKind.values) _chip(context, k.label, k, engine.activeFilters.contains(k)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(child: _toggleChip('ACTIVE ONLY', engine.filterActiveOnly, engine.setFilterActiveOnly)),
                          const SizedBox(width: 8),
                          Expanded(child: _toggleChip('FOLLOWED ONLY', engine.filterFollowedOnly, engine.setFilterFollowedOnly)),
                        ],
                      ),
                      const SizedBox(height: 22),
                      const SectionLabel('HERO FILTER'),
                      const SizedBox(height: 6),
                      Text('SELECT SPECIFIC HEROES (LEAVE EMPTY FOR ALL)', style: labelStyle(color: AppColors.textFaint, size: 9, spacing: 0.6)),
                      const SizedBox(height: 12),
                      for (final h in engine.heroes)
                        InkWell(
                          onTap: () => engine.toggleHeroFilter(h.id),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Row(
                              children: [
                                HeroEmblem(hero: h, size: 28),
                                const SizedBox(width: 10),
                                Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: h.accent)),
                                const SizedBox(width: 8),
                                Expanded(child: Text(h.name.toUpperCase(), style: labelStyle(color: AppColors.textPrimary, size: 11.5, spacing: 0.6))),
                                Icon(
                                  engine.heroNameFilters.contains(h.id) ? Icons.check_circle_rounded : Icons.circle_outlined,
                                  color: engine.heroNameFilters.contains(h.id) ? h.accent : AppColors.textFaint,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TacticalButton(
                        label: 'CLEAR ALL',
                        primary: false,
                        onPressed: () {
                          engine.clearHeroFilters();
                          engine.setAllFilters();
                          engine.setFilterActiveOnly(false);
                          engine.setFilterFollowedOnly(false);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: TacticalButton(label: 'APPLY', onPressed: () => Navigator.pop(context))),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _chip(BuildContext context, String label, MarkerKind? kind, bool selected) {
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
          border: Border.all(color: selected ? color.withOpacity(0.7) : AppColors.panelBorder),
        ),
        child: Text(label, style: labelStyle(color: selected ? color : AppColors.textSecondary, size: 10.5, spacing: 0.8)),
      ),
    );
  }

  Widget _toggleChip(String label, bool selected, ValueChanged<bool> onChanged) {
    return InkWell(
      onTap: () => onChanged(!selected),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.crimson.withOpacity(0.16) : AppColors.panelAlt,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? AppColors.crimson.withOpacity(0.7) : AppColors.panelBorder),
        ),
        child: Text(label, style: labelStyle(color: selected ? AppColors.crimson : AppColors.textSecondary, size: 10, spacing: 0.8)),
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

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: AppColors.panel, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.panelBorder)),
              child: Row(
                children: [
                  const Icon(Icons.search, color: AppColors.textFaint, size: 17),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => _query = v),
                      style: labelStyle(color: AppColors.textPrimary, size: 12, spacing: 0.4, weight: FontWeight.w400),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: 'SEARCH HEROES...',
                        hintStyle: labelStyle(color: AppColors.textFaint, size: 10.5, spacing: 0.4, weight: FontWeight.w400),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SizedBox(
              height: 30,
              child: AnimatedBuilder(
                animation: engine,
                builder: (context, _) {
                  return ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final s in HeroSortMode.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () => engine.setHeroSort(s),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: engine.heroSort == s ? AppColors.crimson.withOpacity(0.16) : AppColors.panelAlt,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: engine.heroSort == s ? AppColors.crimson.withOpacity(0.7) : AppColors.panelBorder),
                              ),
                              child: Text(s.label, style: labelStyle(color: engine.heroSort == s ? AppColors.crimson : AppColors.textSecondary, size: 9.5, spacing: 0.8)),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          Expanded(
            child: AnimatedBuilder(
              animation: engine,
              builder: (context, _) {
                final list = engine.sortedHeroList.where((h) {
                  if (_query.isEmpty) return true;
                  return h.name.toLowerCase().contains(_query.toLowerCase()) || h.region.toLowerCase().contains(_query.toLowerCase());
                }).toList();

                if (list.isEmpty) {
                  return const EmptyState(title: 'NO HEROES FOUND', subtitle: 'TRY A DIFFERENT SEARCH TERM.');
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final h = list[i];
                    final following = engine.isFollowing(h.id);
                    return InkWell(
                      onTap: () {
                        engine.selectHero(h.id);
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => HeroDetailScreen(engine: engine, heroId: h.id)));
                      },
                      child: HudPanel(
                        child: Row(
                          children: [
                            HeroEmblem(hero: h, size: 52, showStatusDot: true),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(h.name.toUpperCase(), style: labelStyle(color: AppColors.textPrimary, size: 12.5, spacing: 0.8)),
                                  const SizedBox(height: 3),
                                  Text(h.codename, style: labelStyle(color: AppColors.textFaint, size: 9, spacing: 0.8)),
                                  const SizedBox(height: 4),
                                  Text('${h.region} · ${timeAgo(h.lastSighting)}',
                                      style: labelStyle(color: AppColors.textFaint, size: 9.5, spacing: 0.4, weight: FontWeight.w400)),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                StatusPill(text: h.status.label, color: h.status.color),
                                const SizedBox(height: 6),
                                Text('${h.signal.round()}%', style: TextStyle(color: h.accent, fontSize: 13, fontWeight: FontWeight.bold)),
                                if (following) ...[
                                  const SizedBox(height: 4),
                                  Icon(Icons.notifications_active_rounded, size: 13, color: h.accent),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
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
  const HeroDetailScreen({super.key, required this.engine, required this.heroId});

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
            body: const EmptyState(title: 'SIGNAL DATA UNAVAILABLE', subtitle: 'RECALIBRATING NETWORK...'),
          );
        }
        final recentSightings = engine.sightings.where((s) => s.heroId == h.id).take(8).toList();
        final km = engine.distanceToReference(h.latitude, h.longitude);
        final following = engine.isFollowing(h.id);
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.bg,
            elevation: 0,
            title: Text(h.name.toUpperCase(), style: labelStyle(color: AppColors.textPrimary, size: 13, spacing: 1.5)),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    HeroEmblem(hero: h, size: 72, showStatusDot: true),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(h.codename, style: labelStyle(color: AppColors.textFaint, size: 10, spacing: 1.4)),
                          const SizedBox(height: 4),
                          Text(h.name.toUpperCase(),
                              style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Row(children: [StatusPill(text: h.status.label, color: h.status.color)]),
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
                      _row('LOCATION', h.region, AppColors.coolWhite),
                      _divider(),
                      _row('DISTANCE', formatDistance(km), AppColors.tacticalBlue),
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
                      _row('LAST SIGHTING', timeAgo(h.lastSighting), AppColors.textPrimary),
                      _divider(),
                      _row('CURRENT MOVEMENT', 'TRACKING', AppColors.tacticalBlue),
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
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
                  child: recentSightings.isEmpty
                      ? const EmptyState(title: 'NO RECENT SIGHTINGS', subtitle: 'NO ACTIVITY LOGGED YET FOR THIS HERO.')
                      : Column(
                          children: [
                            for (final s in recentSightings)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  children: [
                                    StatusPill(text: s.status.label, color: s.status.color),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(s.location, style: labelStyle(color: AppColors.textPrimary, size: 11, spacing: 0.5)),
                                    ),
                                    Text(clock(s.time), style: labelStyle(color: AppColors.textFaint, size: 10, spacing: 0.4)),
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
                          engine.focusOnLatLng(h.location, zoom: 8);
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
                        label: following ? 'FOLLOWING SIGNAL' : 'FOLLOW SIGNAL',
                        primary: following,
                        accent: h.accent,
                        icon: following ? Icons.notifications_active_rounded : Icons.notifications_active_outlined,
                        onPressed: () => engine.toggleFollow(h.id),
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

  Widget _divider() => Container(height: 1, color: AppColors.divider, margin: const EdgeInsets.symmetric(vertical: 2));

  Widget _row(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: labelStyle(color: AppColors.textSecondary, size: 10.5, spacing: 1)),
          Text(value, style: TextStyle(color: color, fontSize: 12.5, fontWeight: FontWeight.w700)),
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
          ? const EmptyState(title: 'NO ACTIVITY YET', subtitle: 'THE FEED WILL POPULATE AS SIGNALS ARE DETECTED.')
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final s = list[i];
                final h = engine.heroes.where((h) => h.id == s.heroId).firstOrNull;
                return InkWell(
                  onTap: () {
                    if (h != null) {
                      engine.selectHero(h.id);
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => HeroDetailScreen(engine: engine, heroId: h.id)));
                    }
                  },
                  child: HudPanel(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                    child: Row(
                      children: [
                        if (h != null) ...[HeroEmblem(hero: h, size: 34), const SizedBox(width: 10)],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  StatusPill(text: s.status.label, color: s.status.color),
                                  const SizedBox(width: 8),
                                  Text(clock(s.time), style: labelStyle(color: AppColors.textFaint, size: 9.5, spacing: 0.4)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('${s.heroName} signal detected'.toUpperCase(),
                                  style: labelStyle(color: AppColors.textPrimary, size: 11, spacing: 0.4),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 2),
                              Text(s.location, style: labelStyle(color: AppColors.textFaint, size: 9.5, spacing: 0.4, weight: FontWeight.w400)),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: AppColors.textFaint, size: 18),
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
          ? const EmptyState(title: 'NO EVENTS LOGGED', subtitle: 'THE NETWORK HAS NOT DETECTED ANY EVENTS YET.')
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final e = list[i];
                final color = e.type == EventType.anomaly ? MarkerKind.anomaly.color : MarkerKind.event.color;
                final relatedHeroObjs = e.relatedHeroes
                    .map((n) => engine.heroes.where((h) => h.name == n).firstOrNull)
                    .whereType<HeroProfile>()
                    .toList();
                return InkWell(
                  onTap: () {
                    engine.selectEvent(e.id);
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => EventDetailScreen(engine: engine, eventId: e.id)));
                  },
                  child: HudPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            StatusPill(text: e.type.label, color: color),
                            const Spacer(),
                            StatusPill(text: e.status.label, color: e.status.color),
                          ],
                        ),
                        if (relatedHeroObjs.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 26,
                            child: Stack(
                              children: [
                                for (var j = 0; j < relatedHeroObjs.length; j++)
                                  Positioned(left: j * 18.0, child: HeroEmblem(hero: relatedHeroObjs[j], size: 26)),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Text(e.title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13.5, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 13, color: AppColors.textFaint),
                            const SizedBox(width: 4),
                            Text(e.location, style: labelStyle(color: AppColors.textSecondary, size: 10, spacing: 0.4, weight: FontWeight.w400)),
                            const SizedBox(width: 12),
                            const Icon(Icons.schedule, size: 13, color: AppColors.textFaint),
                            const SizedBox(width: 4),
                            Text(clock(e.time), style: labelStyle(color: AppColors.textSecondary, size: 10, spacing: 0.4, weight: FontWeight.w400)),
                          ],
                        ),
                        if (e.relatedHeroes.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(e.relatedHeroes.join(' · ').toUpperCase(), style: labelStyle(color: AppColors.textFaint, size: 9, spacing: 0.4)),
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
  const EventDetailScreen({super.key, required this.engine, required this.eventId});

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
            body: const EmptyState(title: 'EVENT DATA UNAVAILABLE', subtitle: 'RECALIBRATING NETWORK...'),
          );
        }
        final color = e.type == EventType.anomaly ? MarkerKind.anomaly.color : MarkerKind.event.color;
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.bg,
            elevation: 0,
            title: Text('EVENT DETAILS', style: labelStyle(color: AppColors.textPrimary, size: 13, spacing: 1.5)),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                StatusPill(text: e.type.label, color: color),
                const SizedBox(height: 12),
                Text(e.title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 19, fontWeight: FontWeight.bold)),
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
                  const HudPanel(child: Text('NO HEROES DIRECTLY LINKED TO THIS EVENT.', style: TextStyle(color: AppColors.textFaint, fontSize: 11)))
                else
                  HudPanel(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: e.relatedHeroes.map((n) => StatusPill(text: n.toUpperCase(), color: AppColors.tacticalBlue)).toList(),
                    ),
                  ),
                const SizedBox(height: 20),
                const SectionLabel('INTELLIGENCE SUMMARY'),
                const SizedBox(height: 10),
                HudPanel(
                  child: Text(e.summary, style: labelStyle(color: AppColors.textSecondary, size: 11.5, spacing: 0.4, weight: FontWeight.w400)),
                ),
                const SizedBox(height: 22),
                TacticalButton(
                  label: 'VIEW ON MAP',
                  icon: Icons.map_outlined,
                  onPressed: () {
                    engine.focusOnLatLng(e.point, zoom: 8);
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

  Widget _divider() => Container(height: 1, color: AppColors.divider, margin: const EdgeInsets.symmetric(vertical: 2));

  Widget _row(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: labelStyle(color: AppColors.textSecondary, size: 10.5, spacing: 1)),
          Text(value, style: TextStyle(color: color, fontSize: 12.5, fontWeight: FontWeight.w700)),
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
                const SectionLabel('MESSAGE CENTER'),
                const Spacer(),
                if (engine.unreadMessageCount > 0)
                  InkWell(
                    onTap: engine.markAllRead,
                    child: Text('MARK ALL READ', style: labelStyle(color: AppColors.tacticalBlue, size: 9.5, spacing: 0.6)),
                  ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const EmptyState(title: 'INBOX EMPTY', subtitle: 'NO INTELLIGENCE REPORTS RECEIVED YET.')
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final m = list[i];
                      final relatedHero = m.relatedHeroId == null
                          ? null
                          : engine.heroes.where((h) => h.id == m.relatedHeroId).firstOrNull;
                      return InkWell(
                        onTap: () {
                          engine.markMessageRead(m.id);
                          Navigator.of(context).push(MaterialPageRoute(builder: (_) => MessageDetailScreen(engine: engine, messageId: m.id)));
                        },
                        child: HudPanel(
                          borderColor: m.read ? AppColors.panelBorder : m.priority.color.withOpacity(0.5),
                          child: Row(
                            children: [
                              if (relatedHero != null)
                                Padding(padding: const EdgeInsets.only(right: 10), child: HeroEmblem(hero: relatedHero, size: 30))
                              else
                                Container(
                                  width: 8,
                                  height: 8,
                                  margin: const EdgeInsets.only(right: 12),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: m.read ? Colors.transparent : m.priority.color,
                                    border: m.read ? Border.all(color: AppColors.panelBorder) : null,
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
                                                color: m.read ? AppColors.textSecondary : AppColors.textPrimary,
                                                size: 11.5,
                                                spacing: 1,
                                              )),
                                        ),
                                        Text(timeAgo(m.time), style: labelStyle(color: AppColors.textFaint, size: 9, spacing: 0.3)),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    Text(m.body,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: labelStyle(color: AppColors.textFaint, size: 10, spacing: 0.3, weight: FontWeight.w400)),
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
  const MessageDetailScreen({super.key, required this.engine, required this.messageId});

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
            body: const EmptyState(title: 'MESSAGE UNAVAILABLE', subtitle: 'THIS MESSAGE MAY HAVE BEEN CLEARED.'),
          );
        }
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.bg,
            elevation: 0,
            title: Text(m.title, style: labelStyle(color: AppColors.textPrimary, size: 13, spacing: 1.5)),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    StatusPill(text: m.priority.label, color: m.priority.color),
                    const SizedBox(width: 10),
                    Text(clock(m.time), style: labelStyle(color: AppColors.textFaint, size: 10, spacing: 0.6)),
                  ],
                ),
                const SizedBox(height: 14),
                Text('FROM: ${m.sender}', style: labelStyle(color: AppColors.textSecondary, size: 10.5, spacing: 1)),
                const SizedBox(height: 18),
                HudPanel(
                  child: Text(m.body, style: labelStyle(color: AppColors.textPrimary, size: 12.5, spacing: 0.3, weight: FontWeight.w400)),
                ),
                if (m.relatedLocation != null) ...[
                  const SizedBox(height: 16),
                  HudPanel(
                    child: Row(
                      children: [
                        const Icon(Icons.location_on_outlined, color: AppColors.textFaint, size: 15),
                        const SizedBox(width: 8),
                        Text('RELATED LOCATION: ${m.relatedLocation}',
                            style: labelStyle(color: AppColors.textSecondary, size: 10.5, spacing: 0.6)),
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
                            final pt = m.relatedLocation != null ? cityPoint(m.relatedLocation!) : kWorldCenter;
                            engine.focusOnLatLng(pt, zoom: 8);
                            Navigator.pop(context);
                          },
                        ),
                      ),
                    if (m.relatedLocation != null || m.relatedEventId != null) const SizedBox(width: 10),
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

  Widget _divider() =>
      Container(height: 1, color: AppColors.divider, margin: const EdgeInsets.symmetric(vertical: 4));

  Widget _switchRow(String label, bool value, ValueChanged<bool> onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: labelStyle(color: AppColors.textPrimary, size: 12, spacing: 1)),
        Switch(value: value, onChanged: onChanged, activeColor: AppColors.crimson),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: labelStyle(color: AppColors.textSecondary, size: 10.5, spacing: 1)),
          Text(value, style: labelStyle(color: AppColors.textPrimary, size: 10.5, spacing: 0.4, weight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _styleBtn(String label, bool selected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.crimson.withOpacity(0.18) : AppColors.panelAlt,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? AppColors.crimson : AppColors.panelBorder),
        ),
        child: Text(label, style: labelStyle(color: selected ? AppColors.crimson : AppColors.textSecondary, size: 9, spacing: 0.6)),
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
            title: Text('SETTINGS', style: labelStyle(color: AppColors.textPrimary, size: 13, spacing: 1.5)),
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
                      _switchRow('SOUND', s.soundOn, (v) => engine.updateSettings((s) => s.soundOn = v)),
                      _divider(),
                      _switchRow('HAPTICS', s.hapticsOn, (v) => engine.updateSettings((s) => s.hapticsOn = v)),
                      _divider(),
                      _switchRow('ANIMATIONS', s.animationsOn, (v) => engine.updateSettings((s) => s.animationsOn = v)),
                      _divider(),
                      _switchRow('REDUCED MOTION', s.reducedMotion, (v) => engine.updateSettings((s) => s.reducedMotion = v)),
                      _divider(),
                      _switchRow('HUD EFFECTS', s.hudGlowOn, (v) => engine.updateSettings((s) => s.hudGlowOn = v)),
                      _divider(),
                      _switchRow('AUTO CENTER', s.autoCenter, (v) => engine.updateSettings((s) => s.autoCenter = v)),
                      _divider(),
                      _switchRow('FOLLOW MODE', s.followModeEnabled, (v) => engine.updateSettings((s) => s.followModeEnabled = v)),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const SectionLabel('MAP'),
                const SizedBox(height: 14),
                HudPanel(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('MAP STYLE', style: labelStyle(color: AppColors.textPrimary, size: 12, spacing: 1)),
                          Row(
                            children: [
                              _styleBtn('DARK', s.mapStyle == MapStyleMode.dark, () => engine.updateSettings((s) => s.mapStyle = MapStyleMode.dark)),
                              const SizedBox(width: 6),
                              _styleBtn('TACTICAL', s.mapStyle == MapStyleMode.tactical, () => engine.updateSettings((s) => s.mapStyle = MapStyleMode.tactical)),
                            ],
                          ),
                        ],
                      ),
                      _divider(),
                      _switchRow('SHOW SIGHTINGS', engine.showSightings, engine.setShowSightings),
                      _divider(),
                      _switchRow('SHOW EVENTS', engine.isKindVisible(MarkerKind.event), (v) => engine.setKindVisible(MarkerKind.event, v)),
                      _divider(),
                      _switchRow('SHOW ANOMALIES', engine.isKindVisible(MarkerKind.anomaly), (v) => engine.setKindVisible(MarkerKind.anomaly, v)),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const SectionLabel('REFERENCE LOCATION'),
                const SizedBox(height: 10),
                HudPanel(
                  child: Column(
                    children: [
                      _infoRow('CURRENT REFERENCE', engine.referenceCityName.toUpperCase()),
                      _divider(),
                      SizedBox(width: double.infinity, child: TacticalButton(label: 'CYCLE REFERENCE CITY', primary: false, onPressed: engine.cycleReferenceCity)),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                HudPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('SIMULATION SPEED', style: labelStyle(color: AppColors.textSecondary, size: 11, spacing: 1)),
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
                  child: TacticalButton(label: 'RESET SIMULATION', primary: false, onPressed: engine.resetSimulation),
                ),
                const SizedBox(height: 26),
                const SectionLabel('SYSTEM'),
                const SizedBox(height: 12),
                HudPanel(
                  child: Column(
                    children: [
                      _infoRow('VERSION', '2.0.0'),
                      _divider(),
                      _infoRow('DIAGNOSTICS', engine.classifiedUnlocked ? 'UNLOCKED' : 'LOCKED'),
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
                        MaterialPageRoute(builder: (_) => DebugPanel(engine: engine)),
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
                      style: labelStyle(color: AppColors.textFaint, size: 9, spacing: 0.6),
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

class _ClassifiedScreenState extends State<ClassifiedScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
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
        title: Text('CLASSIFIED NETWORK', style: labelStyle(color: AppColors.gold, size: 13, spacing: 2)),
      ),
      body: AnimatedBuilder(
        animation: Listenable.merge([engine, _controller]),
        builder: (context, _) {
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(painter: _GlitchScanPainter(phase: _controller.value)),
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
                          _row('UNKNOWN SIGNALS', '${engine.events.where((e) => e.type == EventType.anomaly).length}', AppColors.crimson),
                          _divider(),
                          _row('UNIDENTIFIED EVENTS', '${engine.events.where((e) => e.status == EventStatus.monitoring).length}', AppColors.tacticalBlue),
                          _divider(),
                          _row('OFF-WORLD TRANSMISSIONS', '${engine.events.where((e) => e.location == 'Deep Space').length}', AppColors.blueGlow),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const SectionLabel('CLASSIFIED INTELLIGENCE', color: AppColors.gold),
                    const SizedBox(height: 10),
                    for (final e in engine.events.where((e) => e.type == EventType.anomaly || e.location == 'Deep Space'))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: HudPanel(
                          borderColor: AppColors.gold.withOpacity(0.25),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.title, style: const TextStyle(color: AppColors.gold, fontSize: 13, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 6),
                              Text(e.summary, style: labelStyle(color: AppColors.textSecondary, size: 10.5, spacing: 0.3, weight: FontWeight.w400)),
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

  Widget _divider() => Container(height: 1, color: AppColors.divider, margin: const EdgeInsets.symmetric(vertical: 2));

  Widget _row(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: labelStyle(color: AppColors.textSecondary, size: 10.5, spacing: 1)),
          Text(value, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold)),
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
    canvas.drawRect(Rect.fromLTWH(0, y, size.width, 2), paint..color = AppColors.gold.withOpacity(0.12));
  }

  @override
  bool shouldRepaint(covariant _GlitchScanPainter oldDelegate) => oldDelegate.phase != phase;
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
            title: Text('DIAGNOSTICS', style: labelStyle(color: AppColors.textPrimary, size: 13, spacing: 2)),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SectionLabel('SIMULATION CONTROL'),
                const SizedBox(height: 12),
                _btn('SPAWN HERO SIGNAL', engine.debugSpawnHeroSignal),
                _btn('SPAWN MULTIPLE SIGNALS', engine.debugSpawnMultipleSignals),
                _btn('TRIGGER EVENT', engine.debugTriggerEvent),
                _btn('TRIGGER ANOMALY', engine.debugTriggerAnomaly),
                _btn('TRIGGER GLOBAL ALERT', engine.debugTriggerGlobalAlert),
                _btn('TRIGGER OFF-WORLD SIGNAL', engine.debugTriggerOffWorldSignal),
                _btn('CLEAR ALL', engine.debugClearAll),
                _btn('RESET SIMULATION', engine.resetSimulation),
                const SizedBox(height: 20),
                const SectionLabel('MAP CONTROL'),
                const SizedBox(height: 12),
                _btn('SPAWN HERO AT CITY', engine.debugSpawnHeroAtCity),
                _btn('MOVE SELECTED HERO', engine.debugMoveSelectedHero),
                _btn('SET USER REFERENCE CITY', engine.cycleReferenceCity),
                _btn('FOLLOW SELECTED HERO', engine.debugFollowSelectedHero),
                _btn('RESET MAP', engine.centerMap),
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
                                    style: labelStyle(color: AppColors.textPrimary, size: 10.5, spacing: 0.6)),
                              ),
                              Expanded(
                                flex: 2,
                                child: Slider(
                                  value: h.signal,
                                  min: 0,
                                  max: 100,
                                  activeColor: h.accent,
                                  inactiveColor: AppColors.panelBorder,
                                  onChanged: (v) => engine.debugSetSignalStrength(h.id, v),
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
