import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // Confetti dots
            ..._buildConfetti(),

            // Main content
            SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.md),

                  // Top icon + label
                  Row(
                    children: [
                      Container(
                        width: 24, height: 24,
                        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(6)),
                        child: const Icon(Icons.check, color: AppColors.white, size: 14),
                      ),
                      const SizedBox(width: 8),
                      Text('Success Confirmation', style: AppTextStyles.labelMedium),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Illustration
                  ClipRRect(
                    borderRadius: AppRadius.cardRadius,
                    child: Image.network(
                      'https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=400&h=300&fit=crop',
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => Container(
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: AppRadius.cardRadius,
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF8A65), Color(0xFFFFB74D)],
                          ),
                        ),
                        child: const Center(child: Icon(Icons.celebration, size: 60, color: AppColors.white)),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Title
                  Text(
                    'Item successfully\nreturned! 🎉',
                    style: AppTextStyles.displayMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    "You've made someone's day better. Thank you for being a hero in our community!",
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Returned item card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: AppRadius.cardRadius,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            'https://images.unsplash.com/photo-1627123424574-724758594e93?w=100&h=100&fit=crop',
                            width: 50, height: 50, fit: BoxFit.cover,
                            errorBuilder: (c, e, s) => Container(width: 50, height: 50, color: AppColors.background),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('RETURNED ITEM', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary, letterSpacing: 0.5)),
                              Text('Tan Leather Briefcase', style: AppTextStyles.labelLarge),
                              Row(
                                children: [
                                  const Icon(Icons.location_on, size: 12, color: AppColors.textSecondary),
                                  const SizedBox(width: 2),
                                  Text('Kigali Heights, KG 7 Ave', style: AppTextStyles.caption),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Reward received
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.returnedGreenBg,
                      borderRadius: AppRadius.inputRadius,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lock_open, size: 16, color: AppColors.returnedGreen),
                        const SizedBox(width: 8),
                        Text('Reward Received', style: AppTextStyles.labelMedium.copyWith(color: AppColors.returnedGreen)),
                        const Spacer(),
                        Text('RWF 15,000', style: AppTextStyles.h3.copyWith(color: AppColors.returnedGreen)),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Share button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.share, size: 18),
                      label: const Text('Share this story'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Back to home
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                      icon: const Icon(Icons.home, size: 18),
                      label: const Text('Back to Home'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildConfetti() {
    final random = Random(42);
    final colors = [
      AppColors.primary,
      AppColors.foundTeal,
      AppColors.matchedYellow,
      AppColors.returnedGreen,
      const Color(0xFF7C3AED),
      const Color(0xFFEC4899),
    ];
    return List.generate(30, (i) {
      return Positioned(
        top: random.nextDouble() * 700,
        left: random.nextDouble() * 350,
        child: Container(
          width: 6 + random.nextDouble() * 6,
          height: 6 + random.nextDouble() * 6,
          decoration: BoxDecoration(
            color: colors[random.nextInt(colors.length)],
            shape: random.nextBool() ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: random.nextBool() ? null : BorderRadius.circular(2),
          ),
        ),
      );
    });
  }
}
