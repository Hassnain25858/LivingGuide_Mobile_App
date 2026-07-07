import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../services/api_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _loading = false;

  // Login controllers
  final _loginEmailCtrl    = TextEditingController();
  final _loginPasswordCtrl = TextEditingController();

  // Signup controllers
  final _nameCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _phoneCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _obscurePass    = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _loginEmailCtrl.dispose();
    _loginPasswordCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  // ════════════════════════════════
  //  LOGIN — API CALL
  // ════════════════════════════════
  Future<void> _handleLogin() async {
    final email    = _loginEmailCtrl.text.trim();
    final password = _loginPasswordCtrl.text;

    // Validation
    if (email.isEmpty) { _showError('Email daalna zaroori hai.'); return; }
    if (password.isEmpty) { _showError('Password daalna zaroori hai.'); return; }

    setState(() => _loading = true);

    final result = await ApiService.login(email: email, password: password);

    if (!mounted) return;
    setState(() => _loading = false);

    if (result.success) {
      final userName = result.data?['user']?['name'] ?? '';
      _showSuccess('Welcome back, $userName! 🌿');
      await Future.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      _showError(result.message);
    }
  }

  // ════════════════════════════════
  //  REGISTER — API CALL
  // ════════════════════════════════
  Future<void> _handleRegister() async {
    final name     = _nameCtrl.text.trim();
    final email    = _emailCtrl.text.trim();
    final phone    = _phoneCtrl.text.trim();
    final password = _passCtrl.text;
    final confirm  = _confirmCtrl.text;

    // Validation
    if (name.isEmpty)     { _showError('Naam daalna zaroori hai.');    return; }
    if (email.isEmpty)    { _showError('Email daalna zaroori hai.');   return; }
    if (password.isEmpty) { _showError('Password daalna zaroori hai.'); return; }
    if (password.length < 6) {
      _showError('Password kam se kam 6 characters ka hona chahiye.');
      return;
    }
    if (password != confirm) {
      _showError('Passwords match nahi kar rahe.');
      return;
    }

    setState(() => _loading = true);

    final result = await ApiService.register(
      name:     name,
      email:    email,
      password: password,
      phone:    phone,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (result.success) {
      _showSuccess('Account ban gaya! Ab login karo. 🌱');
      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;

      // Login tab par switch karo, email fill karo
      setState(() {
        _isLogin = true;
        _loginEmailCtrl.text = email;
        _loginPasswordCtrl.clear();
        // Signup fields clear
        _nameCtrl.clear();
        _emailCtrl.clear();
        _phoneCtrl.clear();
        _passCtrl.clear();
        _confirmCtrl.clear();
      });
    } else {
      _showError(result.message);
    }
  }

  // ════════════════════════════════
  //  SNACKBARS
  // ════════════════════════════════
  void _showError(String msg) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(msg,
                style: const TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 13)),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFC62828),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline_rounded,
                color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(msg,
                style: const TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 13)),
            ),
          ],
        ),
        backgroundColor: AppColors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ════════════════════════════════
  //  BUILD
  // ════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          _buildHero(),
          _buildTabs(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: _isLogin ? _buildLoginForm() : _buildSignupForm(),
            ),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════
  //  HERO  (bilkul same tera wala)
  // ════════════════════════════════
  Widget _buildHero() {
    return Container(
      height: 230,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppColors.splashGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: Stack(
        children: [
          Positioned(top: -90, right: -70, child: _blob(260)),
          Positioned(bottom: -50, left: -30, child: _blob(150)),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                const Text('🌿', style: TextStyle(fontSize: 42)),
                const SizedBox(height: 6),
                Text(
                  'EcoLiving',
                  style: GoogleFonts.poppins(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'SUSTAINABLE LIVING GUIDE',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.6),
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════
  //  TABS
  // ════════════════════════════════
  Widget _buildTabs() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.green7,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [_tab('Login', _isLogin), _tab('Sign Up', !_isLogin)],
      ),
    );
  }

  Widget _tab(String label, bool active) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (!_loading) setState(() => _isLogin = label == 'Login');
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active ? AppColors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: active
                ? [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8)]
                : [],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: active ? AppColors.green : AppColors.t3,
            ),
          ),
        ),
      ),
    );
  }

  // ════════════════════════════════
  //  LOGIN FORM
  // ════════════════════════════════
  Widget _buildLoginForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),

        _label('Email Address'),
        _inputField(
          controller: _loginEmailCtrl,
          icon: Icons.email_outlined,
          hint: 'you@example.com',
          keyboardType: TextInputType.emailAddress,
        ),

        _label('Password'),
        _passwordField(
          controller: _loginPasswordCtrl,
          hint: 'Enter your password',
          obscure: _obscurePass,
          onToggle: () => setState(() => _obscurePass = !_obscurePass),
        ),

        Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: () {},
            child: const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Forgot Password?',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.green,
                ),
              ),
            ),
          ),
        ),

        _greenButton('Login to EcoLiving 🌿', _handleLogin),
        _divider(),
        _socialRow(),
        const SizedBox(height: 20),
      ],
    );
  }

  // ════════════════════════════════
  //  SIGNUP FORM
  // ════════════════════════════════
  Widget _buildSignupForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),

        _label('Full Name'),
        _inputField(
          controller: _nameCtrl,
          icon: Icons.person_outline,
          hint: 'Your name',
        ),

        _label('Email Address'),
        _inputField(
          controller: _emailCtrl,
          icon: Icons.email_outlined,
          hint: 'you@example.com',
          keyboardType: TextInputType.emailAddress,
        ),

        _label('Phone (Optional)'),
        _inputField(
          controller: _phoneCtrl,
          icon: Icons.phone_outlined,
          hint: '+92 300 0000000',
          keyboardType: TextInputType.phone,
        ),

        _label('Password'),
        _passwordField(
          controller: _passCtrl,
          hint: 'Create a password (min 6)',
          obscure: _obscurePass,
          onToggle: () => setState(() => _obscurePass = !_obscurePass),
        ),

        _label('Confirm Password'),
        _passwordField(
          controller: _confirmCtrl,
          hint: 'Repeat your password',
          obscure: _obscureConfirm,
          onToggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
        ),

        const SizedBox(height: 4),
        _greenButton('Create Account 🚀', _handleRegister),
        _divider(),
        _socialRow(),
        const SizedBox(height: 20),
      ],
    );
  }

  // ════════════════════════════════
  //  REUSABLE WIDGETS (same as before)
  // ════════════════════════════════
  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: AppColors.t3,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        enabled: !_loading,
        style: const TextStyle(fontSize: 13.5, color: AppColors.t1),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: AppColors.t3, size: 18),
          hintText: hint,
          hintStyle: TextStyle(color: AppColors.t3.withOpacity(0.6), fontSize: 13.5),
          filled: true,
          fillColor: AppColors.green7,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.green4, width: 1.5),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
    );
  }

  Widget _passwordField({
    required TextEditingController controller,
    required String hint,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        enabled: !_loading,
        style: const TextStyle(fontSize: 13.5, color: AppColors.t1),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.lock_outline, color: AppColors.t3, size: 18),
          suffixIcon: GestureDetector(
            onTap: onToggle,
            child: Icon(
              obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              color: AppColors.t3,
              size: 18,
            ),
          ),
          hintText: hint,
          hintStyle: TextStyle(color: AppColors.t3.withOpacity(0.6), fontSize: 13.5),
          filled: true,
          fillColor: AppColors.green7,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.green4, width: 1.5),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
    );
  }

  // ── Green Button with loading spinner ──
  Widget _greenButton(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: _loading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _loading
                ? [AppColors.green.withOpacity(0.55), AppColors.green2.withOpacity(0.55)]
                : [AppColors.green, AppColors.green2],
          ),
          borderRadius: BorderRadius.circular(13),
          boxShadow: _loading
              ? []
              : [
                  BoxShadow(
                    color: AppColors.green.withOpacity(0.32),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: _loading
            ? const SizedBox(
                height: 22,
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2.5),
                  ),
                ),
              )
            : Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  Widget _divider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          const Expanded(child: Divider(color: AppColors.border)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text('or continue with',
                style: TextStyle(fontSize: 11, color: AppColors.t4)),
          ),
          const Expanded(child: Divider(color: AppColors.border)),
        ],
      ),
    );
  }

  Widget _socialRow() {
    return Row(
      children: [
        _socialBtn('Google', Icons.language),
        const SizedBox(width: 9),
        _socialBtn('Apple', Icons.apple),
        const SizedBox(width: 9),
        _socialBtn('Facebook', Icons.facebook),
      ],
    );
  }

  Widget _socialBtn(String label, IconData icon) {
    return Expanded(
      child: GestureDetector(
        onTap: () {},
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.green7,
            border: Border.all(color: AppColors.border, width: 1.5),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 22, color: AppColors.t2),
        ),
      ),
    );
  }

  Widget _blob(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.05),
      ),
    );
  }
}
