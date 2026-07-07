import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/shared_widgets.dart';

class MealPlanningScreen extends StatefulWidget {
  const MealPlanningScreen({super.key});

  @override
  State<MealPlanningScreen> createState() => _MealPlanningScreenState();
}

class _MealPlanningScreenState extends State<MealPlanningScreen> {
  int _dayIndex = 0;
  final _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  final _meals = [
    _Meal('🥣', 'Breakfast', 'Oat Porridge with Berries',
      'Oats, almond milk, mixed berries, chia seeds', '320 kcal', '0.3 kg CO₂', const Color(0xFFFFF8E1)),
    _Meal('🥗', 'Lunch', 'Mediterranean Chickpea Salad',
      'Chickpeas, cucumber, tomato, olives, lemon', '480 kcal', '0.5 kg CO₂', const Color(0xFFE8F5E9)),
    _Meal('🍵', 'Snack', 'Green Smoothie',
      'Spinach, banana, apple, ginger, water', '190 kcal', '0.1 kg CO₂', const Color(0xFFF1F8E9)),
    _Meal('🍛', 'Dinner', 'Lentil Dal with Brown Rice',
      'Red lentils, tomato, spices, brown rice, naan', '620 kcal', '0.6 kg CO₂', const Color(0xFFFCE4EC)),
  ];

  final _recipes = [
    _Recipe('🥦', 'Broccoli Stir Fry', '20 min', 'Easy', '0.4 kg CO₂ saved'),
    _Recipe('🍅', 'Tomato Soup', '30 min', 'Easy', '0.6 kg CO₂ saved'),
    _Recipe('🧆', 'Falafel Wrap', '45 min', 'Medium', '0.8 kg CO₂ saved'),
  ];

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
          EcoPageHeader(title: '🥦 Meal Planning'),

          // Day Selector
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              itemCount: _days.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final on = _dayIndex == i;
                return GestureDetector(
                  onTap: () => setState(() => _dayIndex = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 42,
                    decoration: BoxDecoration(
                      color: on ? AppColors.green : AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: on ? AppColors.green : AppColors.border),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_days[i], style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                          color: on ? Colors.white : AppColors.t3)),
                        if (i == 0) Container(width: 5, height: 5, margin: const EdgeInsets.only(top: 2),
                          decoration: BoxDecoration(shape: BoxShape.circle,
                            color: on ? Colors.white.withOpacity(0.7) : AppColors.green)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Carbon saved today
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: EcoCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  const Text('🌍', style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Today\'s meal plan saves',
                        style: TextStyle(fontSize: 11, color: AppColors.t3)),
                      const Text('1.5 kg CO₂ vs average diet',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.green)),
                    ],
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => _toast('Generating new plan...'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: AppColors.green6, borderRadius: BorderRadius.circular(9)),
                      child: const Text('Regenerate', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.green)),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                children: [
                  SectionHeader(title: '🍽️ Today\'s Meals'),

                  ..._meals.map((m) => Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: GestureDetector(
                      onTap: () => _toast('${m.name} recipe opened!'),
                      child: EcoCard(
                        padding: EdgeInsets.zero,
                        child: Row(
                          children: [
                            Container(
                              width: 70, height: 80,
                              decoration: BoxDecoration(
                                color: m.bg,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(20), bottomLeft: Radius.circular(20),
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(m.emoji, style: const TextStyle(fontSize: 28)),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(m.type, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
                                      color: AppColors.t4, letterSpacing: 0.8)),
                                    Text(m.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.t1)),
                                    const SizedBox(height: 3),
                                    Text(m.ingredients, style: const TextStyle(fontSize: 11, color: AppColors.t3),
                                      maxLines: 1, overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        EcoTag(label: m.kcal, bg: const Color(0xFFFFF3E0), fg: AppColors.amber),
                                        const SizedBox(width: 5),
                                        EcoTag(label: m.co2),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: const Text('›', style: TextStyle(fontSize: 22, color: AppColors.t4, fontWeight: FontWeight.w300)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )),

                  SectionHeader(title: '📖 Quick Recipes', actionLabel: 'See all', onAction: () => _toast('All recipes')),

                  SizedBox(
                    height: 150,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _recipes.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) => GestureDetector(
                        onTap: () => _toast('${_recipes[i].name} opened!'),
                        child: Container(
                          width: 150,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [BoxShadow(color: AppColors.green.withOpacity(0.10), blurRadius: 12, offset: const Offset(0, 2))],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 70, width: double.infinity,
                                decoration: BoxDecoration(
                                  color: AppColors.green6,
                                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), topRight: Radius.circular(18)),
                                ),
                                child: Center(child: Text(_recipes[i].emoji, style: const TextStyle(fontSize: 36))),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(9),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(_recipes[i].name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.t1),
                                      maxLines: 1, overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 3),
                                    Text('⏱ ${_recipes[i].time} · ${_recipes[i].difficulty}',
                                      style: const TextStyle(fontSize: 10, color: AppColors.t4)),
                                    const SizedBox(height: 3),
                                    Text(_recipes[i].co2Saved, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.green)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: GreenButton(label: '🛒 Generate Shopping List', onTap: () => _toast('Shopping list generated!')),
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

class _Meal {
  final String emoji, type, name, ingredients, kcal, co2;
  final Color bg;
  const _Meal(this.emoji, this.type, this.name, this.ingredients, this.kcal, this.co2, this.bg);
}

class _Recipe {
  final String emoji, name, time, difficulty, co2Saved;
  const _Recipe(this.emoji, this.name, this.time, this.difficulty, this.co2Saved);
}
