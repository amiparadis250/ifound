import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import '../../core/services/item_service.dart';

class MyItemsScreen extends StatefulWidget {
  const MyItemsScreen({super.key});

  @override
  State<MyItemsScreen> createState() => _MyItemsScreenState();
}

class _MyItemsScreenState extends State<MyItemsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() { if (!_tabController.indexIsChanging) _load(); });
    _load();
  }

  String? get _typeFilter {
    if (_tabController.index == 1) return 'LOST';
    if (_tabController.index == 2) return 'FOUND';
    return null;
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final response = await ItemService.getMyItems(type: _typeFilter);
      if (response['status'] == 'success') {
        setState(() => _items = response['data'] ?? []);
      }
    } catch (_) {}
    setState(() => _loading = false);
  }

  Future<void> _deleteItem(String id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Are you sure you want to delete "$name"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm != true) return;

    final response = await ItemService.deleteItem(id);
    if (mounted) {
      if (response['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Item deleted')));
        _load();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response['message'] ?? 'Failed to delete')));
      }
    }
  }

  Future<void> _markResolved(String id) async {
    final response = await ItemService.updateItem(id, {'status': 'RESOLVED'});
    if (mounted) {
      if (response['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Marked as resolved!'), backgroundColor: AppColors.foundTeal));
        _load();
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: Text('My Items', style: AppTextStyles.h3.copyWith(color: AppColors.primary)),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [Tab(text: 'All'), Tab(text: 'Lost'), Tab(text: 'Found')],
        ),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _items.isEmpty
                ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.inventory_2_outlined, size: 48, color: AppColors.textSecondary),
                    const SizedBox(height: AppSpacing.sm),
                    Text('No items yet', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                  ]))
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: _items.length,
                      itemBuilder: (context, index) => _buildItemCard(_items[index]),
                    ),
                  ),
      ),
    );
  }

  Widget _buildItemCard(dynamic item) {
    final isLost = item['type'] == 'LOST';
    final isResolved = item['status'] == 'RESOLVED';
    final photos = (item['photos'] as List?) ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: isResolved ? AppColors.foundTeal.withValues(alpha: 0.5) : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Photo thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: photos.isNotEmpty
                    ? Image.network(photos[0], width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (c, e, s) => _placeholder())
                    : _placeholder(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: isLost ? AppColors.primary : AppColors.foundTeal, borderRadius: AppRadius.chipRadius),
                          child: Text(item['type'] ?? '', style: AppTextStyles.chipText.copyWith(color: AppColors.white, fontSize: 9)),
                        ),
                        if (isResolved) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: AppRadius.chipRadius),
                            child: Text('RESOLVED', style: AppTextStyles.chipText.copyWith(color: Colors.green, fontSize: 9)),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(item['name'] ?? '', style: AppTextStyles.labelMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(item['locationName'] ?? '', style: AppTextStyles.caption.copyWith(fontSize: 10), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              // Menu
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, size: 20, color: AppColors.textSecondary),
                onSelected: (value) {
                  if (value == 'view') Navigator.pushNamed(context, '/item-detail', arguments: item['id']);
                  if (value == 'resolve') _markResolved(item['id']);
                  if (value == 'delete') _deleteItem(item['id'], item['name'] ?? '');
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'view', child: Row(children: [Icon(Icons.visibility, size: 18), SizedBox(width: 8), Text('View')])),
                  if (!isResolved)
                    const PopupMenuItem(value: 'resolve', child: Row(children: [Icon(Icons.check_circle, size: 18, color: AppColors.foundTeal), SizedBox(width: 8), Text('Mark Resolved')])),
                  const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text('Delete', style: TextStyle(color: Colors.red))])),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _placeholder() => Container(width: 50, height: 50, decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.image, size: 20, color: AppColors.textSecondary));
}
