import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/shared_widgets.dart';

class EnergyTipsScreen extends StatefulWidget {
  const EnergyTipsScreen({super.key});

  @override
  State<EnergyTipsScreen> createState() => _EnergyTipsScreenState();
}

class _EnergyTipsScreenState extends State<EnergyTipsScreen> {
  final _tips = [
    _Tip('💡', 'Switch to LED Bulbs', 'LED bulbs use 75% less energy and last 25x longer than incandescent ones.',
      'Saves ~\$75/year', 'Easy', const Color(0xFFFFFDE7), const Color(0xFFF9A825)),
    _Tip('🌡️', 'Smart Thermostat', 'Set 68°F in winter and 78°F in summer. Each degree saves ~1% energy.',
      'Saves ~\$100/year', 'Easy', const Color(0xFFE3F2FD), AppColors.blue),
    _Tip('🔌', 'Unplug Idle Devices', 'Standby power accounts for 10% of home energy use.',
      'Saves ~\$50/year', 'Easy', const Color(0xFFFFEBEE), AppColors.red),
    _Tip('🌊', 'Cold Water Laundry', '90% of washing energy goes to heating water. Use cold cycles.',
      'Saves ~\$40/year', 'Easy', const Color(0xFFE0F7FA), AppColors.teal),
    _Tip('☀️', 'Solar Panels', 'Generate your own electricity and reduce bills by up to 90%.',
      'Saves ~\$1,400/year', 'Advanced', const Color(0xFFFFF3E0), AppColors.amber),
    _Tip('🌬️', 'Ceiling Fans', 'Use ceiling fans to feel 4°F cooler and reduce AC usage.',
      'Saves ~\$30/year', 'Easy', const Color(0xFFF3E5F5), const Color(0xFF6A1B9A)),
  ];

  final List<int> _completed = [0, 3];

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: AppColors.t1,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          EcoPageHeader(title: '⚡ Energy Tips'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                children: [
                  const SizedBox(height: 12),

                  // Energy Score
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                          begin: Alignment.topLeft, end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('⚡ Energy Score', style: TextStyle(fontSize: 12, color: Colors.white70)),
                              const SizedBox(height: 2),
                              const Text('Good Saver!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white)),
                              const SizedBox(height: 4),
                              Text('${_completed.length}/${_tips.length} tips implemented',
                                style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.7))),
                            ],
                          ),
                          const Spacer(),
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 72, height: 72,
                                child: CircularProgressIndicator(
                                  value: _completed.length / _tips.length,
                                  strokeWidth: 7,
                                  backgroundColor: Colors.white.withOpacity(0.2),
                                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFA5D6A7)),
                                ),
                              ),
                              Text('${((_completed.length / _tips.length) * 100).toInt()}%',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Potential savings
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                    child: EcoCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          _savingPill('💰 \$295', 'Saved/year'),
                          const SizedBox(width: 10),
                          _savingPill('⚡ 1,200 kWh', 'Energy cut'),
                          const SizedBox(width: 10),
                          _savingPill('🌍 450 kg', 'CO₂ avoided'),
                        ],
                      ),
                    ),
                  ),

                  SectionHeader(title: '💡 Personalized Tips'),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: List.generate(_tips.length, (i) {
                        final tip = _tips[i];
                        final done = _completed.contains(i);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: EcoCard(
                            padding: EdgeInsets.zero,
                            child: IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Color sidebar
                                  Container(
                                    width: 5,
                                    decoration: BoxDecoration(
                                      color: tip.accentColor,
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(20), bottomLeft: Radius.circular(20),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                width: 38, height: 38,
                                                decoration: BoxDecoration(color: tip.bg, borderRadius: BorderRadius.circular(11)),
                                                child: Center(child: Text(tip.emoji, style: const TextStyle(fontSize: 18))),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(tip.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.t1)),
                                                    Row(
                                                      children: [
                                                        EcoTag(label: tip.difficulty,
                                                          bg: tip.difficulty == 'Easy' ? AppColors.green6 : const Color(0xFFFFF3E0),
                                                          fg: tip.difficulty == 'Easy' ? AppColors.green : AppColors.amber),
                                                        const SizedBox(width: 5),
                                                        Text(tip.savings, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.green)),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () => setState(() {
                                                  if (done) { _completed.remove(i); _toast('Tip unmarked'); }
                                                  else { _completed.add(i); _toast('Tip marked as done! ⚡'); }
                                                }),
                                                child: Container(
                                                  width: 28, height: 28,
                                                  decoration: BoxDecoration(
                                                    color: done ? AppColors.green : AppColors.green7,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Center(
                                                    child: Text(done ? '✓' : '○',
                                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                                                        color: done ? Colors.white : AppColors.t4)),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Text(tip.desc, style: const TextStyle(fontSize: 12, color: AppColors.t3, height: 1.45)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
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

  Widget _savingPill(String val, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(val, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.t1)),
          Text(label, style: const TextStyle(fontSize: 9.5, color: AppColors.t4)),
        ],
      ),
    );
  }
}

class _Tip {
  final String emoji, title, desc, savings, difficulty;
  final Color bg, accentColor;
  const _Tip(this.emoji, this.title, this.desc, this.savings, this.difficulty, this.bg, this.accentColor);
}
