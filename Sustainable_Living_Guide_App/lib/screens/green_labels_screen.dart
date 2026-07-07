import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/shared_widgets.dart';

class GreenLabelsScreen extends StatefulWidget {
  const GreenLabelsScreen({super.key});

  @override
  State<GreenLabelsScreen> createState() => _GreenLabelsScreenState();
}

class _GreenLabelsScreenState extends State<GreenLabelsScreen> {
  final _certs = [
    _Cert('🌿', 'USDA Organic', 'Products made without synthetic chemicals, pesticides, or GMOs.',
      'Food & Agriculture', AppColors.green, const Color(0xFFE8F5E9)),
    _Cert('⚡', 'Energy Star', 'Products meeting strict energy efficiency guidelines by the EPA.',
      'Electronics & Appliances', const Color(0xFF1565C0), const Color(0xFFE3F2FD)),
    _Cert('🤝', 'Fair Trade', 'Ensures fair wages and ethical labor practices in supply chains.',
      'Food & Clothing', AppColors.amber, const Color(0xFFFFF3E0)),
    _Cert('🌊', 'Marine Stewardship', 'Seafood from sustainable, well-managed fisheries.',
      'Seafood', AppColors.teal, const Color(0xFFE0F7FA)),
    _Cert('🌲', 'FSC Certified', 'Wood and paper from responsibly managed forests.',
      'Paper & Wood Products', const Color(0xFF33691E), const Color(0xFFF1F8E9)),
    _Cert('🐰', 'Cruelty-Free', 'Products not tested on animals during development.',
      'Beauty & Personal Care', const Color(0xFF6A1B9A), const Color(0xFFF3E5F5)),
    _Cert('🔋', 'Cradle to Cradle', 'Products designed for reuse, recycling, or composting.',
      'Manufacturing', const Color(0xFF00695C), const Color(0xFFE0F2F1)),
    _Cert('🏠', 'LEED', 'Leadership in Energy and Environmental Design for buildings.',
      'Construction & Real Estate', const Color(0xFF0D47A1), const Color(0xFFE8EAF6)),
  ];

  String _search = '';

  @override
  Widget build(BuildContext context) {
    final filtered = _certs.where((c) =>
      c.name.toLowerCase().contains(_search.toLowerCase()) ||
      c.category.toLowerCase().contains(_search.toLowerCase())).toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          EcoPageHeader(title: '🏷️ Green Labels'),

          // Search
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: AppColors.green.withOpacity(0.10), blurRadius: 12, offset: const Offset(0, 2))],
              ),
              child: Row(
                children: [
                  const Text('🔍', style: TextStyle(fontSize: 17, color: AppColors.t4)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => _search = v),
                      style: const TextStyle(fontSize: 13, color: AppColors.t1),
                      decoration: const InputDecoration(
                        hintText: 'Search certifications...',
                        hintStyle: TextStyle(color: AppColors.t4, fontSize: 13),
                        border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: EcoCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  const Text('💡', style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('Look for these labels when shopping to make truly sustainable choices.',
                      style: TextStyle(fontSize: 12, color: AppColors.t2, height: 1.4)),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 4),
          SectionHeader(title: '${filtered.length} Certifications'),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final cert = filtered[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GestureDetector(
                    onTap: () => _showDetail(context, cert),
                    child: EcoCard(
                      padding: EdgeInsets.zero,
                      child: Row(
                        children: [
                          // Icon sidebar
                          Container(
                            width: 72, height: 80,
                            decoration: BoxDecoration(
                              color: cert.bg,
                              borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), bottomLeft: Radius.circular(20)),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(cert.emoji, style: const TextStyle(fontSize: 28)),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(cert.name, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.t1)),
                                      const Spacer(),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                        decoration: BoxDecoration(color: cert.color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                                        child: Text(cert.category.split(' ').first,
                                          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: cert.color)),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(cert.desc, style: const TextStyle(fontSize: 11.5, color: AppColors.t3, height: 1.4),
                                    maxLines: 2, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 5),
                                  Text(cert.category, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.t4)),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: Text('›', style: const TextStyle(fontSize: 22, color: AppColors.t4)),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showDetail(BuildContext ctx, _Cert cert) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        builder: (_, ctrl) => SingleChildScrollView(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(width: 56, height: 56, decoration: BoxDecoration(color: cert.bg, borderRadius: BorderRadius.circular(16)),
                    child: Center(child: Text(cert.emoji, style: const TextStyle(fontSize: 30)))),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(cert.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.t1)),
                      EcoTag(label: cert.category, bg: cert.bg, fg: cert.color),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('What it means', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.t1)),
              const SizedBox(height: 6),
              Text(cert.desc + '\n\nThis certification ensures products meet rigorous environmental and social standards. When you see this label, you can trust the product aligns with sustainable practices.',
                style: const TextStyle(fontSize: 13, color: AppColors.t2, height: 1.55)),
              const SizedBox(height: 16),
              GreenButton(label: 'Learn More Online', onTap: () => Navigator.pop(ctx)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cert {
  final String emoji, name, desc, category;
  final Color color, bg;
  const _Cert(this.emoji, this.name, this.desc, this.category, this.color, this.bg);
}
