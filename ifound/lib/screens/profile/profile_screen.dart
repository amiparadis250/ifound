import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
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
      body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 0),
                child: Row(
                  children: [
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
                    const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary, size: 24),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Avatar
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: AppColors.background,
                      backgroundImage: const NetworkImage('https://picsum.photos/id/91/200/200'),
                      onBackgroundImageError: (e, s) {},
                    ),
                    Positioned(
                      bottom: 2,
                      right: 2,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.edit, size: 12, color: AppColors.white),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              // Name & phone
              Center(
                child: Text('Jean-Luc Karangwa', style: AppTextStyles.h2),
              ),
              const SizedBox(height: 2),
              Center(
                child: Text(
                  '+250 78X \u2022\u2022\u2022 \u2022\u2022\u2022',
                  style: AppTextStyles.bodySmall,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Stats row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                child: Row(
                  children: [
                    _statBox('Reported', '12'),
                    const SizedBox(width: AppSpacing.sm),
                    _statBox('Returned', '08'),
                    const SizedBox(width: AppSpacing.sm),
                    _statBox('Claims', '03'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Tab bar
              TabBar(
                controller: _tabController,
                labelColor: AppColors.textPrimary,
                unselectedLabelColor: AppColors.textSecondary,
                labelStyle: AppTextStyles.labelMedium,
                unselectedLabelStyle: AppTextStyles.labelMedium,
                indicatorColor: AppColors.primary,
                indicatorWeight: 2,
                tabs: const [
                  Tab(text: 'Lost Items'),
                  Tab(text: 'Found Items'),
                  Tab(text: 'Claim History'),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Current Active Cases
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  children: [
                    Text('Current Active Cases', style: AppTextStyles.labelMedium),
                    const Spacer(),
                    Text('View All', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              // Active case card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: AppRadius.cardRadius,
                    boxShadow: const [AppShadows.card],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            'https://picsum.photos/id/883/100/100',
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (c, e, s) => Container(
                              width: 60, height: 60, color: AppColors.background,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text('Leather Wallet', style: AppTextStyles.labelMedium),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryLight,
                                      borderRadius: AppRadius.chipRadius,
                                    ),
                                    child: Text(
                                      'LOST',
                                      style: AppTextStyles.chipText.copyWith(color: AppColors.primary),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.location_on_outlined, size: 12, color: AppColors.textSecondary),
                                  const SizedBox(width: 2),
                                  Text('Kigali Heights, Floor 2', style: AppTextStyles.caption),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'In Review \u2022 Oct 24',
                                style: AppTextStyles.caption.copyWith(color: AppColors.primary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Account Settings
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text('Account Settings', style: AppTextStyles.labelLarge),
              ),
              const SizedBox(height: AppSpacing.sm),

              _settingsTile(Icons.person_outline, 'Personal Information'),
              _settingsTile(Icons.lock_outline, 'Security & Privacy'),
              _settingsTile(Icons.notifications_none_outlined, 'Notification Preferences'),
              _settingsTile(Icons.help_outline, 'Help & Support'),

              // Log Out
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                child: Row(
                  children: [
                    const Icon(Icons.logout, size: 20, color: AppColors.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Text('Log Out', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
    );
  }

  Widget _statBox(String label, String count) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: AppRadius.inputRadius,
        ),
        child: Column(
          children: [
            Text(label, style: AppTextStyles.caption),
            const SizedBox(height: 2),
            Text(count, style: AppTextStyles.h3.copyWith(color: AppColors.primary)),
          ],
        ),
      ),
    );
  }

  Widget _settingsTile(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(title, style: AppTextStyles.bodyMedium)),
          const Icon(Icons.chevron_right, size: 20, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}
