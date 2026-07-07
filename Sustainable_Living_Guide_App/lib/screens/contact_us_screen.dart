import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/shared_widgets.dart';

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _msgCtrl   = TextEditingController();

  bool _submitted  = false;
  bool _sending    = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  void _toast(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: error ? const Color(0xFFE53935) : AppColors.t1,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _submit() async {
    final name  = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final msg   = _msgCtrl.text.trim();

    if (name.isEmpty || email.isEmpty || phone.isEmpty || msg.isEmpty) {
      _toast('Please fill all fields ✍️', error: true);
      return;
    }

    // Basic email validation
    if (!RegExp(r'^[\w.+-]+@[\w-]+\.[a-z]{2,}$').hasMatch(email)) {
      _toast('Please enter a valid email address', error: true);
      return;
    }

    setState(() => _sending = true);

    try {
      // Auth headers (token optional — guest bhi send kar sakta hai)
      final headers = await ApiService.authHeaders();

      final response = await http
          .post(
            Uri.parse('${ApiService.baseUrl}/contactmessages'),
            headers: headers,
            body: jsonEncode({
              'name':    name,
              'email':   email,
              'phone':   phone,
              'message': msg,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() => _submitted = true);
      } else {
        final body = jsonDecode(response.body);
        _toast(body['message'] ?? 'Something went wrong. Try again.', error: true);
      }
    } catch (e) {
      if (mounted) {
        _toast('Could not connect to server. Check your connection.', error: true);
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          const EcoPageHeader(title: '📞 Contact Us'),
          Expanded(
            child: _submitted ? _buildSuccess() : _buildForm(),
          ),
        ],
      ),
    );
  }

  // ── Success State ──────────────────────────────────────────────────────────
  Widget _buildSuccess() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90, height: 90,
              decoration: const BoxDecoration(
                color: AppColors.green6, shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text('✅', style: TextStyle(fontSize: 44)),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Message Sent!',
              style: TextStyle(
                fontFamily: 'Poppins', fontSize: 22,
                fontWeight: FontWeight.w800, color: AppColors.t1,
              )),
            const SizedBox(height: 8),
            const Text(
              'Thank you for reaching out.\nWe\'ll get back to you within 24 hours.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: AppColors.t3, height: 1.6),
            ),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: () {
                setState(() {
                  _submitted = false;
                  _nameCtrl.clear();
                  _emailCtrl.clear();
                  _phoneCtrl.clear();
                  _msgCtrl.clear();
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.green, AppColors.green2],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.green.withOpacity(0.32),
                      blurRadius: 20, offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Text('Send Another Message',
                  style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700,
                    color: Colors.white,
                  )),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Form ───────────────────────────────────────────────────────────────────
  Widget _buildForm() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
      children: [
        // Contact Info Cards
        Row(children: [
          _infoTile('📧', 'support@ecoliving.app'),
          const SizedBox(width: 9),
          _infoTile('📱', '+1 (800) ECO-LIVE'),
        ]),
        const SizedBox(height: 9),
        Row(children: [
          _infoTile('🌐', 'www.ecoliving.app'),
          const SizedBox(width: 9),
          _infoTile('📍', 'San Francisco, CA'),
        ]),

        const SizedBox(height: 14),

        EcoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('✉️ Send Us a Message',
                style: TextStyle(
                  fontSize: 13.5, fontWeight: FontWeight.w800,
                  color: AppColors.t1,
                )),
              const SizedBox(height: 14),

              _fieldLabel('Full Name'),
              _inputField(
                controller: _nameCtrl,
                hint: 'e.g. Alex Johnson',
                icon: '👤',
              ),
              const SizedBox(height: 10),

              _fieldLabel('Email Address'),
              _inputField(
                controller: _emailCtrl,
                hint: 'e.g. alex@email.com',
                icon: '📧',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 10),

              _fieldLabel('Contact Number'),
              _inputField(
                controller: _phoneCtrl,
                hint: 'e.g. +1 555 000 1234',
                icon: '📱',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 10),

              _fieldLabel('Message'),
              _textAreaField(
                controller: _msgCtrl,
                hint: 'Write your query or feedback here...',
              ),
              const SizedBox(height: 16),

              // Send Button
              GestureDetector(
                onTap: _sending ? null : _submit,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _sending
                          ? [AppColors.green.withOpacity(0.6),
                             AppColors.green2.withOpacity(0.6)]
                          : [AppColors.green, AppColors.green2],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(13),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.green.withOpacity(0.30),
                        blurRadius: 20, offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: _sending
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 18, height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2.5),
                            ),
                            SizedBox(width: 10),
                            Text('Sending...',
                              style: TextStyle(
                                fontSize: 14.5, fontWeight: FontWeight.w700,
                                color: Colors.white)),
                          ],
                        )
                      : const Text('Send Message 💚',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14.5, fontWeight: FontWeight.w700,
                            color: Colors.white,
                          )),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: AppColors.green7,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            children: [
              Text('⏰', style: TextStyle(fontSize: 16)),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'We typically respond within 24 hours on business days.',
                  style: TextStyle(fontSize: 12, color: AppColors.t3, height: 1.5),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoTile(String icon, String text) {
    return Expanded(
      child: EcoCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        child: Row(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: AppColors.green7,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Center(child: Text(icon, style: const TextStyle(fontSize: 20))),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
              style: const TextStyle(
                fontSize: 11, fontWeight: FontWeight.w600,
                color: AppColors.t2,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ]),
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(label.toUpperCase(),
        style: const TextStyle(
          fontSize: 10, fontWeight: FontWeight.w700,
          color: AppColors.t3, letterSpacing: 1,
        )),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required String icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.green7,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Row(children: [
        Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Text(icon, style: const TextStyle(fontSize: 15)),
        ),
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(fontSize: 13.5, color: AppColors.t1),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: AppColors.t4, fontSize: 13),
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 12),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _textAreaField({
    required TextEditingController controller,
    required String hint,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.green7,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: TextField(
        controller: controller,
        maxLines: 4,
        style: const TextStyle(fontSize: 13.5, color: AppColors.t1),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.t4, fontSize: 13),
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.all(12),
        ),
      ),
    );
  }
}