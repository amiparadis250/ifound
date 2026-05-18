import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search input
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
                const Expanded(
                  child: TextField(
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: 'Search lost & found items...',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.all(6),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(6)),
                  child: const Icon(Icons.tune, size: 16, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Recent searches
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text('Recent Searches', style: AppTextStyles.labelLarge),
        ),
        const SizedBox(height: AppSpacing.sm),
        _recentItem('Black leather wallet'),
        _recentItem('iPhone 13 Pro'),
        _recentItem('Car keys Toyota'),
        _recentItem('Blue backpack'),

        const SizedBox(height: AppSpacing.lg),

        // Popular categories
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text('Popular Categories', style: AppTextStyles.labelLarge),
        ),
        const SizedBox(height: AppSpacing.sm),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _categoryChip(Icons.phone_android, 'Electronics'),
              _categoryChip(Icons.vpn_key, 'Keys'),
              _categoryChip(Icons.badge, 'Documents'),
              _categoryChip(Icons.backpack, 'Bags'),
              _categoryChip(Icons.watch, 'Accessories'),
              _categoryChip(Icons.pets, 'Pets'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _recentItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
      child: Row(
        children: [
          const Icon(Icons.history, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: AppTextStyles.bodyMedium)),
          const Icon(Icons.north_west, size: 14, color: AppColors.textSecondary),
        ],
      ),
    );
  }

  Widget _categoryChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.chipRadius,
        border: Border.all(color: AppColors.border),
        boxShadow: const [AppShadows.card],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(label, style: AppTextStyles.labelMedium),
        ],
      ),
    );
  }
}
