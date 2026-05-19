import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import '../../core/services/item_service.dart';

class ItemsGridScreen extends StatefulWidget {
  final String? type;
  const ItemsGridScreen({super.key, this.type});

  @override
  State<ItemsGridScreen> createState() => _ItemsGridScreenState();
}

class _ItemsGridScreenState extends State<ItemsGridScreen> {
  List<dynamic> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final response = await ItemService.getItems(type: widget.type);
      if (response['status'] == 'success') {
        setState(() => _items = response['data']['items'] ?? []);
      }
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: Text(widget.type == 'LOST' ? 'Lost Items' : widget.type == 'FOUND' ? 'Found Items' : 'All Items', style: AppTextStyles.h3),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? Center(child: Text('No items yet', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    itemCount: _items.length,
                    itemBuilder: (context, index) => _PostCard(
                      item: _items[index],
                      type: widget.type,
                      onTap: () => Navigator.pushNamed(context, '/item-detail', arguments: _items[index]['id']),
                    ),
                  ),
                ),
    );
  }
}

class _PostCard extends StatefulWidget {
  final dynamic item;
  final String? type;
  final VoidCallback onTap;

  const _PostCard({required this.item, this.type, required this.onTap});

  @override
  State<_PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<_PostCard> {
  bool _liked = false;
  bool _showHeart = false;

  void _doubleTap() {
    setState(() { _liked = true; _showHeart = true; });
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _showHeart = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final photos = (item['photos'] as List?) ?? [];
    final imageUrl = photos.isNotEmpty ? photos[0] : '';
    final user = item['user'] ?? {};
    final isLost = item['type'] == 'LOST';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header - avatar, name, badge, more
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: isLost ? AppColors.primary : AppColors.foundTeal, width: 2),
                ),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.background,
                  backgroundImage: user['avatar'] != null ? NetworkImage(user['avatar']) : null,
                  child: user['avatar'] == null ? Text((user['name'] ?? 'A')[0], style: AppTextStyles.labelSmall) : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user['name'] ?? 'Anonymous', style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w700)),
                    Text(item['locationName'] ?? '', style: AppTextStyles.caption.copyWith(fontSize: 11)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: isLost ? AppColors.primary : AppColors.foundTeal, borderRadius: AppRadius.chipRadius),
                child: Text(item['type'] ?? '', style: AppTextStyles.chipText.copyWith(color: AppColors.white, fontSize: 9)),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.more_horiz, color: AppColors.textPrimary, size: 20),
            ],
          ),
        ),

        // Image with double-tap
        GestureDetector(
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: imageUrl.isNotEmpty
                  ? Image.network(imageUrl, height: 350, width: double.infinity, fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => Container(height: 350, color: AppColors.background))
                  : Container(height: 350, color: AppColors.background, child: const Center(child: Icon(Icons.image, size: 48, color: AppColors.textSecondary))),
            ),
          ),
        ),

        // Reward if any
        if (item['reward'] != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: AppColors.matchedYellowBg, borderRadius: AppRadius.chipRadius),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.card_giftcard, size: 12, color: AppColors.matchedYellow),
                  const SizedBox(width: 4),
                  Text('Reward: ${item['reward']} RWF', style: AppTextStyles.labelSmall.copyWith(color: AppColors.matchedYellow)),
                ],
              ),
            ),
          ),

        // Item name + description
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
          child: RichText(
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
              children: [
                TextSpan(text: '${item['name']}  ', style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w700)),
                TextSpan(text: item['description'] ?? ''),
              ],
            ),
          ),
        ),

        // Time ago
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
          child: Text(_timeAgo(item['createdAt']), style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary, fontSize: 10)),
        ),
      ],
    );
  }

  String _timeAgo(String? dateStr) {
    if (dateStr == null) return '';
    final date = DateTime.tryParse(dateStr);
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return '${diff.inMinutes} minutes ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${date.day}/${date.month}/${date.year}';
  }
}
