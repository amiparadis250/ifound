import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import '../../core/services/item_service.dart';
import 'claim_verification_screen.dart';

class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({super.key});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  Map<String, dynamic>? _item;
  bool _loading = true;
  int _currentImage = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = ModalRoute.of(context)?.settings.arguments as String?;
    if (id != null && _item == null) _loadItem(id);
  }

  Future<void> _loadItem(String id) async {
    try {
      final response = await ItemService.getItemById(id);
      if (response['status'] == 'success') {
        setState(() => _item = response['data']);
      }
    } catch (_) {}
    setState(() => _loading = false);
  }

  void _shareItem() {
    if (_item == null) return;
    final type = _item!['type'] == 'LOST' ? '🔴 LOST' : '🟢 FOUND';
    final name = _item!['name'] ?? '';
    final location = _item!['locationName'] ?? '';
    final description = _item!['description'] ?? '';
    final reward = _item!['reward'] != null ? '\n💰 Reward: ${_item!['reward']} RWF' : '';

    final text = '''$type: $name

📍 Location: $location
📝 $description$reward

Seen this item? Help reunite it with its owner on iFound!

#iFound #Kigali #LostAndFound''';

    SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context))),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_item == null) {
      return Scaffold(
        appBar: AppBar(leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context))),
        body: const Center(child: Text('Item not found')),
      );
    }

    final photos = (_item!['photos'] as List?) ?? [];
    final type = _item!['type'] ?? 'LOST';
    final user = _item!['user'] ?? {};
    final isLost = type == 'LOST';

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: Text('iFound', style: AppTextStyles.h3.copyWith(color: AppColors.primary)),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.share, color: AppColors.textPrimary), onPressed: _shareItem),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // Image Slider
                if (photos.isNotEmpty)
                  Stack(
                    children: [
                      SizedBox(
                        height: 260,
                        child: PageView.builder(
                          itemCount: photos.length,
                          onPageChanged: (i) => setState(() => _currentImage = i),
                          itemBuilder: (context, index) => Image.network(
                            photos[index],
                            height: 260, width: double.infinity, fit: BoxFit.cover,
                            errorBuilder: (c, e, s) => Container(height: 260, color: AppColors.background, child: const Icon(Icons.image, size: 40)),
                          ),
                        ),
                      ),
                      // Type badge
                      Positioned(
                        top: 12, left: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: isLost ? AppColors.primary : AppColors.foundTeal, borderRadius: AppRadius.chipRadius),
                          child: Text(type, style: AppTextStyles.chipText.copyWith(color: AppColors.white)),
                        ),
                      ),
                      // Image counter
                      if (photos.length > 1)
                        Positioned(
                          top: 12, right: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: Colors.black54, borderRadius: AppRadius.chipRadius),
                            child: Text('${_currentImage + 1}/${photos.length}', style: AppTextStyles.chipText.copyWith(color: AppColors.white, fontSize: 11)),
                          ),
                        ),
                      // Dots indicator
                      if (photos.length > 1)
                        Positioned(
                          bottom: 12, left: 0, right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(photos.length, (i) => Container(
                              width: _currentImage == i ? 20 : 6,
                              height: 6,
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              decoration: BoxDecoration(
                                color: _currentImage == i ? AppColors.white : Colors.white54,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            )),
                          ),
                        ),
                    ],
                  )
                else
                  Container(height: 200, color: AppColors.background, child: const Center(child: Icon(Icons.image, size: 48, color: AppColors.textSecondary))),

                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Reward
                      if (_item!['reward'] != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: AppSpacing.md),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(color: AppColors.matchedYellowBg, borderRadius: AppRadius.inputRadius),
                          child: Row(
                            children: [
                              const Icon(Icons.card_giftcard, size: 16, color: AppColors.matchedYellow),
                              const SizedBox(width: 8),
                              Text('Reward: ${_item!['reward']} RWF', style: AppTextStyles.labelMedium.copyWith(color: AppColors.matchedYellow)),
                            ],
                          ),
                        ),

                      Text(_item!['name'] ?? '', style: AppTextStyles.h1),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Expanded(child: Text(_item!['locationName'] ?? '', style: AppTextStyles.caption)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(_timeAgo(_item!['createdAt']), style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
                      const SizedBox(height: AppSpacing.lg),

                      // Category tag
                      Wrap(
                        spacing: 8,
                        children: [
                          _tag(_item!['category']?.toString().replaceAll('_', ' ') ?? ''),
                          if (_item!['contactPref'] == 'IN_APP') _tag('In-app chat only'),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Description
                      Row(
                        children: [
                          Container(width: 3, height: 18, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(2))),
                          const SizedBox(width: 8),
                          Text('Description', style: AppTextStyles.h3),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(_item!['description'] ?? '', style: AppTextStyles.bodyMedium.copyWith(height: 1.6)),
                      const SizedBox(height: AppSpacing.lg),

                      // Location Map
                      Row(
                        children: [
                          Container(width: 3, height: 18, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(2))),
                          const SizedBox(width: 8),
                          Text('Location', style: AppTextStyles.h3),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ClipRRect(
                        borderRadius: AppRadius.cardRadius,
                        child: SizedBox(
                          height: 180,
                          child: MapWidget(
                            styleUri: MapboxStyles.STANDARD,
                            viewport: CameraViewportState(
                              center: Point(coordinates: Position(
                                (_item!['longitude'] as num).toDouble(),
                                (_item!['latitude'] as num).toDouble(),
                              )),
                              zoom: 14.0,
                            ),
                            onMapCreated: (map) async {
                              final mgr = await map.annotations.createCircleAnnotationManager();
                              await mgr.create(CircleAnnotationOptions(
                                geometry: Point(coordinates: Position(
                                  (_item!['longitude'] as num).toDouble(),
                                  (_item!['latitude'] as num).toDouble(),
                                )),
                                circleRadius: 12,
                                circleColor: isLost ? 0xFFE53935 : 0xFF26A69A,
                                circleStrokeWidth: 3,
                                circleStrokeColor: 0xFFFFFFFF,
                              ));
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Reporter
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: AppColors.white, borderRadius: AppRadius.cardRadius, border: Border.all(color: AppColors.border)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('About the reporter', style: AppTextStyles.labelMedium),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor: AppColors.background,
                                  backgroundImage: user['avatar'] != null ? NetworkImage(user['avatar']) : null,
                                  child: user['avatar'] == null ? const Icon(Icons.person, color: AppColors.textSecondary) : null,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(user['name'] ?? 'Anonymous', style: AppTextStyles.labelMedium),
                                      Text('Reporter', style: AppTextStyles.caption),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Bottom CTA
          Container(
            padding: EdgeInsets.fromLTRB(AppSpacing.md, 10, AppSpacing.md, 10 + MediaQuery.of(context).padding.bottom),
            decoration: const BoxDecoration(color: AppColors.white, border: Border(top: BorderSide(color: AppColors.border, width: 0.5))),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => ClaimVerificationScreen(itemId: _item!['id'], itemName: _item!['name'] ?? ''),
                )),
                child: const Text('This is mine — Claim it'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: AppRadius.chipRadius),
      child: Text(text, style: AppTextStyles.caption.copyWith(fontSize: 11)),
    );
  }

  String _timeAgo(String? dateStr) {
    if (dateStr == null) return '';
    final date = DateTime.tryParse(dateStr);
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return 'Reported ${diff.inMinutes}m ago';
    if (diff.inHours < 24) return 'Reported ${diff.inHours}h ago';
    if (diff.inDays < 7) return 'Reported ${diff.inDays}d ago';
    return 'Reported ${date.day}/${date.month}/${date.year}';
  }
}
