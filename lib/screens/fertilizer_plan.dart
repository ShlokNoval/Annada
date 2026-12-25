typedef ProductWeights = ({double urea, double ssp, double mop});

/// Reference SSP labels. Never infer undeclared trace elements from the grade.
enum SspLabel {
  standard('16% P₂O₅ · 11% S'),
  calcium('16% P₂O₅ · 11% S · 19% Ca'),
  zinc('16% P₂O₅ · 11% S · 19% Ca · 0.5% Zn'),
  boron('16% P₂O₅ · 11% S · 19% Ca · 0.2–0.3% B');

  const SspLabel(this.analysis);
  final String analysis;
  String get reference => switch (this) {
        SspLabel.boron =>
          'https://www.coromandel.biz/wp-content/uploads/2025/02/gromor-boro.pdf#page=1',
        SspLabel.zinc => 'https://www.coromandel.biz/gromor-magik/',
        _ => 'https://www.coromandel.biz/gromor-ssp/'
      };
}

extension NutrientSupply on ProductWeights {
  // Use the unrounded product amounts. Null denotes no label guarantee.
  ({
    double n,
    double phosphate,
    double potash,
    double sulphur,
    double? calcium,
    (double, double)? boron,
    double? zinc
  }) supplied(SspLabel label) => (
        n: urea * .46,
        phosphate: ssp * .16,
        potash: mop * .60,
        sulphur: ssp * .11,
        calcium: label == SspLabel.standard ? null : ssp * .19,
        boron: label == SspLabel.boron ? (ssp * .002, ssp * .003) : null,
        zinc: label == SspLabel.zinc ? ssp * .005 : null
      );
}

// Seasonal N, P2O5, K2O targets in kg/ha. Restricted to the listed
// production systems. These are regional references, not soil test results.
enum CropGuide {
  timelyWheat(120, 60, 40, wheatSource),
  lateWheat(90, 60, 40, wheatSource),
  hybridMaize(250, 75, 75,
      'https://agritech.tnau.ac.in/agriculture/agri_maize_irrigated_maize.html'),
  hybridRice(175, 60, 60, riceSource),
  shortRice(150, 50, 50, riceSource),
  // TNAU basal plus top-dressing nitrogen.
  smallOnion(30 + 30, 60, 30, onionSource),
  bellaryOnion(50 + 50, 150, 75, onionSource),
  vidarbhaSoy(
      30, 60, 30, 'https://pdkv.ac.in/Circulars/Recom-2021English.pdf#page=6'),
  jharkhandTimely(150, 60, 40, jharkhandSource),
  jharkhandLate(90, 30, 20, jharkhandSource),
  punjabHD(150, 60, 40, hdSource),
  haryanaHD(150, 60, 40, hdSource),
  delhiHD(150, 60, 40, hdSource),
  modanLocal(40, 20, 30, kauSource),
  onattukkaraDhanya(60, 30, 30, kauSource),
  nagalandMaize(120, 60, 40, nagalandSource),
  mhMaize(120, 60, 40, kharif, 'Maharashtra', 'Maize'),
  mhSoy(50, 75, 40, kharif, 'Maharashtra', 'Soyabean'),
  jhPaddy(80, 40, 20, kharif, 'Jharkhand', 'Rice'),
  tnBrinjal(100, 50, 30, brinjalSource, 'Tamil Nadu', 'Brinjal'),
  tnHybridBrinjal(200, 150, 100, brinjalSource, 'Tamil Nadu', 'Brinjal'),
  tnGarlic(75, 75, 75, onionSource, 'Tamil Nadu', 'Garlic'),
  apRice(40, 20, 20, kharif, 'Arunachal Pradesh', 'Rice'),
  apMaize(60, 40, 40, kharif, 'Arunachal Pradesh', 'Maize'),
  hpRice(90, 40, 40, kharif, 'Himachal Pradesh', 'Rice'),
  hpHybridHigh(120, 60, 40, kharif, 'Himachal Pradesh', 'Maize'),
  hpHybridLow(90, 45, 30, kharif, 'Himachal Pradesh', 'Maize'),
  hpLocalHigh(80, 40, 30, kharif, 'Himachal Pradesh', 'Maize'),
  hpLocalLow(60, 30, 20, kharif, 'Himachal Pradesh', 'Maize'),
  hpSoy(20, 60, 40, kharif, 'Himachal Pradesh', 'Soyabean'),
  hpUrd(20, 40, 20, kharif, 'Himachal Pradesh', 'Black Gram(Urd Beans)(Whole)'),
  mizGroundnut(20, 60, 40, kharif, 'Mizoram', 'Groundnut'),
  biharGroundnut(20, 40, 30, kharif, 'Bihar', 'Groundnut'),
  jammuHD(150, 60, 40, hdSource, 'Jammu and Kashmir', 'Wheat'),
  hpHD(150, 60, 40, hdSource, 'Himachal Pradesh', 'Wheat'),
  marathMaize(100, 75, 75, kharif, 'Maharashtra', 'Maize'),
  marathSorghum(80, 40, 40, kharif, 'Maharashtra', 'Jowar(Sorghum)'),
  marathRain(120, 60, 60, kharif, 'Maharashtra', 'Cotton'),
  marathIrr(150, 75, 75, kharif, 'Maharashtra', 'Cotton'),
  mpSoy(25, 60, 40, kharif, 'Madhya Pradesh', 'Soyabean'),
  cgSoy(25, 60, 40, kharif, 'Chhattisgarh', 'Soyabean'),
  kaIrr(36, 36, 25, kharif, 'Karnataka', 'Sunflower/Sunflower Seed'),
  kaRain(15, 20, 15, kharif, 'Karnataka', 'Sunflower/Sunflower Seed'),
  mnTom(120, 80, 80, kharif, 'Manipur', 'Tomato'),
  mnBrinjal(120, 80, 60, kharif, 'Manipur', 'Brinjal'),
  mnOkra(120, 80, 60, kharif, 'Manipur', 'Bhindi(Ladies Finger)'),
  mnChilli(100, 50, 50, kharif, 'Manipur', 'Green Chilli'),
  gjTom(100, 50, 50, kharif, 'Gujarat', 'Tomato'),
  ukHD(150, 60, 40, hdSource, 'Uttarakhand', 'Wheat');

  static const brinjalSource =
      'https://agritech.tnau.ac.in/horticulture/horti_vegetables_brinjal_manuring.html';
  static const kharif =
      'https://icar.gov.in/sites/default/files/Circulars/ICAR%20En-Kharif%20Agro-Advisories%20for%20Farmers%202025.pdf';
  // Printed page numbers, independent of PDF viewer offsets.
  int? get page => switch (this) {
        marathMaize => 145,
        marathSorghum => 148,
        marathRain || marathIrr => 146,
        mpSoy => 135,
        cgSoy => 42,
        kaRain || kaIrr => 112,
        mnTom || mnBrinjal || mnOkra || mnChilli => 165,
        gjTom => 60,
        mhMaize => 154,
        mhSoy => 155,
        jhPaddy => 104,
        apRice => 19,
        apMaize => 20,
        hpRice => 71,
        hpHybridHigh || hpHybridLow || hpLocalHigh || hpLocalLow => 70,
        hpSoy || hpUrd => 72,
        mizGroundnut => 174,
        biharGroundnut => 35,
        _ => null,
      };
  String get crop =>
      _crop ??
      switch (this) {
        hybridMaize || nagalandMaize => 'Maize',
        hybridRice || shortRice || modanLocal || onattukkaraDhanya => 'Rice',
        smallOnion || bellaryOnion => 'Onion',
        vidarbhaSoy => 'Soyabean',
        _ => 'Wheat'
      };
  // Day zero is sowing/planting or transplanting as specified by the guide.
  // kg/ha of N, P2O5 and K2O. Never infer an application from a growth stage.
  List<NutrientSplit> get splits => switch (this) {
        marathMaize => const [
            NutrientSplit('0', 50, 75, 75),
            NutrientSplit('30', 50)
          ],
        marathSorghum => const [
            NutrientSplit('0', 40, 40, 40),
            NutrientSplit('30', 40)
          ],
        marathRain => const [
            NutrientSplit('0', 48, 60, 60),
            NutrientSplit('30', 36),
            NutrientSplit('60', 36)
          ],
        // ICAR p.146 irrigated cotton percentages do not total 100%. Omit timing.
        mhMaize => const [
            NutrientSplit('0', 60, 60, 40),
            NutrientSplit('30', 30),
            NutrientSplit('50', 30)
          ],
        mhSoy => const [NutrientSplit('0', 50, 75, 40)],
        hybridMaize => const [
            NutrientSplit('0', 62.5, 75, 75),
            NutrientSplit('25', 125),
            NutrientSplit('45', 62.5)
          ],
        smallOnion => const [
            NutrientSplit('0', 30, 60, 30),
            NutrientSplit('30', 30)
          ],
        bellaryOnion => const [
            NutrientSplit('0', 50, 150, 75),
            NutrientSplit('30', 50)
          ],
        tnGarlic => const [
            NutrientSplit('0', 40, 75, 75),
            NutrientSplit('45', 35)
          ],
        tnBrinjal => const [
            NutrientSplit('0', 50, 50, 30),
            NutrientSplit('30', 50)
          ],
        tnHybridBrinjal => const [
            NutrientSplit('0', 100, 150, 100),
            NutrientSplit('30', 100)
          ],
        jhPaddy => const [
            NutrientSplit('0', 40, 40, 20),
            NutrientSplit('30–35', 20),
            NutrientSplit('50–60', 20)
          ],
        hpRice => const [
            NutrientSplit('0', 45, 40, 40),
            NutrientSplit('21', 22.5),
            NutrientSplit('42', 22.5)
          ],
        jharkhandTimely => const [
            NutrientSplit('0', 75, 60, 40),
            NutrientSplit('21', 37.5),
            NutrientSplit('45', 37.5)
          ],
        jharkhandLate => const [
            NutrientSplit('0', 45, 30, 20),
            NutrientSplit('21', 22.5),
            NutrientSplit('45', 22.5)
          ],
        _ => const [],
      };

  static const kauSource =
      'https://kau.in/sites/default/files/documents/pop2016.pdf#page=24';
  static const nagalandSource =
      'https://icar.gov.in/sites/default/files/Circulars/ICAR-En-Kharif-Agro-Advisories-for-Farmers-2025.pdf#page=195';

  static const jharkhandSource =
      'https://www.icar.gov.in/sites/default/files/2022-09/Rabi-Agro-Advisory-2021-22_0.pdf#page=199';
  static const hdSource =
      'https://www.icar.gov.in/sites/default/files/Circulars/TESTINGCROPVARIETIESFG-2016_2.pdf#page=161';
  String get region =>
      _region ??
      switch (this) {
        timelyWheat || lateWheat || vidarbhaSoy => 'Maharashtra',
        jharkhandTimely || jharkhandLate => 'Jharkhand',
        punjabHD => 'Punjab',
        haryanaHD => 'Haryana',
        delhiHD => 'Delhi',
        nagalandMaize => 'Nagaland',
        onattukkaraDhanya || modanLocal => 'Kerala',
        _ => 'Tamil Nadu'
      };
  String get publisher => switch (source) {
        wheatSource => 'MPKV',
        jharkhandSource || hdSource || nagalandSource || kharif => 'ICAR',
        kauSource => 'KAU',
        _ => this == vidarbhaSoy ? 'PDKV' : 'TNAU'
      };

  const CropGuide(this.n, this.p, this.k, this.source,
      [this._region, this._crop]);
  final String? _region, _crop;
  final int n, p, k;
  final String source;
  static const wheatSource =
      'https://mpkv.ac.in/Uploads/Research/4.%20Wheat_20200110053545.pdf#page=3';
  static const riceSource =
      'https://agritech.tnau.ac.in/govt_schemes_services/aas/paddy.html';
  static const onionSource =
      'https://agritech.tnau.ac.in/horticulture/horti_veg_fert_onion.html';
  static const gradesSource =
      'https://www.agritech.tnau.ac.in/agriculture/agri_nutrientmgt_priceoffertilizers.html';

  ProductWeights? estimate(double area, {required bool hectares}) {
    return convertNutrients(
        area, hectares, n.toDouble(), p.toDouble(), k.toDouble());
  }
}

class NutrientSplit {
  const NutrientSplit(this.day, this.n, [this.p = 0, this.k = 0]);
  final String day;
  final double n, p, k;
}

ProductWeights? convertNutrients(
    double area, bool hectares, double n, double p, double k) {
  if (!area.isFinite ||
      area <= 0 ||
      [n, p, k].any((x) => !x.isFinite || x < 0) ||
      n + p + k == 0) return null;
  final ha = area * (hectares ? 1 : 0.40468564224);
  final weights = (urea: ha * n / .46, ssp: ha * p / .16, mop: ha * k / .60);
  if ([
    weights.urea,
    weights.ssp,
    weights.mop
  ].any((v) => !v.isFinite || (v != 0 && v < .005) || v >= 1e15)) return null;
  return weights;
}

// ICAR Kharif Agro-Advisories 2025, printed contents. Shared chapters include Delhi and Puducherry.
const kharifPages = <String, int>{
  "Andaman and Nicobar Islands": 1,
  "Andhra Pradesh": 5,
  "Arunachal Pradesh": 19,
  "Assam": 24,
  "Bihar": 32,
  "Chhattisgarh": 39,
  "Goa": 46,
  "Gujarat": 49,
  "Haryana": 61,
  "Delhi": 61,
  "Himachal Pradesh": 68,
  "Jammu and Kashmir": 83,
  "Jharkhand": 104,
  "Karnataka": 110,
  "Kerala": 120,
  "Ladakh": 125,
  "Lakshadweep": 131,
  "Madhya Pradesh": 133,
  "Maharashtra": 139,
  "Manipur": 162,
  "Meghalaya": 168,
  "Mizoram": 172,
  "Nagaland": 178,
  "Odisha": 187,
  "Punjab": 191,
  "Rajasthan": 209,
  "Sikkim": 233,
  "Tamil Nadu": 237,
  "Puducherry": 237,
  "Telangana": 243,
  "Tripura": 250,
  "Uttar Pradesh": 253,
  "Uttarakhand": 264,
  "West Bengal": 280
};
