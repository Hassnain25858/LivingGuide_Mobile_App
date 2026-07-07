import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/shared_widgets.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          // ── Hero Header ──
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Stack(
                children: [
                  Positioned(
                    top: -80, right: -70,
                    child: Container(
                      width: 260, height: 260,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.05),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -50, left: -40,
                    child: Container(
                      width: 150, height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.05),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                    child: Column(
                      children: [
                        // Back button row
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                width: 36, height: 36,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: const Center(
                                  child: Text('←',
                                    style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w700)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text('🌿', style: TextStyle(fontSize: 50)),
                        const SizedBox(height: 6),
                        const Text('EcoLiving',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 26, fontWeight: FontWeight.w900,
                            color: Colors.white,
                          )),
                        const SizedBox(height: 7),
                        Text(
                          'Empowering individuals to live sustainably\nand protect our planet for future generations.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.white.withOpacity(0.65),
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Stats Row ──
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Row(
              children: [
                _statCard('50K+', 'Active Users'),
                const SizedBox(width: 9),
                _statCard('120+', 'Eco Tips'),
                const SizedBox(width: 9),
                _statCard('4.8★', 'App Rating'),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // ── Cards ──
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              children: [
                _aboutCard('🎯', 'Our Mission',
                  'We believe small daily choices can create massive environmental change. EcoLiving helps you track, learn, and act on sustainable habits that matter.'),
                const SizedBox(height: 10),
                _aboutCard('🌍', 'Why We Built This',
                  'Climate change is the defining challenge of our generation. We built EcoLiving to make sustainable living accessible, measurable, and rewarding for everyone.'),
                const SizedBox(height: 10),
                _aboutCard('♻️', 'What We Offer',
                  'From carbon tracking and eco-product suggestions to community challenges and meal planning — EcoLiving is your all-in-one sustainability companion.'),
                const SizedBox(height: 10),
                _aboutCard('🤝', 'Join The Movement',
                  'Over 50,000 users are already reducing their footprint with EcoLiving. Every action counts. Start your eco journey today and inspire others around you.'),
                const SizedBox(height: 10),

                // Team section
                EcoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('👥 Our Team',
                        style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w800,
                          color: AppColors.t1,
                        )),
                      const SizedBox(height: 12),
                      _teamMember('🧑‍💻', 'Alex Johnson', 'Lead Developer & Founder'),
                      const Divider(color: AppColors.border, height: 16),
                      _teamMember('👩‍🎨', 'Sarah Chen', 'UI/UX Designer'),
                      const Divider(color: AppColors.border, height: 16),
                      _teamMember('👨‍🔬', 'Dr. Raj Patel', 'Environmental Advisor'),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // Version info
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.green7,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('EcoLiving v1.0.0  •  ',
                        style: TextStyle(fontSize: 12, color: AppColors.t4, fontWeight: FontWeight.w600)),
                      Text('Made with 💚 for Earth',
                        style: TextStyle(fontSize: 12, color: AppColors.t3, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String value, String label) {
    return Expanded(
      child: EcoCard(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
        child: Column(
          children: [
            Text(value,
              style: const TextStyle(
                fontSize: 19, fontWeight: FontWeight.w800,
                color: AppColors.green,
              )),
            const SizedBox(height: 1),
            Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 9.5, color: AppColors.t4)),
          ],
        ),
      ),
    );
  }

  Widget _aboutCard(String emoji, String title, String desc) {
    return EcoCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: AppColors.green6,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Center(child: Text(emoji, style: const TextStyle(fontSize: 22))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                  style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700,
                    color: AppColors.t1,
                  )),
                const SizedBox(height: 4),
                Text(desc,
                  style: const TextStyle(
                    fontSize: 12.5, color: AppColors.t3, height: 1.55,
                  )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _teamMember(String avatar, String name, String role) {
    return Row(
      children: [
        Container(
          width: 40, height: 40,
          decoration: const BoxDecoration(
            color: AppColors.green6, shape: BoxShape.circle,
          ),
          child: Center(child: Text(avatar, style: const TextStyle(fontSize: 20))),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name,
              style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.t1,
              )),
            Text(role,
              style: const TextStyle(fontSize: 11, color: AppColors.t4)),
          ],
        ),
      ],
    );
  }
}
