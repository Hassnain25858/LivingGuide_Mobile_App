import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/shared_widgets.dart';

class ImageGalleryScreen extends StatefulWidget {
  const ImageGalleryScreen({super.key});

  @override
  State<ImageGalleryScreen> createState() => _ImageGalleryScreenState();
}

class _ImageGalleryScreenState extends State<ImageGalleryScreen> {
  int _chipIndex = 0;
  final _chips = ['All', 'Nature', 'Zero Waste', 'Gardens', 'Solar', 'Transport'];

  // Gallery items using emojis and colors since we don't have actual images
  final _items = [
    _GalleryItem('🌲', 'Ancient Forest', 'Biodiversity', const Color(0xFF1B5E20)),
    _GalleryItem('🌊', 'Clean Ocean', 'Marine Life', const Color(0xFF0277BD)),
    _GalleryItem('🌻', 'Wildflower Meadow', 'Nature', const Color(0xFFf57f17)),
    _GalleryItem('♻️', 'Zero Waste Kitchen', 'Zero Waste', const Color(0xFF2E7D32)),
    _GalleryItem('☀️', 'Solar Farm', 'Energy', const Color(0xFFf9a825)),
    _GalleryItem('🌿', 'Rooftop Garden', 'Urban Farming', const Color(0xFF388E3C)),
    _GalleryItem('🚲', 'Cycling Path', 'Transport', const Color(0xFF00695C)),
    _GalleryItem('🐝', 'Beehive', 'Biodiversity', const Color(0xFFFF8F00)),
    _GalleryItem('🌱', 'Community Garden', 'Gardens', const Color(0xFF43A047)),
    _GalleryItem('💧', 'Rainwater Tank', 'Water', const Color(0xFF0288D1)),
    _GalleryItem('🏡', 'Eco Home', 'Architecture', const Color(0xFF5D4037)),
    _GalleryItem('🐋', 'Whale Migration', 'Marine Life', const Color(0xFF1565C0)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          EcoPageHeader(title: '🖼️ Image Gallery'),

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

          const SizedBox(height: 10),

          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.85,
              ),
              itemCount: _items.length,
              itemBuilder: (_, i) {
                final item = _items[i];
                return GestureDetector(
                  onTap: () => _showFullImage(context, item),
                  child: Hero(
                    tag: 'gallery_$i',
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [BoxShadow(color: item.color.withOpacity(0.25), blurRadius: 12, offset: const Offset(0, 4))],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [item.color, item.color.withOpacity(0.7)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: Center(child: Text(item.emoji, style: const TextStyle(fontSize: 52))),
                            ),
                            Positioned(
                              bottom: 0, left: 0, right: 0,
                              child: Container(
                                padding: const EdgeInsets.fromLTRB(10, 20, 10, 10),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Colors.transparent, Colors.black.withOpacity(0.55)],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                                    Text(item.category, style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.75))),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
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

  void _showFullImage(BuildContext ctx, _GalleryItem item) {
    showDialog(
      context: ctx,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              height: 300,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  colors: [item.color, item.color.withOpacity(0.7)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(item.emoji, style: const TextStyle(fontSize: 80)),
                  const SizedBox(height: 12),
                  Text(item.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                  Text(item.category, style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.75))),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(ctx),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(12)),
                    child: const Text('Close', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.t1)),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () { Navigator.pop(ctx); },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(12)),
                    child: const Text('Share', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GalleryItem {
  final String emoji, title, category;
  final Color color;
  const _GalleryItem(this.emoji, this.title, this.category, this.color);
}
