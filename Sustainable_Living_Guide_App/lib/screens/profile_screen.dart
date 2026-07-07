// lib/screens/profile_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../models/user_profile.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../widgets/stat_card.dart';
import '../widgets/badge_chip.dart';
import '../widgets/section_header.dart';
import 'edit_profile_screen.dart';
import 'change_password_screen.dart';

class ProfileScreen extends StatefulWidget {
  // ── String uid (GUID) ──
  final String userUid;

  const ProfileScreen({super.key, required this.userUid});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  UserProfile? _profile;
  bool _isLoading = true;
  bool _isUploadingAvatar = false;
  String? _errorMessage;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim =
        CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
            CurvedAnimation(parent: _animController, curve: Curves.easeOut));

    _loadProfile();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  // ─── Load Profile ──────────────────────────────────────────────────────────
  Future<void> _loadProfile({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }
    try {
      // pass String uid
      final result = await ApiService.getProfile(widget.userUid);
      if (!mounted) return;
      if (result.success) {
        final profile = UserProfile.fromJson(result.data);
        setState(() {
          _profile = profile;
          _isLoading = false;
        });
        _animController.forward(from: 0);
      } else {
        setState(() {
          _errorMessage = result.message;
          _isLoading = false;
        });
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Please check your internet connection.';
        _isLoading = false;
      });
    }
  }

  // ─── Pick & Upload Avatar ──────────────────────────────────────────────────
  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (picked == null) return;

    setState(() => _isUploadingAvatar = true);
    try {
      // pass String uid
      final newUrl =
          await ApiService.uploadAvatar(widget.userUid, File(picked.path));
      if (!mounted) return;
      setState(() {
        _profile = UserProfile(
          id: _profile!.id,
          name: _profile!.name,
          email: _profile!.email,
          phone: _profile!.phone,
          location: _profile!.location,
          avatarUrl: newUrl,
          ecoScore: _profile!.ecoScore,
          ecoLevel: _profile!.ecoLevel,
          joinedAt: _profile!.joinedAt,
          stats: _profile!.stats,
          badges: _profile!.badges,
        );
      });
      _showSnack('Profile photo updated! 🌿', isSuccess: true);
    } on ApiException catch (e) {
      _showSnack(e.message);
    } finally {
      if (mounted) setState(() => _isUploadingAvatar = false);
    }
  }

  // ─── Logout ───────────────────────────────────────────────────────────────
  Future<void> _logout() async {
    final confirmed = await _showConfirmDialog(
      'Logout',
      'Are you sure you want to logout?',
      confirmText: 'Logout',
      isDanger: false,
    );
    if (!confirmed) return;

    await ApiService.logout();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/auth', (_) => false);
  }

  // ─── Delete Account ───────────────────────────────────────────────────────
  Future<void> _deleteAccount() async {
    final confirmed = await _showConfirmDialog(
      'Delete Account',
      'This action is permanent. All your data will be deleted. Are you sure?',
      confirmText: 'Delete',
      isDanger: true,
    );
    if (!confirmed) return;

    try {
      // pass String uid
      await ApiService.deleteAccount(widget.userUid);
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/auth', (_) => false);
    } on ApiException catch (e) {
      _showSnack(e.message);
    }
  }

  void _showSnack(String msg, {bool isSuccess = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor:
          isSuccess ? AppTheme.primaryGreen : AppTheme.redAccent,
      behavior: SnackBarBehavior.floating,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  Future<bool> _showConfirmDialog(
    String title,
    String msg, {
    required String confirmText,
    required bool isDanger,
  }) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            title: Text(title,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            content: Text(msg),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isDanger ? AppTheme.redAccent : AppTheme.primaryGreen,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(confirmText),
              ),
            ],
          ),
        ) ??
        false;
  }

  String _memberSince(DateTime dt) => DateFormat('MMMM yyyy').format(dt);

  // ═══════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgGreen,
      body: _isLoading
          ? _buildShimmer()
          : _errorMessage != null
              ? _buildError()
              : _buildProfile(),
    );
  }

  // ─── Shimmer ───────────────────────────────────────────────────────────────
  Widget _buildShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: SingleChildScrollView(
        child: Column(children: [
          Container(height: 260, color: Colors.white),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(children: [
              for (int i = 0; i < 4; i++) ...[
                Container(
                  height: 80,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ]
            ]),
          )
        ]),
      ),
    );
  }

  // ─── Error ─────────────────────────────────────────────────────────────────
  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.wifi_off_rounded,
              size: 64, color: AppTheme.greyText),
          const SizedBox(height: 16),
          Text(_errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.greyText, fontSize: 16)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _loadProfile,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try Again'),
          ),
        ]),
      ),
    );
  }

  // ─── Main Profile ──────────────────────────────────────────────────────────
  Widget _buildProfile() {
    final p = _profile!;
    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: CustomScrollView(
          slivers: [
            _buildSliverAppBar(p),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildEcoScoreCard(p),
                    const SizedBox(height: 20),

                    const SectionHeader(title: '📊 My Stats', emoji: ''),
                    const SizedBox(height: 10),
                    _buildStatsGrid(p.stats),
                    const SizedBox(height: 20),

                    if (p.badges.isNotEmpty) ...[
                      const SectionHeader(title: '🏅 My Badges', emoji: ''),
                      const SizedBox(height: 10),
                      _buildBadges(p.badges),
                      const SizedBox(height: 20),
                    ],

                    const SectionHeader(title: '👤 Account Info', emoji: ''),
                    const SizedBox(height: 10),
                    _buildInfoCard(p),
                    const SizedBox(height: 20),

                    const SectionHeader(title: '⚙️ Settings', emoji: ''),
                    const SizedBox(height: 10),
                    _buildSettingsMenu(p),
                    const SizedBox(height: 24),

                    _buildDangerZone(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Sliver App Bar ────────────────────────────────────────────────────────
  Widget _buildSliverAppBar(UserProfile p) {
    return SliverAppBar(
      expandedHeight: 240,
      pinned: true,
      backgroundColor: AppTheme.primaryGreen,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1B5E20), AppTheme.primaryGreen],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                Stack(
                  children: [
                    GestureDetector(
                      onTap: _pickAvatar,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: AppTheme.lightGreen, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 48,
                          backgroundColor: AppTheme.accentGreen,
                          backgroundImage: p.avatarUrl != null
                              ? NetworkImage(p.avatarUrl!)
                              : null,
                          child: p.avatarUrl == null
                              ? Text(
                                  p.name.isNotEmpty
                                      ? p.name[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                      fontSize: 36,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white),
                                )
                              : null,
                        ),
                      ),
                    ),
                    if (_isUploadingAvatar)
                      const Positioned.fill(
                        child: CircleAvatar(
                          backgroundColor: Colors.black45,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        ),
                      )
                    else
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: GestureDetector(
                          onTap: _pickAvatar,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: AppTheme.accentGreen,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt_rounded,
                                size: 16, color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(p.name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(p.email,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.8), fontSize: 14)),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '🌿 Member since ${_memberSince(p.joinedAt)}',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh_rounded, color: Colors.white),
          onPressed: () => _loadProfile(showLoader: false),
          tooltip: 'Refresh',
        ),
      ],
    );
  }

  // ─── Eco Score Card ────────────────────────────────────────────────────────
  Widget _buildEcoScoreCard(UserProfile p) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryGreen,
            AppTheme.accentGreen.withOpacity(0.8)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: AppTheme.primaryGreen.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.2),
              border: Border.all(color: Colors.white, width: 2.5),
            ),
            child: Center(
              child: Text(
                '${p.ecoScore}',
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Eco Score',
                    style: TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 4),
                Text(p.ecoLevel,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('⬆ Keep it up, ${p.name.split(' ').first}!',
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
          const Icon(Icons.emoji_nature_rounded,
              color: Colors.white70, size: 36),
        ],
      ),
    );
  }

  // ─── Stats Grid ────────────────────────────────────────────────────────────
  Widget _buildStatsGrid(EcoStats stats) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: [
        StatCard(
          icon: '🌫️',
          value: '${stats.carbonSaved.toStringAsFixed(1)} kg',
          label: 'Carbon Saved',
          color: const Color(0xFF1565C0),
        ),
        StatCard(
          icon: '♻️',
          value: '${stats.wasteReduced.toStringAsFixed(1)} kg',
          label: 'Waste Reduced',
          color: AppTheme.primaryGreen,
        ),
        StatCard(
          icon: '🏆',
          value: '${stats.challengesCompleted}',
          label: 'Challenges Done',
          color: AppTheme.orangeAccent,
        ),
        StatCard(
          icon: '🔥',
          value: '${stats.streakDays} days',
          label: 'Current Streak',
          color: const Color(0xFFE53935),
        ),
      ],
    );
  }

  // ─── Badges ────────────────────────────────────────────────────────────────
  Widget _buildBadges(List<UserBadge> badges) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: badges.map((b) => BadgeChip(badge: b)).toList(),
    );
  }

  // ─── Info Card ─────────────────────────────────────────────────────────────
  Widget _buildInfoCard(UserProfile p) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderGreen.withOpacity(0.4)),
      ),
      child: Column(
        children: [
          _infoRow(Icons.email_outlined, 'Email', p.email),
          _divider(),
          _infoRow(Icons.phone_outlined, 'Phone',
              p.phone?.isNotEmpty == true ? p.phone! : 'Add'),
          _divider(),
          _infoRow(Icons.location_on_outlined, 'Location',
              p.location?.isNotEmpty == true ? p.location! : 'Add'),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.primaryGreen),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.greyText)),
                  const SizedBox(height: 2),
                  Text(value,
                      style: const TextStyle(
                          fontSize: 15, color: AppTheme.darkText)),
                ]),
          ),
        ],
      ),
    );
  }

  Widget _divider() =>
      const Divider(height: 1, indent: 48, color: Color(0xFFE0E0E0));

  // ─── Settings Menu ─────────────────────────────────────────────────────────
  Widget _buildSettingsMenu(UserProfile p) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderGreen.withOpacity(0.4)),
      ),
      child: Column(
        children: [
          _menuTile(
            icon: Icons.edit_rounded,
            label: 'Edit Profile',
            color: AppTheme.primaryGreen,
            onTap: () async {
              final updated = await Navigator.push<UserProfile>(
                context,
                MaterialPageRoute(
                    builder: (_) => EditProfileScreen(profile: p)),
              );
              if (updated != null) {
                setState(() => _profile = updated);
                _showSnack('Profile updated! 🌿', isSuccess: true);
              }
            },
          ),
          _divider(),
          _menuTile(
            icon: Icons.lock_outline_rounded,
            label: 'Change Password',
            color: const Color(0xFF1565C0),
            // pass String uid
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) =>
                      ChangePasswordScreen(userUid: widget.userUid)),
            ),
          ),
          _divider(),
          _menuTile(
            icon: Icons.notifications_outlined,
            label: 'Notifications',
            color: AppTheme.orangeAccent,
            onTap: () => _showSnack('Notification settings coming soon!'),
          ),
          _divider(),
          _menuTile(
            icon: Icons.help_outline_rounded,
            label: 'Help & Support',
            color: AppTheme.greyText,
            onTap: () => _showSnack('Support page loading...'),
          ),
          _divider(),
          _menuTile(
            icon: Icons.logout_rounded,
            label: 'Logout',
            color: AppTheme.redAccent,
            onTap: _logout,
          ),
        ],
      ),
    );
  }

  Widget _menuTile({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(label,
          style: const TextStyle(fontSize: 15, color: AppTheme.darkText)),
      trailing: const Icon(Icons.chevron_right_rounded,
          color: AppTheme.greyText, size: 20),
    );
  }

  // ─── Danger Zone ───────────────────────────────────────────────────────────
  Widget _buildDangerZone() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.redAccent.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.redAccent.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber_rounded,
                  color: AppTheme.redAccent, size: 18),
              SizedBox(width: 8),
              Text('Danger Zone',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.redAccent,
                      fontSize: 15)),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Deleting your account will permanently remove all your data.',
            style: TextStyle(color: AppTheme.greyText, fontSize: 13),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _deleteAccount,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.redAccent,
              side: const BorderSide(color: AppTheme.redAccent),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.delete_forever_rounded, size: 18),
            label: const Text('Delete Account'),
          ),
        ],
      ),
    );
  }
}