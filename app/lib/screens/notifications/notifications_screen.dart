import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.arrow_back_ios, size: 20, color: AppColors.textPrimary),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Icon(Icons.phone_in_talk_rounded, color: AppColors.white, size: 14),
                    ),
                    const SizedBox(width: 6),
                    Text('iFound', style: AppTextStyles.h3.copyWith(color: AppColors.primary)),
                    const Spacer(),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: AppColors.textPrimary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.notifications, color: AppColors.white, size: 16),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text('Notifications', style: AppTextStyles.displayLarge),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Today section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text('Today', style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary)),
              ),
              const SizedBox(height: AppSpacing.sm),

              _notificationCard(
                icon: Icons.auto_awesome,
                iconColor: AppColors.primary,
                iconBg: AppColors.primaryLight,
                title: 'New Potential Match!',
                body: 'We found an item matching your "Blue Passport" report in Nyarugenge.',
                time: '2h',
              ),
              _notificationCard(
                icon: Icons.location_on,
                iconColor: AppColors.foundTeal,
                iconBg: AppColors.foundTealBg,
                title: 'Location Verified',
                body: 'The drop-off point at Kigali Heights has been verified by the finder.',
                time: '5h',
              ),

              const SizedBox(height: AppSpacing.md),

              // Yesterday section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text('Yesterday', style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary)),
              ),
              const SizedBox(height: AppSpacing.sm),

              _notificationCard(
                icon: Icons.card_giftcard,
                iconColor: AppColors.matchedYellow,
                iconBg: AppColors.matchedYellowBg,
                title: 'Reward Claimed',
                body: 'The finder has successfully received the 5,000 RWF gratitude reward.',
                time: '1d',
              ),
              _notificationCard(
                icon: Icons.mail,
                iconColor: AppColors.primary,
                iconBg: AppColors.primaryLight,
                title: 'New Message',
                body: 'Jean-Claude sent you a message about the lost Car Keys.',
                time: '1d',
              ),

              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }

  Widget _notificationCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String body,
    required String time,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: AppRadius.cardRadius,
          boxShadow: const [AppShadows.card],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(title, style: AppTextStyles.labelMedium)),
                      Text(time, style: AppTextStyles.caption),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(body, style: AppTextStyles.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
