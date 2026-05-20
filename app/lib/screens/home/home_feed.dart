import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import '../../core/services/item_service.dart';
import '../../core/services/api_service.dart';
import '../../core/services/notification_service.dart';

class HomeFeed extends StatefulWidget {
  final Function(int)? onSwitchTab;
  const HomeFeed({super.key, this.onSwitchTab});

  @override
  State<HomeFeed> createState() => _HomeFeedState();
}

class _HomeFeedState extends State<HomeFeed> {
  int _selectedFilter = 0;
  final _filters = ['All', 'Lost', 'Found', 'Matched'];
  List<dynamic> _lostItems = [];
  List<dynamic> _foundItems = [];
  List<dynamic> _matchedItems = [];
  List<dynamic> _allItems = [];
  bool _loading = true;
  int _unreadNotifications = 0;

  @override
  void initState() {
    super.initState();
    _loadItems();
    _loadUnreadCount();
  }

  Future<void> _loadUnreadCount() async {
    try {
      final res = await NotificationService.getNotifications();
      if (res['status'] == 'success') {
        final list = res['data'] as List? ?? [];
        setState(() => _unreadNotifications = list.where((n) => n['read'] != true).length);
      }
    } catch (_) {}
  }

  Future<void> _loadItems() async {
    setState(() => _loading = true);
    try {
      final allRes = await ItemService.getItems();
      final lostRes = await ItemService.getItems(type: 'LOST');
      final foundRes = await ItemService.getItems(type: 'FOUND');

      if (allRes['status'] == 'success') _allItems = allRes['data']['items'] ?? [];
      if (lostRes['status'] == 'success') _lostItems = lostRes['data']['items'] ?? [];
      if (foundRes['status'] == 'success') _foundItems = foundRes['data']['items'] ?? [];

      // Load matched items (items that have matches)
      try {
        final matchRes = await ApiService.get('/items', auth: true, query: {'type': 'FOUND'});
        if (matchRes['status'] == 'success') {
          _matchedItems = (matchRes['data']['items'] as List?)?.where((item) => item['reward'] != null).toList() ?? [];
        }
      } catch (_) {}
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadItems,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 0),
              child: Row(
                children: [
                  Image.asset('assets/ifound.png', width: 32, height: 32),
                  const SizedBox(width: 6),
                  Text('iFound', style: AppTextStyles.h2),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: AppColors.foundTealBg, borderRadius: AppRadius.chipRadius),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_on, size: 14, color: AppColors.foundTeal),
                        const SizedBox(width: 4),
                        Text('Kigali, Rwanda', style: AppTextStyles.labelSmall.copyWith(color: AppColors.foundTeal)),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/notifications').then((_) => _loadUnreadCount()),
                    child: Stack(
                      children: [
                        const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary),
                        if (_unreadNotifications > 0)
                          Positioned(
                            right: 0, top: 0,
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                              child: Text('$_unreadNotifications', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Search bar
            GestureDetector(
              onTap: () => widget.onSwitchTab?.call(1),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(color: AppColors.white, borderRadius: AppRadius.inputRadius, border: Border.all(color: AppColors.border)),
                  child: Row(
                    children: [
                      const SizedBox(width: 12),
                      const Icon(Icons.search, color: AppColors.textSecondary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(child: Text('Search lost & found items in Kigali...', style: AppTextStyles.bodySmall)),
                      Container(
                        margin: const EdgeInsets.all(6),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(6)),
                        child: const Icon(Icons.tune, size: 18, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Filter chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: List.generate(_filters.length, (i) {
                  final selected = _selectedFilter == i;
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedFilter = i),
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
            const SizedBox(height: AppSpacing.lg),

            if (_loading)
              const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
            else
              _buildContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (_selectedFilter) {
      case 0: return _buildAllView();
      case 1: return _buildFilteredView(_lostItems, 'LOST', 'Recently Lost in Kigali');
      case 2: return _buildFilteredView(_foundItems, 'FOUND', 'Recently Found in Kigali');
      case 3: return _buildMatchedView();
      default: return _buildAllView();
    }
  }

  // ALL - shows both lost and found sections
  Widget _buildAllView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Lost section
        _sectionHeader('Recently Lost in Kigali', () => widget.onSwitchTab?.call(1)),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 240,
          child: _lostItems.isEmpty
              ? Center(child: Text('No lost items yet', style: AppTextStyles.caption))
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  itemCount: _lostItems.length,
                  itemBuilder: (context, index) => _itemCard(_lostItems[index]),
                ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Found / Matches section
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: [
              Text('Suggested Matches', style: AppTextStyles.h3),
              const Spacer(),
              GestureDetector(
                onTap: () => widget.onSwitchTab?.call(1),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.matchedYellowBg, borderRadius: AppRadius.chipRadius),
                  child: Text('SMART AI', style: AppTextStyles.chipText.copyWith(color: AppColors.matchedYellow)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 220,
          child: _foundItems.isEmpty
              ? Center(child: Text('No matches yet', style: AppTextStyles.caption))
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  itemCount: _foundItems.length,
                  itemBuilder: (context, index) => _matchCard(_foundItems[index]),
                ),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }

  // LOST or FOUND filter - shows items in horizontal cards
  Widget _buildFilteredView(List<dynamic> items, String type, String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(title, () => widget.onSwitchTab?.call(1)),
        const SizedBox(height: AppSpacing.sm),
        if (items.isEmpty)
          Center(child: Padding(padding: const EdgeInsets.all(40), child: Text('No items yet', style: AppTextStyles.caption)))
        else
          SizedBox(
            height: 240,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              itemCount: items.length,
              itemBuilder: (context, index) => _itemCard(items[index]),
            ),
          ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }

  // MATCHED filter - shows items with match confidence
  Widget _buildMatchedView() {
    final items = _matchedItems.isNotEmpty ? _matchedItems : _foundItems;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: [
              Text('Your Matches', style: AppTextStyles.h3),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: AppColors.matchedYellowBg, borderRadius: AppRadius.chipRadius),
                child: Text('SMART AI', style: AppTextStyles.chipText.copyWith(color: AppColors.matchedYellow)),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (items.isEmpty)
          Center(child: Padding(padding: const EdgeInsets.all(40), child: Text('No matches found yet', style: AppTextStyles.caption)))
        else
          SizedBox(
            height: 220,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              itemCount: items.length,
              itemBuilder: (context, index) => _matchCard(items[index]),
            ),
          ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }

  Widget _sectionHeader(String title, VoidCallback onViewAll) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          Text(title, style: AppTextStyles.h3),
          const Spacer(),
          GestureDetector(
            onTap: onViewAll,
            child: Text('View all', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  Widget _itemCard(dynamic item) {
    final photos = (item['photos'] as List?) ?? [];
    final imageUrl = photos.isNotEmpty ? photos[0] : '';
    final type = item['type'] ?? 'LOST';
    final isLost = type == 'LOST';

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/item-detail', arguments: item['id']),
      child: Container(
        width: 200,
        margin: const EdgeInsets.only(right: AppSpacing.sm),
        child: Card(
          elevation: 4,
          shadowColor: const Color(0x20000000),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  imageUrl.isNotEmpty
                      ? Image.network(imageUrl, height: 130, width: double.infinity, fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => Container(height: 130, color: AppColors.background, child: const Icon(Icons.image, color: AppColors.textSecondary)))
                      : Container(height: 130, color: AppColors.background, child: const Icon(Icons.image, color: AppColors.textSecondary)),
                  Positioned(
                    top: 8, left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: isLost ? AppColors.primaryLight : AppColors.foundTealBg, borderRadius: AppRadius.chipRadius),
                      child: Text(type, style: AppTextStyles.chipText.copyWith(color: isLost ? AppColors.primary : AppColors.foundTeal)),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item['name'] ?? '', style: AppTextStyles.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    Row(children: [
                      const Icon(Icons.location_on, size: 13, color: AppColors.textSecondary),
                      const SizedBox(width: 3),
                      Expanded(child: Text(item['locationName'] ?? '', style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    ]),
                    const SizedBox(height: 4),
                    Text(_timeAgo(item['createdAt']), style: AppTextStyles.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _matchCard(dynamic item) {
    final photos = (item['photos'] as List?) ?? [];
    final imageUrl = photos.isNotEmpty ? photos[0] : '';

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/item-detail', arguments: item['id']),
      child: Container(
        width: 180,
        margin: const EdgeInsets.only(right: AppSpacing.sm),
        child: Card(
          elevation: 4,
          shadowColor: const Color(0x20000000),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  imageUrl.isNotEmpty
                      ? Image.network(imageUrl, height: 120, width: double.infinity, fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => Container(height: 120, color: AppColors.background, child: const Icon(Icons.image, color: AppColors.textSecondary)))
                      : Container(height: 120, color: AppColors.background, child: const Icon(Icons.image, color: AppColors.textSecondary)),
                  Positioned(
                    top: 8, left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.foundTeal, borderRadius: AppRadius.chipRadius),
                      child: Text('FOUND', style: AppTextStyles.chipText.copyWith(color: AppColors.white, fontSize: 10)),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item['name'] ?? '', style: AppTextStyles.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(item['locationName'] ?? '', style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _timeAgo(String? dateStr) {
    if (dateStr == null) return '';
    final date = DateTime.tryParse(dateStr);
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return 'Lost ${diff.inMinutes}m ago';
    if (diff.inHours < 24) return 'Lost ${diff.inHours}h ago';
    if (diff.inDays < 7) return 'Lost ${diff.inDays}d ago';
    return '${date.day}/${date.month}/${date.year}';
  }
}
