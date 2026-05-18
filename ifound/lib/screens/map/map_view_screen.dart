import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';

class MapViewScreen extends StatelessWidget {
  const MapViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Top bar
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
          child: Row(
            children: [
              Container(
                width: 28, height: 28,
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(7)),
                child: const Icon(Icons.phone_in_talk_rounded, color: AppColors.white, size: 14),
              ),
              const SizedBox(width: 6),
              Text('iFound', style: AppTextStyles.h3.copyWith(color: AppColors.primary)),
              const Spacer(),
              const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary, size: 22),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Search bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Container(
            height: 44,
            decoration: BoxDecoration(color: AppColors.white, borderRadius: AppRadius.inputRadius, border: Border.all(color: AppColors.border)),
            child: Row(
              children: [
                const SizedBox(width: 12),
                const Icon(Icons.search, color: AppColors.textSecondary, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text('Search items in Kigali...', style: AppTextStyles.bodySmall)),
                Container(
                  margin: const EdgeInsets.all(5),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(6)),
                  child: const Icon(Icons.tune, size: 16, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Map area
        Expanded(
          child: Stack(
            children: [
              // Map background
              Positioned.fill(
                child: Image.network(
                  'https://images.unsplash.com/photo-1524661135-423995f22d0b?w=800&h=1200&fit=crop',
                  fit: BoxFit.cover,
                  color: const Color(0xDD4A5568),
                  colorBlendMode: BlendMode.multiply,
                  errorBuilder: (c, e, s) => Container(color: const Color(0xFF3D4F3D)),
                ),
              ),

              // Map pins
              Positioned(top: 60, left: 50, child: _mapPin(AppColors.primary)),
              Positioned(top: 90, left: 140, child: _mapPin(AppColors.primary)),
              Positioned(top: 130, right: 60, child: _mapPin(AppColors.primary)),
              Positioned(top: 80, right: 100, child: _mapPin(AppColors.primary)),
              Positioned(top: 180, left: 80, child: _mapPin(AppColors.primary)),
              Positioned(top: 200, right: 80, child: _mapPin(AppColors.primary)),
              Positioned(bottom: 180, left: 120, child: _mapPin(AppColors.foundTeal)),
              Positioned(bottom: 140, right: 50, child: _mapPin(AppColors.primary)),
              Positioned(bottom: 200, left: 50, child: _mapPin(AppColors.primary)),

              // Legend
              Positioned(
                bottom: 130,
                left: 0, right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: AppRadius.chipRadius,
                      boxShadow: const [AppShadows.card],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
                        const SizedBox(width: 4),
                        Text('Lost Items', style: AppTextStyles.caption.copyWith(fontSize: 10)),
                        const SizedBox(width: 12),
                        Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.foundTeal, shape: BoxShape.circle)),
                        const SizedBox(width: 4),
                        Text('Found Items', style: AppTextStyles.caption.copyWith(fontSize: 10)),
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom nearby items panel
              Positioned(
                bottom: 0, left: 0, right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, -2))],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Handle
                      Center(child: Container(margin: const EdgeInsets.only(top: 10), width: 36, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 12, AppSpacing.md, 0),
                        child: Row(
                          children: [
                            Text('Nearby Items', style: AppTextStyles.h3),
                            const Spacer(),
                            Text('View all', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 150,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                          children: [
                            _nearbyCard('Brown Leather Wallet', 'Kimironko, Kigali', 'LOST', AppColors.primary, 'https://images.unsplash.com/photo-1627123424574-724758594e93?w=200&h=150&fit=crop'),
                            _nearbyCard('Silver MacBook Air', 'Kacyiru, Kigali', 'FOUND', AppColors.foundTeal, 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=200&h=150&fit=crop'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _mapPin(Color color) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 6, spreadRadius: 1)],
      ),
      child: const Icon(Icons.location_on, color: AppColors.white, size: 14),
    );
  }

  Widget _nearbyCard(String title, String location, String badge, Color badgeColor, String imageUrl) {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 10),
      child: Card(
        elevation: 2,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Image.network(imageUrl, height: 80, width: double.infinity, fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => Container(height: 80, color: AppColors.background)),
                Positioned(
                  top: 6, left: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: badgeColor, borderRadius: AppRadius.chipRadius),
                    child: Text(badge, style: AppTextStyles.chipText.copyWith(color: AppColors.white, fontSize: 8)),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.labelSmall.copyWith(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Row(children: [
                    const Icon(Icons.location_on, size: 10, color: AppColors.textSecondary),
                    const SizedBox(width: 2),
                    Expanded(child: Text(location, style: AppTextStyles.caption.copyWith(fontSize: 9), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
