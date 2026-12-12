import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class FertilizerCalculatorPage extends StatefulWidget {
  const FertilizerCalculatorPage({super.key});

  @override
  _FertilizerCalculatorPageState createState() =>
      _FertilizerCalculatorPageState();
}

class _FertilizerCalculatorPageState
    extends State<FertilizerCalculatorPage> {

  String unit = "acre";
  String? selectedCrop, selectedSoil, selectedGrowthStage;

  final TextEditingController areaController = TextEditingController();
  double nitrogen = 0, phosphorus = 0, potassium = 0;
  String recommendedFertilizer = "";
  bool _isCalculating = false;

  // 🔥 Dynamic Localized Lists mapped to Emoji for better UI
  List<Map<String, String>> _getCrops(AppLocalizations loc) => [
    {"name": loc.crop_wheat, "emoji": "🌾"},
    {"name": loc.crop_rice, "emoji": "🍚"},
    {"name": loc.crop_corn, "emoji": "🌽"},
    {"name": loc.crop_soybean, "emoji": "🌱"},
    {"name": loc.crop_tomato, "emoji": "🍅"},
    {"name": loc.crop_potato, "emoji": "🥔"},
    {"name": loc.crop_carrot, "emoji": "🥕"},
    {"name": loc.crop_onion, "emoji": "🧅"},
    {"name": loc.crop_cabbage, "emoji": "🥬"},
    {"name": loc.crop_chili, "emoji": "🌶️"},
    {"name": loc.crop_banana, "emoji": "🍌"},
    {"name": loc.crop_apple, "emoji": "🍎"},
  ];

  List<String> _getSoils(AppLocalizations loc) => [
    loc.soil_sandy,
    loc.soil_clay,
    loc.soil_loam,
    loc.soil_silty,
    loc.soil_peaty,
    loc.soil_chalky,
    loc.soil_saline,
    loc.soil_red,
    loc.soil_black,
  ];

  List<String> _getGrowthStages(AppLocalizations loc) => [
    loc.stage_seedling,
    loc.stage_vegetative,
    loc.stage_flowering,
    loc.stage_fruiting,
    loc.stage_maturity,
    loc.stage_harvesting,
  ];

  void calculateFertilizer() {
    FocusScope.of(context).unfocus(); // Dismiss keyboard
    if (areaController.text.isEmpty || selectedCrop == null || selectedSoil == null || selectedGrowthStage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all details!"), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() {
      _isCalculating = true;
    });

    // Simulate a brief calculation delay for better UX
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      double area = double.tryParse(areaController.text) ?? 0;

      if (unit == "hectare") {
        area *= 2.471;
      }

      nitrogen = area * 50;
      phosphorus = area * 30;
      potassium = area * 40;

      recommendFertilizer();
      setState(() {
        _isCalculating = false;
      });
    });
  }

  void recommendFertilizer() {
    final loc = AppLocalizations.of(context)!;
    recommendedFertilizer = "";

    if (nitrogen >= 100) {
      recommendedFertilizer +=
      "🟢 Urea (46% N): ${((nitrogen / 46) * 100).toStringAsFixed(2)} kg\n";
    }
    if (phosphorus >= 50) {
      recommendedFertilizer +=
      "🔵 DAP (46% P): ${((phosphorus / 46) * 100).toStringAsFixed(2)} kg\n";
    }
    if (potassium >= 40) {
      recommendedFertilizer +=
      "🟠 MOP (60% K): ${((potassium / 60) * 100).toStringAsFixed(2)} kg\n";
    }

    if (recommendedFertilizer.isEmpty) {
      recommendedFertilizer = "✅ ${loc.noFertilizerNeeded}";
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    final crops = _getCrops(loc);
    final soils = _getSoils(loc);
    final stages = _getGrowthStages(loc);

    return Scaffold(
      backgroundColor: Colors.grey[100], // Softer background
      appBar: AppBar(
        title: Text(
          loc.fertilizerCalculatorTitle,
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.green[800],
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          // Background Gradient Header
          Container(
            height: 120,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green[800]!, Colors.green[600]!],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                
                // --- Area Input Card ---
                _buildModernCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.landscape, color: Colors.green),
                          const SizedBox(width: 8),
                          Text(loc.landArea, style: _sectionTitleStyle()),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: areaController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                              decoration: InputDecoration(
                                hintText: "0.0",
                                labelText: loc.enterArea,
                                filled: true,
                                fillColor: Colors.green[50],
                                prefixIcon: const Icon(Icons.square_foot, color: Colors.green),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Colors.green, width: 2),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: unit,
                                icon: const Icon(Icons.arrow_drop_down, color: Colors.green),
                                style: const TextStyle(fontSize: 18, color: Colors.black87, fontWeight: FontWeight.w600),
                                items: [
                                  DropdownMenuItem(value: "acre", child: Text(loc.acre)),
                                  DropdownMenuItem(value: "hectare", child: Text(loc.hectare)),
                                ],
                                onChanged: (newValue) {
                                  setState(() => unit = newValue!);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Quick Pick Chips for Area
                      Wrap(
                        spacing: 8,
                        children: ["1", "2", "5", "10"].map((val) => ActionChip(
                          label: Text(val),
                          backgroundColor: Colors.white,
                          side: BorderSide(color: Colors.green.shade200),
                          onPressed: () {
                            areaController.text = val;
                          },
                        )).toList(),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // --- Crop Selection ---
                Text(loc.selectCrop, style: _sectionTitleStyle()),
                const SizedBox(height: 10),
                SizedBox(
                  height: 110,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: crops.length,
                    itemBuilder: (context, index) {
                      final crop = crops[index];
                      final isSelected = selectedCrop == crop["name"];
                      return GestureDetector(
                        onTap: () => setState(() => selectedCrop = crop["name"]),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(right: 12),
                          width: 90,
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.green[600] : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? Colors.green[800]! : Colors.grey.shade300,
                              width: isSelected ? 2 : 1,
                            ),
                            boxShadow: [
                              if (isSelected)
                                BoxShadow(
                                  color: Colors.green.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(crop["emoji"]!, style: const TextStyle(fontSize: 32)),
                              const SizedBox(height: 8),
                              Text(
                                crop["name"]!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: isSelected ? Colors.white : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // --- Soil Selection ---
                Text(loc.selectSoilType, style: _sectionTitleStyle()),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: soils.map((soil) {
                    final isSelected = selectedSoil == soil;
                    return ChoiceChip(
                      label: Text(soil),
                      selected: isSelected,
                      selectedColor: Colors.brown[400],
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      backgroundColor: Colors.white,
                      side: BorderSide(color: isSelected ? Colors.brown : Colors.grey.shade300),
                      onSelected: (selected) {
                        setState(() => selectedSoil = selected ? soil : null);
                      },
                    );
                  }).toList(),
                ),

                const SizedBox(height: 20),

                // --- Growth Stage Selection ---
                Text(loc.growthStage, style: _sectionTitleStyle()),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: stages.map((stage) {
                    final isSelected = selectedGrowthStage == stage;
                    return ChoiceChip(
                      label: Text(stage),
                      selected: isSelected,
                      selectedColor: Colors.green[400],
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      backgroundColor: Colors.white,
                      side: BorderSide(color: isSelected ? Colors.green : Colors.grey.shade300),
                      onSelected: (selected) {
                        setState(() => selectedGrowthStage = selected ? stage : null);
                      },
                    );
                  }).toList(),
                ),

                const SizedBox(height: 30),

                // --- Calculate Button ---
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 5,
                    shadowColor: Colors.green.withOpacity(0.5),
                  ),
                  onPressed: calculateFertilizer,
                  child: _isCalculating
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                        )
                      : Text(
                          loc.calculateFertilizer,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.1),
                        ),
                ),

                const SizedBox(height: 30),

                // --- Result Card (Animated) ---
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                  child: nitrogen > 0 && !_isCalculating
                      ? Container(
                          key: const ValueKey(1),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.green.shade300, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.green.withOpacity(0.1),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.check_circle, color: Colors.green, size: 28),
                                  const SizedBox(width: 10),
                                  Text(
                                    loc.fertilizerRequirements,
                                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                                  ),
                                ],
                              ),
                              const Divider(height: 30, thickness: 1),
                              _buildResultRow("🌱", loc.cropType, selectedCrop ?? ""),
                              _buildResultRow("🌍", loc.soilType, selectedSoil ?? ""),
                              _buildResultRow("📈", loc.growthStageLabel, selectedGrowthStage ?? ""),
                              const SizedBox(height: 15),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  children: [
                                    _buildResultRow("💧", loc.nitrogenNeeded, "${nitrogen.toStringAsFixed(2)} kg"),
                                    _buildResultRow("🌿", loc.phosphorusNeeded, "${phosphorus.toStringAsFixed(2)} kg"),
                                    _buildResultRow("🟤", loc.potassiumNeeded, "${potassium.toStringAsFixed(2)} kg"),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text("🛒 ${loc.recommendedFertilizers}",
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.yellow.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.yellow.shade400),
                                ),
                                child: Text(
                                  recommendedFertilizer.trim(),
                                  style: const TextStyle(fontSize: 16, height: 1.5),
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(key: ValueKey(0)),
                ),
                
                const SizedBox(height: 40), // Bottom padding
              ],
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _sectionTitleStyle() {
    return TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: Colors.grey.shade800,
      letterSpacing: 0.5,
    );
  }

  Widget _buildModernCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildResultRow(String emoji, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 15, color: Colors.black87),
                children: [
                  TextSpan(text: "$label: ", style: const TextStyle(fontWeight: FontWeight.bold)),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}