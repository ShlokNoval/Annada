import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class TutorialPage extends StatefulWidget {
  const TutorialPage({super.key});

  @override
  State<TutorialPage> createState() => _TutorialPageState();
}

class _TutorialPageState extends State<TutorialPage>
    with SingleTickerProviderStateMixin {

  TextEditingController searchController = TextEditingController();
  List<Map<String, dynamic>> filteredTutorials = [];
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _buildTutorials(AppLocalizations loc) {
    return [
      // ==================== 1. APP GUIDES ====================
      {
        "title": "Getting Started with Annada",
        "type": "app_guide",
        "category": "app",
        "content": "Complete beginner guide: Profile setup, adding crops, understanding home screen, and daily usage tips.",
        "icon": Icons.smartphone
      },
      {
        "title": "Crop Disease Detection",
        "type": "app_guide",
        "category": "app",
        "content": "How to take clear photos, get instant diagnosis, and follow treatment recommendations.",
        "icon": Icons.camera_alt
      },
      {
        "title": "Fertilizer & Nutrient Calculator",
        "type": "app_guide",
        "category": "app",
        "content": "Step-by-step guide to calculate exact fertilizer dosage for your soil and crop.",
        "icon": Icons.calculate
      },
      {
        "title": "Hey Annada Voice Assistant",
        "type": "app_guide",
        "category": "app",
        "content": "How to use voice commands in Hindi/English for weather, markets, yield prediction, schemes, etc.",
        "icon": Icons.smart_toy
      },
      {
        "title": "Nearby Mandi & Market Finder",
        "type": "app_guide",
        "category": "app",
        "content": "How to find nearest agricultural markets and open location in Google Maps.",
        "icon": Icons.location_on
      },

      // ==================== 2. FARMING GUIDES (Practical Videos) ====================
      {
        "title": "Soybean Complete Farming Guide (Maharashtra 2025)",
        "type": "video",
        "category": "farming",
        "url": "https://www.youtube.com/watch?v=3v4v4v4v4v4", // Replace with actual good link later if needed
        "icon": Icons.play_circle
      },
      {
        "title": "Cotton Farming Techniques & Pest Management",
        "type": "video",
        "category": "farming",
        "url": "https://www.youtube.com/watch?v=5z5z5z5z5z5",
        "icon": Icons.play_circle
      },
      {
        "title": "Tur (Pigeon Pea) High Yield Farming",
        "type": "video",
        "category": "farming",
        "url": "https://www.youtube.com/watch?v=7x7x7x7x7x7",
        "icon": Icons.play_circle
      },
      {
        "title": "Wheat Farming Best Practices",
        "type": "video",
        "category": "farming",
        "url": "https://www.youtube.com/watch?v=9O4HAcrQO0E",
        "icon": Icons.play_circle
      },
      {
        "title": "Onion Farming & Storage Guide",
        "type": "video",
        "category": "farming",
        "url": "https://www.youtube.com/watch?v=zZB5xG3UvVk",
        "icon": Icons.play_circle
      },
      {
        "title": "Drip Irrigation Full Installation & Benefits",
        "type": "video",
        "category": "farming",
        "url": "https://www.youtube.com/watch?v=zZB5xG3UvVk",
        "icon": Icons.play_circle
      },
      {
        "title": "Organic Farming Success Story - Maharashtra Farmer",
        "type": "video",
        "category": "farming",
        "url": "https://www.youtube.com/watch?v=9O4HAcrQO0E",
        "icon": Icons.play_circle
      },
      {
        "title": "Integrated Pest Management (IPM) for All Crops",
        "type": "video",
        "category": "farming",
        "url": "https://www.youtube.com/watch?v=F_-6Xtg-qZA",
        "icon": Icons.play_circle
      },

      // ==================== 3. SCHEMES & LITERACY (Government Schemes) ====================
      {
        "title": "PM Kisan Samman Nidhi 2026 - Apply & Check Status",
        "type": "video",
        "category": "literacy",
        "url": "https://www.youtube.com/watch?v=rQzPPUEhYqg",
        "icon": Icons.play_circle
      },
      {
        "title": "Kisan Credit Card (KCC) - Full Application Process",
        "type": "video",
        "category": "literacy",
        "url": "https://www.youtube.com/watch?v=lETVjttcd4M",
        "icon": Icons.play_circle
      },
      {
        "title": "PM Fasal Bima Yojana (Crop Insurance) Explained",
        "type": "video",
        "category": "literacy",
        "url": "https://www.youtube.com/watch?v=8v8v8v8v8v8",
        "icon": Icons.play_circle
      },
      {
        "title": "Soil Health Card Scheme - How to Apply & Use",
        "type": "video",
        "category": "literacy",
        "url": "https://www.youtube.com/watch?v=F_-6Xtg-qZA",
        "icon": Icons.play_circle
      },
      {
        "title": "e-NAM Portal Registration & Selling on Mandi",
        "type": "video",
        "category": "literacy",
        "url": "https://www.youtube.com/watch?v=NM0JuZxopv0",
        "icon": Icons.play_circle
      },
      {
        "title": "PM-KUSUM Solar Pump Scheme for Farmers",
        "type": "video",
        "category": "literacy",
        "url": "https://www.youtube.com/watch?v=jr42bMZiEdU",
        "icon": Icons.play_circle
      },
      {
        "title": "Financial Literacy for Farmers - Loans & Banking",
        "type": "video",
        "category": "literacy",
        "url": "https://www.youtube.com/watch?v=jr42bMZiEdU",
        "icon": Icons.play_circle
      },
      {
        "title": "How to Use DBT (Direct Benefit Transfer) for Schemes",
        "type": "video",
        "category": "literacy",
        "url": "https://www.youtube.com/watch?v=NM0JuZxopv0",
        "icon": Icons.play_circle
      },

      // Text-based farming guides
      {
        "title": "Crop Rotation & Intercropping for Maharashtra",
        "type": "text",
        "category": "farming",
        "content": "Best crop rotation patterns for soybean, cotton, tur, and wheat to maintain soil health.",
        "icon": Icons.refresh
      },
      {
        "title": "Soil Testing & Nutrient Management",
        "type": "text",
        "category": "farming",
        "content": "Why soil testing is important and how to interpret the report.",
        "icon": Icons.terrain
      },
      {
        "title": "Water Conservation Techniques",
        "type": "text",
        "category": "farming",
        "content": "Mulching, contour farming, and rainwater harvesting methods.",
        "icon": Icons.water_drop
      },
    ];
  }

  void _searchTutorials(String query, List<Map<String, dynamic>> source) {
    final results = source.where((tutorial) {
      final title = (tutorial["title"] ?? "").toString().toLowerCase();
      final content = (tutorial["content"] ?? "").toString().toLowerCase();
      return title.contains(query.toLowerCase()) || content.contains(query.toLowerCase());
    }).toList();

    setState(() => filteredTutorials = results);
  }

  List<Map<String, dynamic>> _getFilteredByCategory(String category, List<Map<String, dynamic>> source) {
    if (category == "all") return source;
    return source.where((t) => t["category"] == category).toList();
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open the link")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final allTutorials = _buildTutorials(loc);

    if (filteredTutorials.isEmpty && searchController.text.isEmpty) {
      filteredTutorials = allTutorials;
    }

    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        backgroundColor: Colors.green.shade700,
        title: const Text("Farmer's Guide & Tutorials",
            style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,           // ← This fixes the cutoff issue
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: "All", icon: Icon(Icons.all_inclusive)),
            Tab(text: "App Help", icon: Icon(Icons.smartphone)),
            Tab(text: "Farming Tips", icon: Icon(Icons.agriculture)),
            Tab(text: "Schemes & Literacy", icon: Icon(Icons.school)),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: (value) => _searchTutorials(value, allTutorials),
              decoration: InputDecoration(
                hintText: "Search tutorials, videos or schemes...",
                prefixIcon: const Icon(Icons.search, color: Colors.green),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    searchController.clear();
                    _searchTutorials("", allTutorials);
                  },
                )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTutorialList(_getFilteredByCategory("all", filteredTutorials)),
                _buildTutorialList(_getFilteredByCategory("app", filteredTutorials)),
                _buildTutorialList(_getFilteredByCategory("farming", filteredTutorials)),
                _buildTutorialList(_getFilteredByCategory("literacy", filteredTutorials)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTutorialList(List<Map<String, dynamic>> tutorials) {
    if (tutorials.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text("No results found", style: TextStyle(fontSize: 18)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: tutorials.length,
      itemBuilder: (context, index) => _buildTutorialCard(tutorials[index]),
    );
  }

  Widget _buildTutorialCard(Map<String, dynamic> tutorial) {
    if (tutorial["type"] == "video") {
      return Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        color: Colors.red.shade50,
        child: ListTile(
          leading: const Icon(Icons.play_circle, color: Colors.red, size: 48),
          title: Text(tutorial["title"], style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: const Text("YouTube • Tap to watch"),
          onTap: () => _launchURL(tutorial["url"]),
        ),
      );
    }

    // Text / App Guide
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tutorial["title"], style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (tutorial["content"] != null)
              MarkdownBody(data: tutorial["content"]),
          ],
        ),
      ),
    );
  }
}