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
  int _selectedType = 0;
  int _selectedCategory = 0;
  final _types = ['All', 'Lost', 'Found'];
  final _categories = ['All', 'Electronics', 'Personal Items', 'Documents', 'Keys', 'Others'];
  final _categoryValues = [null, 'ELECTRONICS', 'PERSONAL_ITEMS', 'DOCUMENTS', 'KEYS', 'OTHERS'];
  String? _dateFilter;
  DateTimeRange? _dateRange;
  String? _timeFilter;
  TimeOfDay? _selectedTime;
  List<dynamic> _items = [];
  bool _loading = true;
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialFilter == 'LOST') _selectedType = 1;
    if (widget.initialFilter == 'FOUND') _selectedType = 2;
    _load();
  }

  String? get _typeFilter {
    if (_selectedType == 1) return 'LOST';
    if (_selectedType == 2) return 'FOUND';
    return null;
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange ?? DateTimeRange(start: DateTime.now().subtract(const Duration(days: 7)), end: DateTime.now()),
    );
    if (picked != null) {
      setState(() { _dateFilter = 'custom'; _dateRange = picked; });
      _load();
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _selectedTime ?? TimeOfDay.now());
    if (picked != null) {
      setState(() { _timeFilter = 'custom'; _selectedTime = picked; });
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final search = _searchController.text.trim().isNotEmpty ? _searchController.text.trim() : null;
      final response = await ItemService.getItems(
        type: _typeFilter,
        category: _categoryValues[_selectedCategory],
        search: search,
        limit: 50,
      );
      if (response['status'] == 'success') {
        var items = response['data']['items'] ?? [];
        // Client-side date filter
        if (_dateFilter != null) {
          final now = DateTime.now();
          items = items.where((item) {
            final created = DateTime.tryParse(item['createdAt'] ?? '');
            if (created == null) return false;
            final diff = now.difference(created);
            switch (_dateFilter) {
              case 'today': return diff.inHours < 24;
              case 'week': return diff.inDays < 7;
              case 'month': return diff.inDays < 30;
              case 'custom':
                if (_dateRange == null) return true;
                return created.isAfter(_dateRange!.start.subtract(const Duration(days: 1))) && created.isBefore(_dateRange!.end.add(const Duration(days: 1)));
              default: return true;
            }
          }).toList();
        }
        // Client-side time filter
        if (_timeFilter != null) {
          items = items.where((item) {
            final lostTime = item['lostTime'] as String?;
            if (lostTime == null) return _timeFilter == null;
            final parts = lostTime.split(':');
            if (parts.length < 2) return true;
            final hour = int.tryParse(parts[0]) ?? 0;
            switch (_timeFilter) {
              case 'morning': return hour >= 6 && hour < 12;
              case 'afternoon': return hour >= 12 && hour < 18;
              case 'evening': return hour >= 18 || hour < 6;
              case 'custom':
                if (_selectedTime == null) return true;
                return (hour - _selectedTime!.hour).abs() <= 2;
              default: return true;
            }
          }).toList();
        }
        setState(() => _items = items);
      }
    } catch (_) {}
    setState(() => _loading = false);
  }

  void _clearFilters() {
    setState(() {
      _selectedType = 0;
      _selectedCategory = 0;
      _dateFilter = null;
      _dateRange = null;
      _timeFilter = null;
      _selectedTime = null;
      _searchController.clear();
    });
    _load();
  }

  bool get _hasActiveFilters => _selectedType != 0 || _selectedCategory != 0 || _dateFilter != null || _timeFilter != null;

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
                // Filter toggle
                GestureDetector(
                  onTap: () => setState(() => _showFilters = !_showFilters),
                  child: Container(
                    margin: const EdgeInsets.all(6),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _showFilters || _hasActiveFilters ? AppColors.primary : AppColors.background,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(Icons.tune, size: 16, color: _showFilters || _hasActiveFilters ? AppColors.white : AppColors.textSecondary),
                  ),
                ),
                GestureDetector(
                  onTap: _load,
                  child: Container(
                    margin: const EdgeInsets.only(right: 6, top: 6, bottom: 6),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(6)),
                    child: const Icon(Icons.search, size: 16, color: AppColors.white),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Filters panel
        if (_showFilters) ...[
          const SizedBox(height: AppSpacing.sm),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: AppRadius.cardRadius,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Type filter
                Text('Type', style: AppTextStyles.labelSmall.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(_types.length, (i) => _chip(_types[i], _selectedType == i, () { setState(() => _selectedType = i); _load(); })),
                  ),
                ),
                const SizedBox(height: 10),

                // Category filter
                Text('Category', style: AppTextStyles.labelSmall.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(_categories.length, (i) => _chip(_categories[i], _selectedCategory == i, () { setState(() => _selectedCategory = i); _load(); })),
                  ),
                ),
                const SizedBox(height: 10),

                // Date filter
                Text('Date', style: AppTextStyles.labelSmall.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _chip('Any time', _dateFilter == null, () { setState(() => _dateFilter = null); _load(); }),
                      _chip('Today', _dateFilter == 'today', () { setState(() => _dateFilter = 'today'); _load(); }),
                      _chip('This week', _dateFilter == 'week', () { setState(() => _dateFilter = 'week'); _load(); }),
                      _chip('This month', _dateFilter == 'month', () { setState(() => _dateFilter = 'month'); _load(); }),
                      _chip(_dateRange != null ? '${_dateRange!.start.day}/${_dateRange!.start.month} - ${_dateRange!.end.day}/${_dateRange!.end.month}' : 'Pick dates', _dateFilter == 'custom', () => _pickDateRange()),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Time filter
                Text('Time', style: AppTextStyles.labelSmall.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _chip('Any time', _timeFilter == null, () { setState(() => _timeFilter = null); _load(); }),
                      _chip('Morning (6-12)', _timeFilter == 'morning', () { setState(() => _timeFilter = 'morning'); _load(); }),
                      _chip('Afternoon (12-18)', _timeFilter == 'afternoon', () { setState(() => _timeFilter = 'afternoon'); _load(); }),
                      _chip('Evening (18-24)', _timeFilter == 'evening', () { setState(() => _timeFilter = 'evening'); _load(); }),
                      _chip(_selectedTime != null ? _selectedTime!.format(context) : 'Pick time', _timeFilter == 'custom', () => _pickTime()),
                    ],
                  ),
                ),

                if (_hasActiveFilters) ...[
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: _clearFilters,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.clear_all, size: 16, color: Colors.red),
                        const SizedBox(width: 4),
                        Text('Clear all filters', style: AppTextStyles.caption.copyWith(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),

        // Quick type chips (always visible)
        if (!_showFilters)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: List.generate(_types.length, (i) {
                final selected = _selectedType == i;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: GestureDetector(
                    onTap: () { setState(() => _selectedType = i); _load(); },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.textPrimary : AppColors.white,
                        borderRadius: AppRadius.chipRadius,
                        border: Border.all(color: selected ? AppColors.textPrimary : AppColors.border),
                      ),
                      child: Text(_types[i], style: AppTextStyles.labelMedium.copyWith(color: selected ? AppColors.white : AppColors.textPrimary)),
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
              if (_hasActiveFilters)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: AppRadius.chipRadius),
                  child: Text('Filtered', style: AppTextStyles.caption.copyWith(color: AppColors.primary, fontSize: 10)),
                ),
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
                          if (_hasActiveFilters) ...[
                            const SizedBox(height: AppSpacing.sm),
                            TextButton(onPressed: _clearFilters, child: const Text('Clear filters')),
                          ],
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

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.white,
            borderRadius: AppRadius.chipRadius,
            border: Border.all(color: selected ? AppColors.primary : AppColors.border),
          ),
          child: Text(label, style: AppTextStyles.caption.copyWith(color: selected ? AppColors.white : AppColors.textPrimary, fontSize: 11)),
        ),
      ),
    );
  }
}

class _PostCard extends StatefulWidget {
  final dynamic item;
  final VoidCallback onTap;

  const _PostCard({required this.item, required this.onTap});

  @override
  State<_PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<_PostCard> {
  int _currentImage = 0;

  @override
  Widget build(BuildContext context) {
    final photos = (widget.item['photos'] as List?) ?? [];
    final user = widget.item['user'] ?? {};
    final type = widget.item['type'] ?? 'LOST';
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
                      Text(widget.item['locationName'] ?? '', style: AppTextStyles.caption.copyWith(fontSize: 11)),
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

          // Scrollable images
          GestureDetector(
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: photos.isNotEmpty
                    ? Stack(
                        children: [
                          SizedBox(
                            height: 300,
                            child: PageView.builder(
                              itemCount: photos.length,
                              onPageChanged: (i) => setState(() => _currentImage = i),
                              itemBuilder: (context, index) => Image.network(
                                photos[index],
                                height: 300, width: double.infinity, fit: BoxFit.cover,
                                errorBuilder: (c, e, s) => Container(height: 300, color: AppColors.background, child: const Icon(Icons.broken_image, size: 40, color: AppColors.textSecondary)),
                              ),
                            ),
                          ),
                          if (photos.length > 1)
                            Positioned(
                              top: 8, right: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
                                child: Text('${_currentImage + 1}/${photos.length}', style: const TextStyle(color: Colors.white, fontSize: 11)),
                              ),
                            ),
                          if (photos.length > 1)
                            Positioned(
                              bottom: 8, left: 0, right: 0,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(photos.length, (i) => Container(
                                  width: _currentImage == i ? 16 : 6,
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
                    : Container(height: 300, color: AppColors.background, child: const Center(child: Icon(Icons.image, size: 48, color: AppColors.textSecondary))),
              ),
            ),
          ),

          // Reward
          if (widget.item['reward'] != null)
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
                    Text('Reward: ${widget.item['reward']} RWF', style: AppTextStyles.labelSmall.copyWith(color: AppColors.matchedYellow)),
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
                  TextSpan(text: '${widget.item['name']}  ', style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w700)),
                  TextSpan(text: widget.item['description'] ?? ''),
                ],
              ),
            ),
          ),

          // Category + Time
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.background, borderRadius: AppRadius.chipRadius),
                  child: Text(widget.item['category']?.toString().replaceAll('_', ' ') ?? '', style: AppTextStyles.caption.copyWith(fontSize: 9)),
                ),
                const SizedBox(width: 8),
                Text(_timeAgo(widget.item['createdAt']), style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary, fontSize: 10)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _timeAgo(String? dateStr) {
    if (dateStr == null) return '';
    final date = DateTime.tryParse(dateStr);
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${date.day}/${date.month}/${date.year}';
  }
}
