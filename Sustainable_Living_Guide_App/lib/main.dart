// main.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'dart:html' as html;
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'screens/splash_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/homescreen.dart';
import 'screens/challenges_screen.dart';
import 'screens/community_forum_screen.dart';
import 'screens/carbon_tracker_screen.dart';
import 'screens/eco_products_screen.dart';
import 'screens/waste_tracker_screen.dart';
import 'screens/meal_planning_screen.dart';
import 'screens/energy_tips_screen.dart';
import 'screens/eco_travel_screen.dart';
import 'screens/progress_dashboard_screen.dart';
import 'screens/green_labels_screen.dart';
import 'screens/educational_content_screen.dart';
import 'screens/image_gallery_screen.dart';
import 'screens/about_us_screen.dart';
import 'screens/contact_us_screen.dart';
import 'screens/challenge_detail_screen.dart';
import 'screens/profile_screen.dart';
import 'services/api_service.dart';
import 'theme/app_colors.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const EcoApp());
}

class EcoApp extends StatelessWidget {
  const EcoApp({super.key});

  String _getInitialRoute() {
    final path = html.window.location.pathname ?? '/';
    if (path.isEmpty) return '/';
    if (path == '/challenge' || path == '/challenge/') return '/challenges';
    return path;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoLiving',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.green,
          brightness: Brightness.light,
        ),
      ),
      initialRoute: _getInitialRoute(),
      onGenerateRoute: (settings) {
        final uri          = Uri.parse(settings.name ?? '/');
        final pathSegments = uri.pathSegments;

        // ── /challenge/:id ──
        if (pathSegments.length == 2 && pathSegments[0] == 'challenge') {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => _ChallengeDetailLoader(challengeId: pathSegments[1]),
          );
        }

        // ── /challenge bina ID ke ──
        if (pathSegments.length == 1 && pathSegments[0] == 'challenge') {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => const ChallengesScreen(),
          );
        }

        // ── /profile/:uid (direct URL) ──
        if (pathSegments.length == 2 && pathSegments[0] == 'profile') {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => ProfileScreen(userUid: pathSegments[1]),
          );
        }

        switch (settings.name) {
          case '/':
            return MaterialPageRoute(
                settings: settings, builder: (_) => const SplashScreen());
          case '/auth':
            return MaterialPageRoute(
                settings: settings, builder: (_) => const AuthScreen());
          case '/home':
            return MaterialPageRoute(
                settings: settings, builder: (_) => const HomeScreen());
          case '/challenges':
            return MaterialPageRoute(
                settings: settings, builder: (_) => const ChallengesScreen());
          case '/forum':
            return MaterialPageRoute(
                settings: settings,
                builder: (_) => const CommunityForumScreen());
          case '/carbon':
            return MaterialPageRoute(
                settings: settings,
                builder: (_) => const CarbonTrackerScreen());
          case '/products':
            return MaterialPageRoute(
                settings: settings,
                builder: (_) => const EcoProductsScreen());
          case '/waste':
            return MaterialPageRoute(
                settings: settings,
                builder: (_) => const WasteTrackerScreen());
          case '/meal':
            return MaterialPageRoute(
                settings: settings,
                builder: (_) => const MealPlanningScreen());
          case '/energy':
            return MaterialPageRoute(
                settings: settings,
                builder: (_) => const EnergyTipsScreen());
          case '/travel':
            return MaterialPageRoute(
                settings: settings, builder: (_) => const EcoTravelScreen());
          case '/dashboard':
            return MaterialPageRoute(
                settings: settings,
                builder: (_) => const ProgressDashboardScreen());
          case '/labels':
            return MaterialPageRoute(
                settings: settings,
                builder: (_) => const GreenLabelsScreen());
          case '/education':
            return MaterialPageRoute(
                settings: settings,
                builder: (_) => const EducationalContentScreen());
          case '/gallery':
            return MaterialPageRoute(
                settings: settings,
                builder: (_) => const ImageGalleryScreen());
          case '/about':
            return MaterialPageRoute(
                settings: settings, builder: (_) => const AboutUsScreen());
          case '/contact':
            return MaterialPageRoute(
                settings: settings, builder: (_) => const ContactUsScreen());

          // ── /profile — session se uid load karta hai ──
          case '/profile':
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const _ProfileLoader(),
            );

          default:
            return MaterialPageRoute(
                settings: settings, builder: (_) => const SplashScreen());
        }
      },
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  Profile Loader  ← FIXED — uid (String/GUID) use karta hai
// ════════════════════════════════════════════════════════════════════════════
class _ProfileLoader extends StatefulWidget {
  const _ProfileLoader();

  @override
  State<_ProfileLoader> createState() => _ProfileLoaderState();
}

class _ProfileLoaderState extends State<_ProfileLoader> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    // Step 1: Token check
    final token = await ApiService.getToken();
    debugPrint('🔑 ProfileLoader — token: ${token != null ? "found" : "null"}');

    if (token == null || token.isEmpty) {
      debugPrint('❌ No token — /auth pe ja raha hai');
      if (mounted) Navigator.pushReplacementNamed(context, '/auth');
      return;
    }

    // Step 2: User data
    final user = await ApiService.getUser();
    debugPrint('👤 ProfileLoader — user keys: ${user?.keys.toList()}');

    if (!mounted) return;

    if (user == null) {
      debugPrint('❌ user null — /auth pe ja raha hai');
      Navigator.pushReplacementNamed(context, '/auth');
      return;
    }

    // Step 3: uid extract — GUID string
    final uid = user['uid']?.toString()
        ?? user['Uid']?.toString()
        ?? user['id']?.toString()
        ?? user['Id']?.toString()
        ?? '';

    debugPrint('🚀 ProfileLoader — uid: "$uid"');

    if (uid.isEmpty) {
      debugPrint('❌ uid empty — /auth pe ja raha hai');
      if (mounted) Navigator.pushReplacementNamed(context, '/auth');
      return;
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => ProfileScreen(userUid: uid)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('🌿', style: TextStyle(fontSize: 52)),
              SizedBox(height: 20),
              CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
              SizedBox(height: 16),
              Text(
                'Profile load ho raha hai...',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  Challenge Detail Loader (unchanged)
// ════════════════════════════════════════════════════════════════════════════
class _ChallengeDetailLoader extends StatefulWidget {
  final String challengeId;
  const _ChallengeDetailLoader({required this.challengeId});

  @override
  State<_ChallengeDetailLoader> createState() => _ChallengeDetailLoaderState();
}

class _ChallengeDetailLoaderState extends State<_ChallengeDetailLoader> {
  Map?    _challenge;
  bool    _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    try {
      final res = await http
          .get(Uri.parse('${ApiService.baseUrl}/challenges/${widget.challengeId}'))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode == 200 && mounted) {
        setState(() { _challenge = jsonDecode(res.body); _loading = false; });
      } else {
        if (mounted) setState(() { _loading = false; _error = 'Challenge not found'; });
      }
    } catch (_) {
      if (mounted) setState(() { _loading = false; _error = 'Something went wrong'; });
    }
  }

  List<Color> _colors(String cat) {
    switch (cat) {
      case 'plastic':   return [const Color(0xFF1B5E20), const Color(0xFF2E7D32)];
      case 'food':      return [const Color(0xFF4A148C), const Color(0xFF7B1FA2)];
      case 'transport': return [const Color(0xFF0D47A1), const Color(0xFF1565C0)];
      case 'energy':    return [const Color(0xFFE65100), const Color(0xFFF57F17)];
      case 'water':     return [const Color(0xFF006064), const Color(0xFF00838F)];
      default:          return [const Color(0xFF33691E), const Color(0xFF558B2F)];
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                SizedBox(height: 16),
                Text('Loading challenge...',
                    style: TextStyle(color: Colors.white70, fontSize: 14,
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ),
      );
    }

    if (_error != null || _challenge == null) {
      return Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  GestureDetector(
                    onTap: () => Navigator.pushReplacementNamed(context, '/home'),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 8, offset: const Offset(0, 2))],
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          size: 18, color: AppColors.t1),
                    ),
                  ),
                ]),
              ),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 80, height: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFCE4EC),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Center(
                            child: Text('😕', style: TextStyle(fontSize: 38))),
                      ),
                      const SizedBox(height: 20),
                      Text(_error ?? 'Challenge not found',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800,
                              color: AppColors.t1)),
                      const SizedBox(height: 32),
                      GestureDetector(
                        onTap: () {
                          setState(() { _loading = true; _error = null; });
                          _fetch();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.green,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text('Try Again',
                              style: TextStyle(color: Colors.white,
                                  fontWeight: FontWeight.w700, fontSize: 14)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () => Navigator.pushReplacementNamed(
                            context, '/challenges'),
                        child: const Text('View All Challenges',
                            style: TextStyle(fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.green)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final c      = _challenge!;
    final end    = DateTime.tryParse(c['endDate'] ?? '') ?? DateTime.now();
    final diff   = end.difference(DateTime.now()).inDays;
    final days   = diff <= 0 ? 'Ending today'
        : diff == 1 ? '1 day left' : '$diff days left';
    final colors = _colors(c['category'] ?? '');
    final tasks  = List<Map<String, dynamic>>.from(c['tasks'] ?? []);
    final tips   = List<String>.from(c['tips'] ?? []);

    return ChallengeDetailScreen(
      challengeId: c['id']?.toString() ?? widget.challengeId,
      challenge: EcoChallenge(
        emoji:        c['emoji']             ?? '🌿',
        name:         c['title']             ?? '',
        description:  c['description']       ?? '',
        daysLeft:     days,
        progress:     0.0,
        colors:       colors,
        ecoPoints:    c['ecoPoints']         ?? 0,
        duration:     c['duration']          ?? '',
        participants: c['totalParticipants'] ?? 0,
        steps:   tasks.map((t) => (t['title'] ?? '').toString()).toList(),
        stepIds: tasks.map((t) => (t['id']    ?? '').toString()).toList(),
        tips:    tips,
      ),
    );
  }
}