import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';

class HomeFeed extends StatefulWidget {
  const HomeFeed({super.key});

  @override
  State<HomeFeed> createState() => _HomeFeedState();
}

class _HomeFeedState extends State<HomeFeed> {
  int _selectedFilter = 0;
  final _filters = ['All', 'Lost', 'Found', 'Matched'];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top bar
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 0),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.phone_in_talk_rounded, color: AppColors.white, size: 16),
                ),
                const SizedBox(width: 6),
                Text('iFound', style: AppTextStyles.h2),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.foundTealBg,
                    borderRadius: AppRadius.chipRadius,
                  ),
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
                  onTap: () => Navigator.pushNamed(context, '/notifications'),
                  child: const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: AppRadius.inputRadius,
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  const Icon(Icons.search, color: AppColors.textSecondary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Search lost & found items in Kigali...', style: AppTextStyles.bodySmall)),
                  Container(
                    margin: const EdgeInsets.all(6),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.tune, size: 18, color: AppColors.textSecondary),
                  ),
                ],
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
                      child: Text(
                        _filters[i],
                        style: AppTextStyles.labelMedium.copyWith(color: selected ? AppColors.white : AppColors.textPrimary),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Recently Lost
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                Text('Recently Lost in Kigali', style: AppTextStyles.h3),
                const Spacer(),
                Text('View all', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          SizedBox(
            height: 240,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              children: [
                _lostItemCard('Black Leather Wallet', 'Nyarugenge, CBD', 'Lost 2 hours ago',
                    'https://images.unsplash.com/photo-1627123424574-724758594e93?w=400&h=300&fit=crop'),
                _lostItemCard('iPhone 13 Pro', 'Kigali Heights', 'Lost 4 hours ago',
                    'https://images.unsplash.com/photo-1632633173522-47456de71b76?w=400&h=300&fit=crop'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Suggested Matches
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                Text('Suggested Matches', style: AppTextStyles.h3),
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

          SizedBox(
            height: 220,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              children: [
                _matchCard('Silver Watch', 'Based on your report', '91% MATCH',
                    'https://images.unsplash.com/photo-1524592094714-0f0654e20314?w=400&h=300&fit=crop'),
                _matchCard('Toyota Car Key', 'Found in Kimironko', '88% MATCH',
                    'https://images.unsplash.com/photo-1553440569-bcc63803a83d?w=400&h=300&fit=crop'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  Widget _lostItemCard(String title, String location, String time, String imageUrl) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/item-detail'),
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
                  Image.network(imageUrl, height: 130, width: double.infinity, fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(height: 130, color: AppColors.background, child: const Icon(Icons.image, color: AppColors.textSecondary))),
                  Positioned(
                    top: 8, left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: AppRadius.chipRadius),
                      child: Text('LOST', style: AppTextStyles.chipText.copyWith(color: AppColors.primary)),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    Row(children: [
                      const Icon(Icons.location_on, size: 13, color: AppColors.textSecondary),
                      const SizedBox(width: 3),
                      Expanded(child: Text(location, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    ]),
                    const SizedBox(height: 4),
                    Text(time, style: AppTextStyles.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _matchCard(String title, String subtitle, String matchPercent, String imageUrl) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/item-detail'),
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
                  Image.network(imageUrl, height: 120, width: double.infinity, fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(height: 120, color: AppColors.background, child: const Icon(Icons.image, color: AppColors.textSecondary))),
                  Positioned(
                    top: 8, left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.foundTeal, borderRadius: AppRadius.chipRadius),
                      child: Text(matchPercent, style: AppTextStyles.chipText.copyWith(color: AppColors.white, fontSize: 10)),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(subtitle, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
