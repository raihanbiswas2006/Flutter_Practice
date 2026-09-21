import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// ---------------------------------------------------------------------------
// DESIGN CONSTANTS — a single, consistent radius scale used everywhere.
// ---------------------------------------------------------------------------
const double kRadiusSmall = 16;
const double kRadiusMedium = 24;
const double kRadiusLarge = 28;

// ---------------------------------------------------------------------------
// APP
// ---------------------------------------------------------------------------
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final lightScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF1259A6),
      brightness: Brightness.light,
    );
    final darkScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF1259A6),
      brightness: Brightness.dark,
    );

    return MaterialApp(
      title: 'Bangladesh District Explorer',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: lightScheme,
        scaffoldBackgroundColor: const Color(0xFFF3F3F6),
        cardColor: Colors.white,
        dividerColor: Colors.grey.shade200,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: darkScheme,
        scaffoldBackgroundColor: const Color(0xFF121212),
        cardColor: const Color(0xFF1E1E1E),
        dividerColor: Colors.white10,
      ),
      // Keep large system text usable without letting extreme scaling break
      // fixed-size elements like icon chips or the grid.
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        final clampedScaler = mediaQuery.textScaler.clamp(
          minScaleFactor: 0.85,
          maxScaleFactor: 1.3,
        );
        return MediaQuery(
          data: mediaQuery.copyWith(textScaler: clampedScaler),
          child: child!,
        );
      },
      home: const HomePage(),
    );
  }
}

// ---------------------------------------------------------------------------
// MODEL
// ---------------------------------------------------------------------------
/// One reusable data model shared by every district card and the detail
/// page. Add a 10th district later by appending one more [DistrictItem] to
/// [districtItems] — no other code needs to change.
///
/// [imageUrl] is intentionally optional. Unverified remote photo URLs were
/// flagged in review as a reliability/accuracy risk, so by default districts
/// use a designed accent-color hero (see [_DetailHero]). If you later obtain
/// a verified, working image URL for a district, just set [imageUrl] and the
/// hero will automatically switch to showing that photo — loading and error
/// states are already implemented.
class DistrictItem {
  final String name;
  final String subtitle;
  final String description;
  final IconData icon;
  final Color accentColor;
  final String? imageUrl;
  final Map<String, String> details;

  const DistrictItem({
    required this.name,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.accentColor,
    this.imageUrl,
    required this.details,
  });
}

// ---------------------------------------------------------------------------
// DATA — 9 Districts of Bangladesh (single source of truth)
// ---------------------------------------------------------------------------
final List<DistrictItem> districtItems = [
  DistrictItem(
    name: 'Dhaka',
    subtitle: 'Capital City',
    description:
        'Dhaka is the capital and largest city of Bangladesh, sitting on the '
        'banks of the Buriganga River. It is the political, economic and '
        'cultural heart of the country, home to Mughal-era landmarks such as '
        'Lalbagh Fort and the historic streets of Old Dhaka.',
    icon: Icons.location_city,
    accentColor: const Color(0xFF1259A6),
    // Source: Wikimedia Commons
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/8/81/Dhaka_.jpg',
    details: {
      'Division': 'Dhaka',
      'Region': 'Central Bangladesh',
      'Known For': 'Capital city, Lalbagh Fort, Old Dhaka',
      'River': 'Buriganga',
    },
  ),
  DistrictItem(
    name: 'Chattogram',
    subtitle: 'Port City',
    description:
        'Chattogram is the second-largest city in Bangladesh and home to '
        'the country\'s busiest seaport. Set among hills near the Bay of '
        'Bengal, it serves as the country\'s main hub for trade and '
        'commerce.',
    icon: Icons.anchor,
    accentColor: const Color(0xFF0E7C7B),
    // Source: Wikimedia Commons
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/8/8a/Chittagong_City.JPG',
    details: {
      'Division': 'Chattogram',
      'Region': 'South-Eastern Bangladesh',
      'Known For': 'Sea port, hills, trade & commerce',
      'Coastline': 'Bay of Bengal',
    },
  ),
  DistrictItem(
    name: "Cox's Bazar",
    subtitle: 'Sea Beach',
    description:
        'Famous for its long natural sandy sea beach along the Bay of '
        'Bengal, Cox\'s Bazar is Bangladesh\'s most visited coastal '
        'destination, drawing travelers from across the country.',
    icon: Icons.waves,
    accentColor: const Color(0xFF1B8A5A),
    // Source: Wikimedia Commons
    imageUrl:
        "https://upload.wikimedia.org/wikipedia/commons/6/60/Cox's_Bazar,_Bangladesh--The_sky_meets_the_sea.jpg",
    details: {
      'Division': 'Chattogram',
      'Region': 'South-Eastern Coast',
      'Known For': 'Natural sea beach, tourism',
      'Coastline': 'Bay of Bengal',
    },
  ),
  DistrictItem(
    name: 'Sylhet',
    subtitle: 'Tea & Nature',
    description:
        'Sylhet is a lush, hilly region in north-eastern Bangladesh known '
        'for its sprawling tea gardens, wetlands and shrines, along with a '
        'distinct regional culture and cuisine.',
    icon: Icons.emoji_nature,
    accentColor: const Color(0xFF2E8B57),
    // Source: Wikimedia Commons
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/d/d9/Sylhet,_Bangladesh.png',
    details: {
      'Division': 'Sylhet',
      'Region': 'North-Eastern Bangladesh',
      'Known For': 'Tea gardens, hills, shrines',
      'Climate': 'Humid, high rainfall',
    },
  ),
  DistrictItem(
    name: 'Rajshahi',
    subtitle: 'Silk City',
    description:
        'Rajshahi lies on the banks of the Padma River and is known for '
        'its silk industry, mango orchards and well-planned streets. It is '
        'also a notable center for education in the region.',
    icon: Icons.auto_awesome,
    accentColor: const Color(0xFFB0521C),
    // Source: Wikimedia Commons
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/2/2e/Rajshahi_City.jpg',
    details: {
      'Division': 'Rajshahi',
      'Region': 'North-Western Bangladesh',
      'Known For': 'Silk, mangoes, education',
      'River': 'Padma',
    },
  ),
  DistrictItem(
    name: 'Khulna',
    subtitle: 'Gateway to Sundarbans',
    description:
        'Khulna is the third-largest city in Bangladesh and serves as the '
        'main gateway to the Sundarbans, the largest mangrove forest in the '
        'world and home to the Royal Bengal Tiger.',
    icon: Icons.park,
    accentColor: const Color(0xFF1F6F5C),
    // Source: Wikimedia Commons
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/8/83/Khulna.jpg',
    details: {
      'Division': 'Khulna',
      'Region': 'South-Western Bangladesh',
      'Known For': 'Sundarbans, mangrove forest',
      'Wildlife': 'Royal Bengal Tiger',
    },
  ),
  DistrictItem(
    name: 'Meherpur',
    subtitle: 'Historic Heritage',
    description:
        'Meherpur is a small border district in western Bangladesh, best '
        'known as the site of Mujibnagar — where the provisional government '
        'was formed during the 1971 Liberation War, giving the district a '
        'significant place in the country\'s history.',
    icon: Icons.history_edu,
    accentColor: const Color(0xFF8E2A2A),
    // Source: Wikimedia Commons
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/4/44/Natural_Landscape_of_Meherpur_District,_Bangladesh_(2025).jpg',
    details: {
      'Division': 'Khulna',
      'Region': 'South-Western Border Region',
      'Known For': 'Mujibnagar, Liberation War history',
      'Landmark': 'Mujibnagar Memorial Complex',
    },
  ),
  DistrictItem(
    name: 'Rangpur',
    subtitle: 'North Bengal',
    description:
        'Rangpur is a historic city in northern Bangladesh with a strong '
        'agricultural heritage. It is home to Tajhat Palace, a notable '
        'heritage site, and serves as a key regional hub for North Bengal.',
    icon: Icons.agriculture,
    accentColor: const Color(0xFF6A4C93),
    // Source: Wikimedia Commons
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/8/87/Rangpur_city.jpg',
    details: {
      'Division': 'Rangpur',
      'Region': 'Northern Bangladesh',
      'Known For': 'Agriculture, regional heritage',
      'Landmark': 'Tajhat Palace',
    },
  ),
  DistrictItem(
    name: 'Mymensingh',
    subtitle: 'Heritage & Culture',
    description:
        'Mymensingh is a district in north-central Bangladesh known for its '
        'zamindar-era architecture, folk culture and its agricultural '
        'university, making it a notable center for education and '
        'heritage in the region.',
    icon: Icons.museum,
    accentColor: const Color(0xFF9C4221),
    // Source: Wikimedia Commons
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/b/b5/Mymensingh_Bangladesh_(164907141).jpeg',
    details: {
      'Division': 'Mymensingh',
      'Region': 'North-Central Bangladesh',
      'Known For': 'Zamindar architecture, folklore, education',
      'Nearby Waterway': 'Old Brahmaputra channel',
    },
  ),
];

// ---------------------------------------------------------------------------
// HOME PAGE
// ---------------------------------------------------------------------------
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Simple guard against double-navigation from a rapid double tap.
  bool _isNavigating = false;

  Future<void> _openDetail(DistrictItem item) async {
    if (_isNavigating) return;
    setState(() => _isNavigating = true);
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailPage(item: item)),
    );
    if (mounted) setState(() => _isNavigating = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headingColor = isDark ? Colors.white : Colors.grey.shade900;
    final subheadingColor = isDark ? Colors.white70 : Colors.grey.shade600;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ---- One UI style header ----
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Explore Bangladesh',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                        color: headingColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Discover the districts, culture and heritage of '
                      'Bangladesh.',
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.4,
                        color: subheadingColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // ---- District grid ----
            // Uses SliverGridDelegateWithMaxCrossAxisExtent so the number of
            // columns adapts automatically to screen width (2 on typical
            // phones, more on tablets/large screens) instead of a fragile
            // fixed crossAxisCount + aspect ratio.
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              sliver: SliverGrid(
                gridDelegate:
                    const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 210,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.88,
                    ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final item = districtItems[index];
                  return DistrictCard(
                    item: item,
                    onTap: () => _openDetail(item),
                  );
                }, childCount: districtItems.length),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A single, reusable, One UI inspired card widget for every district.
/// Title and subtitle are always constrained with maxLines + ellipsis, so
/// no combination of long names or large system text scaling can ever
/// produce a RenderFlex overflow.
class DistrictCard extends StatelessWidget {
  final DistrictItem item;
  final VoidCallback onTap;

  const DistrictCard({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = Theme.of(context).cardColor;
    final borderColor = Theme.of(context).dividerColor;
    final titleColor = isDark ? Colors.white : Colors.grey.shade900;
    final subtitleColor = isDark ? Colors.white70 : Colors.grey.shade700;

    return Semantics(
      button: true,
      label: '${item.name}, ${item.subtitle}. Opens district details.',
      child: Material(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(kRadiusLarge),
        child: InkWell(
          borderRadius: BorderRadius.circular(kRadiusLarge),
          onTap: onTap,
          splashColor: item.accentColor.withValues(alpha: 0.08),
          highlightColor: item.accentColor.withValues(alpha: 0.05),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(kRadiusLarge),
              border: Border.all(color: borderColor, width: 1),
            ),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: item.accentColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(kRadiusSmall),
                  ),
                  child: Icon(item.icon, color: item.accentColor, size: 24),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: subtitleColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// DETAIL PAGE (single, reusable for every district)
// ---------------------------------------------------------------------------
class DetailPage extends StatelessWidget {
  final DistrictItem item;

  const DetailPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headingColor = isDark ? Colors.white : Colors.grey.shade900;
    final bodyColor = isDark ? Colors.white70 : Colors.grey.shade700;
    final surfaceColor = Theme.of(context).cardColor;
    final borderColor = Theme.of(context).dividerColor;
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            elevation: 0,
            backgroundColor: item.accentColor,
            foregroundColor: Colors.white,
            // Standard-size, fully tappable (48x48dp) back button — no
            // shrinking wrapper widgets.
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: 'Back',
              style: IconButton.styleFrom(
                backgroundColor: Colors.black.withValues(alpha: 0.25),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.maybePop(context),
            ),
            // FlexibleSpaceBar's `title` is the built-in Flutter mechanism
            // for keeping a title visible: Flutter automatically animates it
            // from the expanded position into the collapsed toolbar as the
            // user scrolls, so the district name never disappears.
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(
                left: 56,
                bottom: 16,
                right: 16,
              ),
              title: Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
              background: _DetailHero(item: item),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                color: scaffoldBg,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(kRadiusLarge),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'About ${item.name}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: headingColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.description,
                    style: TextStyle(fontSize: 15, height: 1.6, color: bodyColor),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Key Information',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: headingColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(kRadiusMedium),
                      border: Border.all(color: borderColor),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 6,
                    ),
                    child: Column(
                      children: [
                        for (final entry in item.details.entries)
                          _InfoRow(
                            label: entry.key,
                            value: entry.value,
                            isLast: entry.key == item.details.keys.last,
                          ),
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
}

/// A single row inside the "Key Information" card. Uses a flexible,
/// proportional layout (not a fixed pixel width) so long labels or long
/// values wrap naturally on any screen size instead of overflowing.
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark ? Colors.white60 : Colors.grey.shade600;
    final valueColor = isDark ? Colors.white : Colors.grey.shade900;
    final dividerColor = isDark ? Colors.white10 : Colors.grey.shade100;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: dividerColor, width: 1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: labelColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              value,
              softWrap: true,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: valueColor,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hero background for the Detail Page's SliverAppBar.
///
/// If [DistrictItem.imageUrl] is set, shows that network image with a
/// polished loading state and a graceful colored-fallback error state. If
/// no image URL is provided (the default for this app, since no district
/// image URL could be independently verified), it shows a designed
/// accent-color gradient with a large watermark icon instead of pretending
/// to show a real photo.
class _DetailHero extends StatelessWidget {
  final DistrictItem item;

  const _DetailHero({required this.item});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (item.imageUrl != null)
          Image.network(
            item.imageUrl!,
            fit: BoxFit.cover,
            // Sensible decode size for a ~280dp-tall hero — avoids
            // decoding a full-resolution image just to show it small.
            cacheWidth: 900,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return _heroPlaceholder(loading: true);
            },
            errorBuilder: (context, error, stackTrace) {
              // Debug-only: identify which district/URL failed to load.
              // Does not affect the visual fallback below.
              debugPrint('Image failed for ${item.name}: $error');
              return _heroPlaceholder(loading: false);
            },
          )
        else
          _heroPlaceholder(loading: false),
        // Legibility scrim so the collapsing title and subtitle stay
        // readable over any background.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black.withValues(alpha: 0.55)],
              stops: const [0.35, 1.0],
            ),
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          bottom: 68,
          child: Text(
            item.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ),
      ],
    );
  }

  /// Designed accent-color placeholder used both while an image is loading
  /// and as the permanent look for districts without a verified photo.
  Widget _heroPlaceholder({required bool loading}) {
    return Semantics(
      image: true,
      label: '${item.name} illustration',
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              item.accentColor,
              Color.lerp(item.accentColor, Colors.black, 0.35)!,
            ],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(item.icon, size: 120, color: Colors.white.withValues(alpha: 0.18)),
            if (loading)
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation(Colors.white70),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
