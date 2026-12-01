import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

/// Interactive Guntha / Acre spray calculator for Maharashtra & Indian farmers.
///
/// Uses 40 Guntha = 1 Acre and 200 L water/Acre (5 L water/Guntha).
class DosageCalculatorCard extends StatefulWidget {
  final String diseaseClass;
  final String languageCode;

  const DosageCalculatorCard({
    super.key,
    required this.diseaseClass,
    required this.languageCode,
  });

  @override
  State<DosageCalculatorCard> createState() => _DosageCalculatorCardState();
}

class _DosageCalculatorCardState extends State<DosageCalculatorCard> {
  bool _useGuntha = true;
  double _gunthas = 20; // 20 Guntha = 0.5 Acre
  double _acres = 1.0;

  double get _effectiveAcres => _useGuntha ? (_gunthas / 40.0) : _acres;
  double get _waterLitres => _effectiveAcres * 200.0;
  int get _knapsackPumps => (_waterLitres / 15.0).ceil();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final areaLabel = _useGuntha
        ? '${_gunthas.round()} ${l10n.plotUnitGuntha} (${(_gunthas / 40.0).toStringAsFixed(2)} ${l10n.plotUnitAcre})'
        : '${_acres.toStringAsFixed(2)} ${l10n.plotUnitAcre} (${(_acres * 40).round()} ${l10n.plotUnitGuntha})';

    final dosageText = _buildDosageText();

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor, width: 1.2),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: scheme.secondary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.calculate_rounded,
                  color: scheme.secondary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.dosageCalcTitle,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.dosageCalcSubtitle,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment<bool>(
                value: true,
                label: Text(l10n.plotUnitGuntha),
                icon: const Icon(Icons.grid_view_rounded, size: 17),
              ),
              ButtonSegment<bool>(
                value: false,
                label: Text(l10n.plotUnitAcre),
                icon: const Icon(Icons.landscape_rounded, size: 17),
              ),
            ],
            selected: {_useGuntha},
            onSelectionChanged: (selection) {
              setState(() => _useGuntha = selection.first);
            },
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.plotSizeLabel,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                areaLabel,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          Slider(
            value: _useGuntha ? _gunthas : _acres,
            min: _useGuntha ? 1 : 0.25,
            max: _useGuntha ? 80 : 10,
            divisions: _useGuntha ? 79 : 39,
            activeColor: scheme.primary,
            onChanged: (v) {
              setState(() {
                if (_useGuntha) {
                  _gunthas = v.roundToDouble();
                } else {
                  _acres = (v * 4).round() / 4.0;
                }
              });
            },
          ),
          Text(
            l10n.gunthaAcreHint,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  label: l10n.waterNeededLabel,
                  value: '${_waterLitres.round()} L',
                  color: scheme.secondary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricTile(
                  label: l10n.sprayTankCount,
                  value: '$_knapsackPumps',
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            l10n.dosageRecommendationLabel,
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            dosageText,
            style: textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  String _buildDosageText() {
    final water = _waterLitres;
    final azoxyMl = (water * 1.0).round();
    final mancozebG = (water * 2.5).round();
    final pseudomonasSprayG = (water * 5.0).round();
    final trichodermaSoilKg = (_effectiveAcres * 1.0).toStringAsFixed(2);
    final imidaclopridMl = (water * 0.5).round();
    final thiamethoxamG = (water * 0.3).round();

    switch (widget.diseaseClass) {
      case 'Rust':
        return switch (widget.languageCode) {
          'mr' =>
            '• रासायनिक फवारणी: अझॉक्सिस्ट्रोबिन + डायफेनोकोनाझोल किंवा प्रोपिकोनाझोल $azoxyMl मि.ली. (१ मि.ली./लिटर) किंवा मॅन्कोझेब $mancozebG ग्रॅम (२.५ ग्रॅ./लिटर).\n'
            '• जैविक फवारणी: स्यूडोमोनास फ्लुरोसेन्स $pseudomonasSprayG ग्रॅम (५ ग्रॅ./लिटर).',
          'hi' =>
            '• रासायनिक छिड़काव: एज़ोक्सीस्ट्रोबिन + डाइफेनोकोनाज़ोल या प्रोपिकोनाज़ोल $azoxyMl मि.ली. (1 मि.ली./लीटर) या मैंकोज़ेब $mancozebG ग्राम (2.5 ग्रा./लीटर).\n'
            '• जैविक छिड़काव: स्यूडोमोनास फ्लोरोसेंस $pseudomonasSprayG ग्राम (5 ग्रा./लीटर).',
          _ =>
            '• Foliar fungicide: Azoxystrobin + Difenoconazole or Propiconazole $azoxyMl mL (1 mL/L) OR Mancozeb $mancozebG g (2.5 g/L).\n'
            '• Bio-agent spray: Pseudomonas fluorescens $pseudomonasSprayG g (5 g/L).',
        };
      case 'RedRot':
        return switch (widget.languageCode) {
          'mr' =>
            '• जमिनीत / खोडवा आळवणी: ट्रायकोडर्मा व्हिरीडी $trichodermaSoilKg किग्रॅ. शेणखतात मिसळून द्या (प्रति एकर १ किग्रॅ./२.५ किग्रॅ. हेक्टरी).\n'
            '• बेणे प्रक्रिया (लागवडीपूर्वी): कार्बेन्डाजिम २ ग्रॅ./लिटर किंवा अझॉक्सिस्ट्रोबिन + डायफेनोकोनाझोल १ मि.ली./लिटर द्रावण.',
          'hi' =>
            '• भूमि / पेड़ी उपचार: ट्राइकोडर्मा विरिडी $trichodermaSoilKg किग्रा. गोबर खाद में मिलाकर जड़ों के पास दें।\n'
            '• रोपाई से पहले सेट डुबोना: कार्बेन्डाजिम 2 ग्रा./लीटर या एज़ोक्सीस्ट्रोबिन + डाइफेनोकोनाज़ोल 1 मि.ली./लीटर घोल।',
          _ =>
            '• Soil / ratoon bio-drench: Trichoderma viride $trichodermaSoilKg kg mixed with farmyard manure/compost.\n'
            '• Pre-plant sett dip: Azoxystrobin + Difenoconazole (1 mL/L) or Carbendazim (2 g/L).',
        };
      case 'Mosaic':
      case 'Yellow':
        return switch (widget.languageCode) {
          'mr' =>
            '• मावा कीड (vector) नियंत्रणासाठी: इमिडाक्लोप्रिड १७.८% SL $imidaclopridMl मि.ली. (०.५ मि.ली./लिटर) किंवा थायोमेथोक्साम २५% WG $thiamethoxamG ग्रॅम (०.३ ग्रॅ./लिटर).\n'
            '• टीप: विषाणूवर थेट फवारणी नाही; रोगट बेटे उपटा.',
          'hi' =>
            '• माहू कीट (vector) नियंत्रण के लिए: इमिडाक्लोप्रिड 17.8% SL $imidaclopridMl मि.ली. (0.5 मि.ली./लीटर) या थायोमेथोक्साम 25% WG $thiamethoxamG ग्राम (0.3 ग्रा./लीटर).\n'
            '• नोट: वायरस की सीधी दवा नहीं है; रोगट पौधे उखाड़ें।',
          _ =>
            '• Aphid vector spray: Imidacloprid 17.8% SL $imidaclopridMl mL (0.5 mL/L) OR Thiamethoxam 25% WG $thiamethoxamG g (0.3 g/L).\n'
            '• Note: Rogue infected clumps; no chemical cures an infected plant.',
        };
      default:
        return switch (widget.languageCode) {
          'mr' =>
            '• निरोगी पिकावर फवारणीची गरज नाही.\n'
            '• खोडवा (ratoon) प्रतिबंधक पोषणासाठी ट्रायकोडर्मा व्हिरीडी $trichodermaSoilKg किग्रॅ. सेंद्रिय खतातून देऊ शकता.',
          'hi' =>
            '• स्वस्थ फसल पर किसी रासायनिक छिड़काव की आवश्यकता नहीं है।\n'
            '• पेड़ी (खोडवा) सुरक्षा के लिए ट्राइकोडर्मा विरिडी $trichodermaSoilKg किग्रा. गोबर खाद में दे सकते हैं।',
          _ =>
            '• No chemical spray needed on healthy cane.\n'
            '• For preventive ratoon (khodwa) soil health, apply Trichoderma viride $trichodermaSoilKg kg with compost.',
        };
    }
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
