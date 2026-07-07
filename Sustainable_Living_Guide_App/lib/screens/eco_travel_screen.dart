import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/shared_widgets.dart';

class EcoTravelScreen extends StatefulWidget {
  const EcoTravelScreen({super.key});

  @override
  State<EcoTravelScreen> createState() => _EcoTravelScreenState();
}

class _EcoTravelScreenState extends State<EcoTravelScreen> {
  int _chipIndex = 0;
  final _chips = ['All', '🚆 Train', '🚌 Bus', '🚲 Cycle', '🏨 Hotels'];

  final _options = [
    _Travel('🚆', 'Intercity Train', 'Low-carbon commute between cities. 90% less CO₂ than flying.',
      '4.1g CO₂/km', '⭐⭐⭐⭐⭐', 'Recommended', AppColors.green, const Color(0xFFE8F5E9), 'train'),
    _Travel('🚌', 'Electric Bus', 'Zero-emission city transport with wide route coverage.',
      '6.2g CO₂/km', '⭐⭐⭐⭐', 'Good Choice', AppColors.teal, const Color(0xFFE0F7FA), 'bus'),
    _Travel('🚲', 'Cycle & E-Bike', 'Zero emissions, great for short trips and city exploration.',
      '0g CO₂/km', '⭐⭐⭐⭐⭐', 'Best!', const Color(0xFF558B2F), const Color(0xFFF1F8E9), 'cycle'),
    _Travel('🚗', 'Electric Car', 'Shared EV reduces per-person emissions significantly.',
      '22g CO₂/km', '⭐⭐⭐', 'If needed', AppColors.blue, const Color(0xFFE3F2FD), 'other'),
    _Travel('✈️', 'Flight', 'Highest carbon option. Consider carbon offsets if unavoidable.',
      '255g CO₂/km', '⭐', 'Avoid', AppColors.red, const Color(0xFFFFEBEE), 'other'),
  ];

  final _hotels = [
    _Hotel('🌿', 'EcoLodge Highlands', 'Solar powered, rainwater harvesting, zero plastic rooms.', '4.9 ★'),
    _Hotel('♻️', 'GreenStay Boutique', 'LEED certified, farm-to-table breakfast, bike rentals.', '4.7 ★'),
    _Hotel('🌊', 'Ocean Eco Resort', 'Coral restoration programs, electric shuttle, local produce.', '4.8 ★'),
  ];

  // ── Filter logic ──
  List<_Travel> get _filteredOptions {
    switch (_chipIndex) {
      case 1: return _options.where((o) => o.category == 'train').toList();
      case 2: return _options.where((o) => o.category == 'bus').toList();
      case 3: return _options.where((o) => o.category == 'cycle').toList();
      default: return _options;
    }
  }

  bool get _showTransport => _chipIndex != 4; // hide transport on Hotels tab
  bool get _showHotels    => _chipIndex == 0 || _chipIndex == 4;

  // ── Calculator ──
  final _kmCtrl = TextEditingController();
  String? _calcResult;
  int _calcMode = 0; // index into _options

  void _openCalculator() {
    _kmCtrl.clear();
    _calcResult = null;
    _calcMode   = 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          void calculate() {
            final km = double.tryParse(_kmCtrl.text.trim());
            if (km == null || km <= 0) return;

            const factors = [4.1, 6.2, 0.0, 22.0, 255.0];
            final grams   = factors[_calcMode] * km;
            final kg      = grams / 1000;
            setModal(() => _calcResult = kg < 1
              ? '${grams.toStringAsFixed(0)}g CO₂'
              : '${kg.toStringAsFixed(2)} kg CO₂');
          }

          return Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              top: 24, left: 20, right: 20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2))),
                ),
                const SizedBox(height: 18),
                const Text('🌍 Travel CO₂ Calculator',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.t1)),
                const SizedBox(height: 4),
                const Text('Apna transport aur distance dalo',
                  style: TextStyle(fontSize: 12, color: AppColors.t3)),
                const SizedBox(height: 16),

                // Transport selector
                const Text('Transport', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.t2)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _options.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 7),
                    itemBuilder: (_, i) {
                      final on = _calcMode == i;
                      return GestureDetector(
                        onTap: () => setModal(() { _calcMode = i; _calcResult = null; }),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: on ? AppColors.green : AppColors.bg,
                            border: Border.all(
                              color: on ? AppColors.green : AppColors.border, width: 1.5),
                            borderRadius: BorderRadius.circular(22)),
                          child: Text(
                            '${_options[i].emoji} ${_options[i].name.split(' ').first}',
                            style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700,
                              color: on ? Colors.white : AppColors.t3)),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 14),

                // Distance input
                const Text('Distance (km)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.t2)),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.bg,
                    border: Border.all(color: AppColors.border, width: 1.5),
                    borderRadius: BorderRadius.circular(12)),
                  child: TextField(
                    controller: _kmCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: const TextStyle(fontSize: 14, color: AppColors.t1),
                    decoration: const InputDecoration(
                      hintText: 'e.g. 250',
                      hintStyle: TextStyle(color: AppColors.t4, fontSize: 14),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      isDense: true,
                      suffixText: 'km',
                      suffixStyle: TextStyle(color: AppColors.t3, fontWeight: FontWeight.w600),
                    ),
                    onSubmitted: (_) => calculate(),
                  ),
                ),

                const SizedBox(height: 14),

                // Calculate button
                GestureDetector(
                  onTap: calculate,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.green,
                      borderRadius: BorderRadius.circular(13)),
                    child: const Center(
                      child: Text('Calculate CO₂',
                        style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
                    ),
                  ),
                ),

                // Result
                if (_calcResult != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.green6,
                      border: Border.all(color: AppColors.green.withOpacity(0.25)),
                      borderRadius: BorderRadius.circular(13)),
                    child: Column(children: [
                      const Text('Estimated Emissions',
                        style: TextStyle(fontSize: 11, color: AppColors.t3)),
                      const SizedBox(height: 4),
                      Text(_calcResult!,
                        style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.green)),
                      const SizedBox(height: 2),
                      Text('via ${_options[_calcMode].name}',
                        style: const TextStyle(fontSize: 11, color: AppColors.t3)),
                    ]),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _kmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          EcoPageHeader(title: '✈️ Eco Travel'),

          // Chips
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 11, 20, 0),
              itemCount: _chips.length,
              separatorBuilder: (_, __) => const SizedBox(width: 7),
              itemBuilder: (_, i) => EcoChip(
                label: _chips[i],
                selected: _chipIndex == i,
                onTap: () => setState(() => _chipIndex = i),
              ),
            ),
          ),

          const SizedBox(height: 4),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // CO2 Calculator card
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                    child: EcoCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          const Text('🌍', style: TextStyle(fontSize: 28)),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Travel CO₂ Calculator',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.t1)),
                                Text('Compare transport options for your route',
                                  style: TextStyle(fontSize: 11, color: AppColors.t3)),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: _openCalculator,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                              decoration: BoxDecoration(
                                color: AppColors.green,
                                borderRadius: BorderRadius.circular(9)),
                              child: const Text('Calculate',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Transport Options (hidden on Hotels tab)
                  if (_showTransport) ...[
                    SectionHeader(title: '🚆 Transport Options'),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: _filteredOptions.map((opt) => Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: EcoCard(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 48, height: 48,
                                  decoration: BoxDecoration(
                                    color: opt.bg,
                                    borderRadius: BorderRadius.circular(13)),
                                  child: Center(child: Text(opt.emoji,
                                    style: const TextStyle(fontSize: 22))),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(opt.name,
                                        style: const TextStyle(fontSize: 13,
                                          fontWeight: FontWeight.w700, color: AppColors.t1)),
                                      Text(opt.desc,
                                        style: const TextStyle(fontSize: 11,
                                          color: AppColors.t3, height: 1.3),
                                        maxLines: 2, overflow: TextOverflow.ellipsis),
                                      const SizedBox(height: 4),
                                      Text(opt.co2,
                                        style: TextStyle(fontSize: 11,
                                          fontWeight: FontWeight.w700, color: opt.color)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: opt.color.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(8)),
                                  child: Text(opt.badge,
                                    style: TextStyle(fontSize: 10,
                                      fontWeight: FontWeight.w700, color: opt.color)),
                                ),
                              ],
                            ),
                          ),
                        )).toList(),
                      ),
                    ),
                  ],

                  // Hotels (shown on All or Hotels tab)
                  if (_showHotels) ...[
                    SectionHeader(title: '🏨 Eco-Friendly Hotels'),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: _hotels.map((h) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: EcoCard(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            child: Row(
                              children: [
                                Container(
                                  width: 50, height: 50,
                                  decoration: BoxDecoration(
                                    color: AppColors.green6,
                                    borderRadius: BorderRadius.circular(13)),
                                  child: Center(child: Text(h.emoji,
                                    style: const TextStyle(fontSize: 24))),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(h.name,
                                        style: const TextStyle(fontSize: 13,
                                          fontWeight: FontWeight.w700, color: AppColors.t1)),
                                      Text(h.desc,
                                        style: const TextStyle(fontSize: 11,
                                          color: AppColors.t3, height: 1.35),
                                        maxLines: 2, overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                ),
                                Column(
                                  children: [
                                    Text(h.rating,
                                      style: const TextStyle(fontSize: 13,
                                        fontWeight: FontWeight.w800, color: AppColors.amber)),
                                    const EcoTag(label: 'Eco'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        )).toList(),
                      ),
                    ),
                  ],

                  // Tips (always visible)
                  SectionHeader(title: '💡 Travel Tips'),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: EcoCard(
                      child: Column(
                        children: [
                          '📦 Pack light — lighter luggage reduces fuel consumption',
                          '🧴 Use solid toiletries to avoid airport liquid restrictions',
                          '💧 Bring a reusable water bottle for the journey',
                          '🗺️ Explore local public transport at your destination',
                        ].map((t) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t.substring(0, 2), style: const TextStyle(fontSize: 18)),
                              const SizedBox(width: 8),
                              Expanded(child: Text(t.substring(2),
                                style: const TextStyle(fontSize: 12.5,
                                  color: AppColors.t2, height: 1.4))),
                            ],
                          ),
                        )).toList(),
                      ),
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

class _Travel {
  final String emoji, name, desc, co2, rating, badge, category;
  final Color color, bg;
  const _Travel(this.emoji, this.name, this.desc, this.co2, this.rating,
    this.badge, this.color, this.bg, this.category);
}

class _Hotel {
  final String emoji, name, desc, rating;
  const _Hotel(this.emoji, this.name, this.desc, this.rating);
}