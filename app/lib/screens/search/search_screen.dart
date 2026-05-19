import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import '../../core/services/item_service.dart';

class SearchScreen extends StatefulWidget {
  final String? initialFilter;
  const SearchScreen({super.key, this.initialFilter});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  int _selectedFilter = 0;
  final _filters = ['All', 'Lost', 'Found'];
  List<dynamic> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialFilter == 'LOST') _selectedFilter = 1;
    if (widget.initialFilter == 'FOUND') _selectedFilter = 2;
    _load();
  }

  String? get _typeFilter {
    if (_selectedFilter == 1) return 'LOST';
    if (_selectedFilter == 2) return 'FOUND';
    return null;
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final search = _searchController.text.trim().isNotEmpty ? _searchController.text.trim() : null;
      final response = await ItemService.getItems(type: _typeFilter, search: search);
      if (response['status'] == 'success') {
        setState(() => _items = response['data']['items'] ?? []);
      }
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 0),
          child: Container(
            height: 48,
            decoration: BoxDecoration(color: AppColors.white, borderRadius: AppRadius.inputRadius, border: Border.all(color: AppColors.border)),
            child: Row(
              children: [
                const SizedBox(width: 12),
                const Icon(Icons.search, color: AppColors.textSecondary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Search items...',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                    onSubmitted: (_) => _load(),
                  ),
                ),
                if (_searchController.text.isNotEmpty)
                  GestureDetector(
                    onTap: () { _searchController.clear(); _load(); },
                    child: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.close, size: 18, color: AppColors.textSecondary)),
                  ),
                GestureDetector(
                  onTap: _load,
                  child: Container(
                    margin: const EdgeInsets.all(6),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(6)),
                    child: const Icon(Icons.search, size: 16, color: AppColors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Filter chips
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: List.generate(_filters.length, (i) {
              final selected = _selectedFilter == i;
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: GestureDetector(
                  onTap: () { setState(() => _selectedFilter = i); _load(); },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.textPrimary : AppColors.white,
                      borderRadius: AppRadius.chipRadius,
                      border: Border.all(color: selected ? AppColors.textPrimary : AppColors.border),
                    ),
                    child: Text(_filters[i], style: AppTextStyles.labelMedium.copyWith(color: selected ? AppColors.white : AppColors.textPrimary)),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Results count
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: [
              Text('${_items.length} items', style: AppTextStyles.caption),
              const Spacer(),
              Text(_typeFilter ?? 'All types', style: AppTextStyles.caption.copyWith(color: AppColors.primary)),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Items feed
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _items.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.search_off, size: 48, color: AppColors.textSecondary),
                          const SizedBox(height: AppSpacing.sm),
                          Text('No items found', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        itemCount: _items.length,
                        itemBuilder: (context, index) => _PostCard(item: _items[index], onTap: () => Navigator.pushNamed(context, '/item-detail', arguments: _items[index]['id'])),
                      ),
                    ),
        ),
      ],
    );
  }
}

class _PostCard extends StatelessWidget {
  final dynamic item;
  final VoidCallback onTap;

  const _PostCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final photos = (item['photos'] as List?) ?? [];
    final imageUrl = photos.isNotEmpty ? photos[0] : '';
    final user = item['user'] ?? {};
    final type = item['type'] ?? 'LOST';
    final isLost = type == 'LOST';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: isLost ? AppColors.primary : AppColors.foundTeal, width: 2)),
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
                child: Text(type, style: AppTextStyles.chipText.copyWith(color: AppColors.white, fontSize: 9)),
              ),
            ],
          ),
        ),

        // Image
        GestureDetector(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: imageUrl.isNotEmpty
                  ? Image.network(imageUrl, height: 300, width: double.infinity, fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => Container(height: 300, color: AppColors.background))
                  : Container(height: 300, color: AppColors.background, child: const Center(child: Icon(Icons.image, size: 48, color: AppColors.textSecondary))),
            ),
          ),
        ),

        // Reward
        if (item['reward'] != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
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

        // Name + description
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

        // Time
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
          child: Text(_timeAgo(item['createdAt']), style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary, fontSize: 10)),
        ),

        const Divider(height: 1, color: AppColors.border),
        const SizedBox(height: 12),
      ],
      ),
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
