import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bangladesh District Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFF3F3F6),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1259A6),
          brightness: Brightness.light,
        ),
      ),
      home: const HomePage(),
    );
  }
}

/// -----------------------------------------------------------------------
/// MODEL
/// -----------------------------------------------------------------------
/// One reusable data model shared by every district card and the detail
/// page. Add a 10th district later by simply appending another [GridItem]
/// to [gridItems] — no other code needs to change.
class GridItem {
  final String name;
  final String subtitle;
  final String description;
  final IconData icon;
  final Color accentColor;
  final String imageUrl;
  final Map<String, String> details;

  const GridItem({
    required this.name,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.imageUrl,
    required this.details,
  });
}

/// -----------------------------------------------------------------------
/// SAMPLE DATA — 9 Districts of Bangladesh
/// -----------------------------------------------------------------------
final List<GridItem> gridItems = [
  GridItem(
    name: 'Dhaka',
    subtitle: 'Capital City',
    description:
        'Dhaka is the capital and largest city of Bangladesh, sitting on the '
        'banks of the Buriganga River. It is the political, economic and '
        'cultural heart of the country, known for its Mughal-era landmarks, '
        'dense rickshaw traffic and fast-growing skyline.',
    icon: Icons.location_city,
    accentColor: const Color(0xFF1259A6),
    imageUrl:
        'https://images.unsplash.com/photo-1590595656635-fef25ab84cfa?w=800',
    details: {
      'Division': 'Dhaka',
      'Region': 'Central Bangladesh',
      'Known For': 'Capital city, Lalbagh Fort, Old Dhaka',
      'River': 'Buriganga',
    },
  ),
  GridItem(
    name: 'Chattogram',
    subtitle: 'Port City',
    description:
        'Chattogram is the second-largest city in Bangladesh and home to the '
        'country\'s busiest seaport. Framed by hills and the Bay of Bengal, '
        'it serves as the main commercial and trading hub of the nation.',
    icon: Icons.anchor,
    accentColor: const Color(0xFF0E7C7B),
    imageUrl:
        'https://images.unsplash.com/photo-1494412651409-8963ce7935a7?w=800',
    details: {
      'Division': 'Chattogram',
      'Region': 'South-Eastern Bangladesh',
      'Known For': 'Sea port, hills, trade & commerce',
      'Coastline': 'Bay of Bengal',
    },
  ),
  GridItem(
    name: "Cox's Bazar",
    subtitle: 'Sea Beach',
    description:
        'Cox\'s Bazar is home to the world\'s longest unbroken natural sea '
        'beach, stretching over 120 kilometers along the Bay of Bengal. It '
        'is Bangladesh\'s most popular tourist destination for its beaches '
        'and coastal scenery.',
    icon: Icons.waves,
    accentColor: const Color(0xFF1B8A5A),
    imageUrl:
        'https://images.unsplash.com/photo-1519046904884-53103b34b206?w=800',
    details: {
      'Division': 'Chattogram',
      'Region': 'South-Eastern Coast',
      'Known For': 'Longest natural sea beach in the world',
      'Beach Length': '~120 km',
    },
  ),
  GridItem(
    name: 'Sylhet',
    subtitle: 'Tea & Nature',
    description:
        'Sylhet is a lush, hilly region in north-eastern Bangladesh famed '
        'for its sprawling tea gardens, rainforests and shrines. It is also '
        'known for its distinct culture and large expatriate community.',
    icon: Icons.emoji_nature,
    accentColor: const Color(0xFF2E8B57),
    imageUrl:
        'https://images.unsplash.com/photo-1546484396-fb3fc6f95f98?w=800',
    details: {
      'Division': 'Sylhet',
      'Region': 'North-Eastern Bangladesh',
      'Known For': 'Tea gardens, hills, shrines',
      'Climate': 'Humid, high rainfall',
    },
  ),
  GridItem(
    name: 'Rajshahi',
    subtitle: 'Silk City',
    description:
        'Rajshahi lies on the banks of the Padma River and is renowned for '
        'its silk industry, mango orchards and clean, well-planned streets. '
        'It is also a major center for education in the region.',
    icon: Icons.auto_awesome,
    accentColor: const Color(0xFFB0521C),
    imageUrl:
        'https://images.unsplash.com/photo-1500534623283-312aade485b7?w=800',
    details: {
      'Division': 'Rajshahi',
      'Region': 'North-Western Bangladesh',
      'Known For': 'Silk, mangoes, Padma River',
      'River': 'Padma',
    },
  ),
  GridItem(
    name: 'Khulna',
    subtitle: 'Gateway to Sundarbans',
    description:
        'Khulna is the third-largest city in Bangladesh and serves as the '
        'main gateway to the Sundarbans, the largest mangrove forest in the '
        'world and home to the Royal Bengal Tiger.',
    icon: Icons.park,
    accentColor: const Color(0xFF1F6F5C),
    imageUrl:
        'https://images.unsplash.com/photo-1544984243-ec57ea16fe25?w=800',
    details: {
      'Division': 'Khulna',
      'Region': 'South-Western Bangladesh',
      'Known For': 'Sundarbans, mangrove forest, Royal Bengal Tiger',
      'Nearby': 'Sundarbans National Park',
    },
  ),
  GridItem(
    name: 'Barishal',
    subtitle: 'River City',
    description:
        'Barishal is a riverine district in southern Bangladesh, crisscrossed '
        'by canals and rivers. It is often called the "Venice of Bengal" for '
        'its dependence on waterways and floating markets.',
    icon: Icons.directions_boat,
    accentColor: const Color(0xFF1D6FA5),
    imageUrl:
        'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=800',
    details: {
      'Division': 'Barishal',
      'Region': 'South-Central Bangladesh',
      'Known For': 'Rivers, canals, floating guava markets',
      'Nickname': 'Venice of Bengal',
    },
  ),
  GridItem(
    name: 'Rangpur',
    subtitle: 'North Bengal',
    description:
        'Rangpur is a historic city in the north of Bangladesh, known for '
        'its agricultural heritage, tobacco cultivation and the nearby '
        'Vinnojagat Prekshagrih. It serves as a key hub for the region.',
    icon: Icons.agriculture,
    accentColor: const Color(0xFF6A4C93),
    imageUrl:
        'https://images.unsplash.com/photo-1500382017468-9049fed747ef?w=800',
    details: {
      'Division': 'Rangpur',
      'Region': 'Northern Bangladesh',
      'Known For': 'Agriculture, tobacco, historic sites',
      'Notable': 'Tajhat Palace',
    },
  ),
  GridItem(
    name: 'Mymensingh',
    subtitle: 'Heritage & Culture',
    description:
        'Mymensingh sits along the Brahmaputra River and is known for its '
        'zamindar-era architecture, folk culture and agricultural '
        'university, making it a notable center for education and heritage.',
    icon: Icons.museum,
    accentColor: const Color(0xFF9C4221),
    imageUrl:
        'https://images.unsplash.com/photo-1461988320302-91bde64fc8e4?w=800',
    details: {
      'Division': 'Mymensingh',
      'Region': 'North-Central Bangladesh',
      'Known For': 'Zamindar architecture, folklore, education',
      'River': 'Brahmaputra (old channel)',
    },
  ),
];

/// -----------------------------------------------------------------------
/// HOME PAGE
/// -----------------------------------------------------------------------
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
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
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                        color: Colors.grey.shade900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Discover the districts, culture and heritage of '
                      'Bangladesh.',
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.4,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // ---- District grid ----
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              sliver: SliverGrid(
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.92,
                    ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final item = gridItems[index];
                  return GridCard(
                    item: item,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailPage(item: item),
                        ),
                      );
                    },
                  );
                }, childCount: gridItems.length),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A single, reusable, One UI inspired card widget for every district.
class GridCard extends StatelessWidget {
  final GridItem item;
  final VoidCallback onTap;

  const GridCard({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        splashColor: item.accentColor.withValues(alpha: 0.08),
        highlightColor: item.accentColor.withValues(alpha: 0.05),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.grey.shade200, width: 1),
          ),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: item.accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(item.icon, color: item.accentColor, size: 26),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// -----------------------------------------------------------------------
/// DETAIL PAGE (single, reusable for every district)
/// -----------------------------------------------------------------------
class DetailPage extends StatelessWidget {
  final GridItem item;

  const DetailPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F6),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            elevation: 0,
            backgroundColor: item.accentColor,
            foregroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(10),
              child: CircleAvatar(
                backgroundColor: Colors.black.withValues(alpha: 0.25),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: _DetailHero(item: item),
            ),
          ),
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -24),
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF3F3F6),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(28),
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
                        color: Colors.grey.shade900,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item.description,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.6,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'Key Information',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade900,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 6,
                      ),
                      child: Column(
                        children: item.details.entries.map((entry) {
                          final isLast = entry.key == item.details.keys.last;
                          return Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              border: isLast
                                  ? null
                                  : Border(
                                      bottom: BorderSide(
                                        color: Colors.grey.shade100,
                                        width: 1,
                                      ),
                                    ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 110,
                                  child: Text(
                                    entry.key,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade500,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    entry.value,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade900,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hero header for the Detail Page: image with graceful fallback, plus the
/// district name and subtitle overlaid at the bottom.
class _DetailHero extends StatelessWidget {
  final GridItem item;

  const _DetailHero({required this.item});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          item.imageUrl,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Container(
              color: item.accentColor.withValues(alpha: 0.25),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            // Clean colored fallback if the network image fails to load.
            return Container(
              color: item.accentColor,
              child: Center(
                child: Icon(item.icon, size: 72, color: Colors.white70),
              ),
            );
          },
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withValues(alpha: 0.65),
              ],
              stops: const [0.4, 1.0],
            ),
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          bottom: 28,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.subtitle,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
