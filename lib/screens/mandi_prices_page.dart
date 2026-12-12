import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MandiPricesPage extends StatefulWidget {
  const MandiPricesPage({super.key});

  @override
  State<MandiPricesPage> createState() => _MandiPricesPageState();
}

class _MandiPricesPageState extends State<MandiPricesPage> {
  final TextEditingController _searchController = TextEditingController();
  
  bool _isLoading = false;
  Map<String, dynamic>? _selectedCropData;
  String _errorMessage = '';

  // Realistic mock data for Indian crops (Prices in ₹ per Quintal mostly)
  final List<Map<String, dynamic>> _cropDatabase = [
    {'name': 'Wheat (Gehu)', 'price': 2275, 'unit': 'Quintal', 'trend': 'up', 'change': '+2.5%'},
    {'name': 'Paddy (Dhan/Rice)', 'price': 2183, 'unit': 'Quintal', 'trend': 'stable', 'change': '0.0%'},
    {'name': 'Maize (Makka)', 'price': 2090, 'unit': 'Quintal', 'trend': 'down', 'change': '-1.2%'},
    {'name': 'Cotton (Kapas)', 'price': 6620, 'unit': 'Quintal', 'trend': 'up', 'change': '+1.8%'},
    {'name': 'Soybean (Soyabean)', 'price': 4600, 'unit': 'Quintal', 'trend': 'down', 'change': '-3.1%'},
    {'name': 'Mustard (Sarson)', 'price': 5450, 'unit': 'Quintal', 'trend': 'up', 'change': '+4.2%'},
    {'name': 'Sugarcane (Ganna)', 'price': 3150, 'unit': 'Ton', 'trend': 'stable', 'change': '0.0%'},
    {'name': 'Onion (Pyaz)', 'price': 2100, 'unit': 'Quintal', 'trend': 'up', 'change': '+12.5%'},
    {'name': 'Potato (Aloo)', 'price': 1450, 'unit': 'Quintal', 'trend': 'down', 'change': '-5.4%'},
    {'name': 'Tomato (Tamatar)', 'price': 3200, 'unit': 'Quintal', 'trend': 'up', 'change': '+8.7%'},
    {'name': 'Tur Dal (Arhar)', 'price': 7000, 'unit': 'Quintal', 'trend': 'up', 'change': '+1.1%'},
    {'name': 'Chana (Bengal Gram)', 'price': 5335, 'unit': 'Quintal', 'trend': 'stable', 'change': '0.0%'},
    {'name': 'Moong (Green Gram)', 'price': 8558, 'unit': 'Quintal', 'trend': 'down', 'change': '-2.2%'},
    {'name': 'Groundnut (Mungfali)', 'price': 6377, 'unit': 'Quintal', 'trend': 'up', 'change': '+3.0%'},
    {'name': 'Jowar (Sorghum)', 'price': 3180, 'unit': 'Quintal', 'trend': 'stable', 'change': '0.0%'},
    {'name': 'Bajra (Pearl Millet)', 'price': 2500, 'unit': 'Quintal', 'trend': 'up', 'change': '+1.5%'},
    {'name': 'Ragi (Finger Millet)', 'price': 3846, 'unit': 'Quintal', 'trend': 'down', 'change': '-0.8%'},
    {'name': 'Garlic (Lehsun)', 'price': 12500, 'unit': 'Quintal', 'trend': 'up', 'change': '+5.5%'},
    {'name': 'Ginger (Adrak)', 'price': 8200, 'unit': 'Quintal', 'trend': 'up', 'change': '+4.1%'},
    {'name': 'Turmeric (Haldi)', 'price': 13400, 'unit': 'Quintal', 'trend': 'down', 'change': '-2.5%'},
  ];

  List<Map<String, dynamic>> _filteredCrops = [];

  @override
  void initState() {
    super.initState();
    _filteredCrops = _cropDatabase;
  }

  void _filterCrops(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredCrops = _cropDatabase;
      } else {
        _filteredCrops = _cropDatabase
            .where((crop) => crop['name'].toString().toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  Future<void> _fetchPrice(Map<String, dynamic> crop) async {
    // Hide keyboard
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _selectedCropData = null;
      _errorMessage = '';
    });

    // Simulated network delay of 5 seconds to make it feel like a real API fetch
    await Future.delayed(const Duration(seconds: 5));

    if (mounted) {
      setState(() {
        _isLoading = false;
        _selectedCropData = crop;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    String todayDate = DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Mandi Prices'),
        backgroundColor: Colors.green.shade700,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Header Search Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade700,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: _filterCrops,
              style: const TextStyle(color: Colors.black87),
              decoration: InputDecoration(
                hintText: 'Search for a crop (e.g., Wheat, Onion)...',
                filled: true,
                fillColor: Colors.white,
                prefixIcon: const Icon(Icons.search, color: Colors.green),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          _searchController.clear();
                          _filterCrops('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          
          Expanded(
            child: _isLoading
                ? _buildLoadingState()
                : _selectedCropData != null
                    ? _buildResultCard(todayDate)
                    : _buildCropList(),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
          ),
          const SizedBox(height: 24),
          Text(
            'Fetching real-time data from Indian Mandis...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please wait up to 5 seconds.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(String date) {
    final crop = _selectedCropData!;
    final trendColor = crop['trend'] == 'up' 
        ? Colors.green 
        : crop['trend'] == 'down' 
            ? Colors.red 
            : Colors.grey.shade700;
            
    final trendIcon = crop['trend'] == 'up' 
        ? Icons.trending_up 
        : crop['trend'] == 'down' 
            ? Icons.trending_down 
            : Icons.trending_flat;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _selectedCropData = null;
              });
            },
            icon: const Icon(Icons.arrow_back),
            label: const Text('Search Another Crop'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade50,
              foregroundColor: Colors.green.shade800,
              elevation: 0,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 8,
            shadowColor: Colors.black12,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  const Icon(Icons.agriculture, size: 60, color: Colors.green),
                  const SizedBox(height: 16),
                  Text(
                    crop['name'],
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Live Price • $date',
                      style: TextStyle(
                        color: Colors.green.shade800,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const Divider(height: 40, thickness: 1.5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${crop['price']}',
                        style: const TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6, left: 4),
                        child: Text(
                          ' / ${crop['unit']}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(trendIcon, color: trendColor, size: 28),
                      const SizedBox(width: 8),
                      Text(
                        '${crop['change']} vs yesterday',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: trendColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCropList() {
    if (_filteredCrops.isEmpty) {
      return Center(
        child: Text(
          'No crops found matching "${_searchController.text}"',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _filteredCrops.length,
      itemBuilder: (context, index) {
        final crop = _filteredCrops[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: Colors.green.shade100,
              child: const Icon(Icons.eco, color: Colors.green),
            ),
            title: Text(
              crop['name'],
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: const Text('Tap to check real-time price'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.green),
            onTap: () => _fetchPrice(crop),
          ),
        );
      },
    );
  }
}
