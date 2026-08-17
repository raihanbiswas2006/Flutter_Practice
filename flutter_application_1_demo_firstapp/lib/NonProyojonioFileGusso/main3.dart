import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Grid Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F5FA),
      ),
      home: const HomePage(),
    );
  }
}

/// -----------------------------------------------------------------------
/// MODEL
/// -----------------------------------------------------------------------
/// A single, reusable data model for every grid card. Add more instances to
/// [gridItems] later (Grid 10, Grid 11, ...) without touching any UI code.
class GridItem {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String imageUrl;
  final Map<String, String> details;

  const GridItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.imageUrl,
    required this.details,
  });
}

/// -----------------------------------------------------------------------
/// SAMPLE DATA
/// -----------------------------------------------------------------------
/// The single source of truth for all grid cards. The Home Page and Detail
/// Page both read from this list — neither one hardcodes any item.
final List<GridItem> gridItems = [
  GridItem(
    title: 'Mountains',
    description:
        'Explore breathtaking mountain ranges and high-altitude trails perfect for adventurous hikers.',
    icon: Icons.terrain,
    color: Colors.teal,
    imageUrl:
        'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800',
    details: {
      'Category': 'Nature',
      'Difficulty': 'Hard',
      'Best Season': 'Summer',
      'Rating': '4.8 / 5',
    },
  ),
  GridItem(
    title: 'Beaches',
    description:
        'Relax on sun-soaked shores with crystal-clear water and soft golden sand.',
    icon: Icons.beach_access,
    color: Colors.orange,
    imageUrl:
        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800',
    details: {
      'Category': 'Nature',
      'Difficulty': 'Easy',
      'Best Season': 'Summer',
      'Rating': '4.6 / 5',
    },
  ),
  GridItem(
    title: 'City Life',
    description:
        'Discover vibrant cityscapes, bustling streets, and iconic skylines around the world.',
    icon: Icons.location_city,
    color: Colors.indigo,
    imageUrl:
        'https://images.unsplash.com/photo-1477959858617-67f85cf4f1df?w=800',
    details: {
      'Category': 'Urban',
      'Difficulty': 'Easy',
      'Best Season': 'All Year',
      'Rating': '4.4 / 5',
    },
  ),
  GridItem(
    title: 'Forests',
    description:
        'Wander through dense, green forests filled with wildlife and peaceful walking trails.',
    icon: Icons.forest,
    color: Colors.green,
    imageUrl:
        'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=800',
    details: {
      'Category': 'Nature',
      'Difficulty': 'Medium',
      'Best Season': 'Autumn',
      'Rating': '4.7 / 5',
    },
  ),
  GridItem(
    title: 'Desert',
    description:
        'Experience vast golden dunes and unforgettable sunsets in the open desert.',
    icon: Icons.wb_sunny,
    color: Colors.brown,
    imageUrl:
        'https://images.unsplash.com/photo-1509316785289-025f5b846b35?w=800',
    details: {
      'Category': 'Nature',
      'Difficulty': 'Hard',
      'Best Season': 'Winter',
      'Rating': '4.3 / 5',
    },
  ),
  GridItem(
    title: 'Lakes',
    description:
        'Enjoy calm, reflective waters surrounded by mountains and quiet campsites.',
    icon: Icons.water,
    color: Colors.blue,
    imageUrl:
        'https://images.unsplash.com/photo-1439066615861-d1af74d74000?w=800',
    details: {
      'Category': 'Nature',
      'Difficulty': 'Easy',
      'Best Season': 'Spring',
      'Rating': '4.5 / 5',
    },
  ),
  GridItem(
    title: 'Wildlife',
    description:
        'Get close to nature and observe animals in their natural habitats on guided safaris.',
    icon: Icons.pets,
    color: Colors.deepOrange,
    imageUrl:
        'https://images.unsplash.com/photo-1493246507139-91e8fad9978e?w=800',
    details: {
      'Category': 'Nature',
      'Difficulty': 'Medium',
      'Best Season': 'Summer',
      'Rating': '4.9 / 5',
    },
  ),
  GridItem(
    title: 'Architecture',
    description:
        'Marvel at stunning architectural landmarks that blend history with modern design.',
    icon: Icons.account_balance,
    color: Colors.purple,
    imageUrl:
        'https://images.unsplash.com/photo-1487958449943-2429e8be8625?w=800',
    details: {
      'Category': 'Urban',
      'Difficulty': 'Easy',
      'Best Season': 'All Year',
      'Rating': '4.6 / 5',
    },
  ),
  GridItem(
    title: 'Night Sky',
    description:
        'Gaze at brilliant stars far from city lights, perfect for astronomy enthusiasts.',
    icon: Icons.nights_stay,
    color: Colors.blueGrey,
    imageUrl:
        'https://images.unsplash.com/photo-1419242902214-272b3f66ee7a?w=800',
    details: {
      'Category': 'Nature',
      'Difficulty': 'Medium',
      'Best Season': 'Winter',
      'Rating': '4.8 / 5',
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
      appBar: AppBar(
        title: const Text('Grid Explorer'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          itemCount: gridItems.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.85,
          ),
          itemBuilder: (context, index) {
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
          },
        ),
      ),
    );
  }
}

/// A single dynamic card widget, reused for all 9 grid items.
class GridCard extends StatelessWidget {
  final GridItem item;
  final VoidCallback onTap;

  const GridCard({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 3,
      shadowColor: Colors.black26,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(item.icon, color: item.color, size: 28),
              ),
              const Spacer(),
              Text(
                item.title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// -----------------------------------------------------------------------
/// DETAIL PAGE (single, reusable for every grid item)
/// -----------------------------------------------------------------------
class DetailPage extends StatelessWidget {
  final GridItem item;

  const DetailPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: item.color,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                item.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(blurRadius: 8, color: Colors.black45)],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    item.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      // Clean fallback if the network image fails to load.
                      return Container(
                        color: item.color,
                        child: Icon(
                          item.icon,
                          size: 80,
                          color: Colors.white70,
                        ),
                      );
                    },
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        color: item.color.withValues(alpha: 0.3),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                          ),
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
                          Colors.black.withValues(alpha: 0.55),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'About',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.description,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Details',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Colors.grey.shade200),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Column(
                        children: item.details.entries.map((entry) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  entry.key,
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  entry.value,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
