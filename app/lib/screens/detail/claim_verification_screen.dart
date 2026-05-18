import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';

class ClaimVerificationScreen extends StatelessWidget {
  const ClaimVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: Text('Verify your ownership', style: AppTextStyles.h3),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.help_outline, color: AppColors.textSecondary), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          // Progress indicator
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                Expanded(child: Container(height: 4, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(width: 4),
                Expanded(child: Container(height: 4, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(width: 4),
                Expanded(child: Container(height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.md),

                  // Item card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: AppRadius.cardRadius,
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            'https://images.unsplash.com/photo-1627123424574-724758594e93?w=100&h=100&fit=crop',
                            width: 52, height: 52, fit: BoxFit.cover,
                            errorBuilder: (c, e, s) => Container(width: 52, height: 52, color: AppColors.border),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Black Leather Wallet', style: AppTextStyles.labelLarge),
                              Text('Found at Kigali Heights, Level 2', style: AppTextStyles.caption),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.foundTeal, shape: BoxShape.circle)),
                                  const SizedBox(width: 4),
                                  Text('Verified Post', style: AppTextStyles.caption.copyWith(color: AppColors.foundTeal)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Hidden detail
                  Text('Describe a hidden detail', style: AppTextStyles.labelLarge),
                  const SizedBox(height: 4),
                  Text(
                    'Mention something not visible in the public photos (e.g., contents, serial number, or specific scratches).',
                    style: AppTextStyles.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'e.g. There is a small coffee stain inside the cash pocket...',
                      hintStyle: AppTextStyles.bodySmall,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Last location
                  Text('Last location remembered', style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Where did you last have it?',
                      hintStyle: AppTextStyles.bodySmall,
                      prefixIcon: const Icon(Icons.location_on_outlined, size: 20),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Confirm reward
                  Text('Confirm reward', style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: AppRadius.inputRadius,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Optional reward for the finder', style: AppTextStyles.labelMedium),
                              Text('This encourages honesty and gratitude.', style: AppTextStyles.caption),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: AppRadius.inputRadius,
                          ),
                          child: Text('RWF 50', style: AppTextStyles.labelMedium),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Privacy notice
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: AppRadius.cardRadius,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.shield_outlined, size: 20, color: AppColors.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Privacy & Security', style: AppTextStyles.labelMedium),
                              const SizedBox(height: 2),
                              Text(
                                'Your answers are only shared with the finder to verify your identity. If they reject the claim, your details remain encrypted.',
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),

          // Bottom
          Padding(
            padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm + MediaQuery.of(context).padding.bottom),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Claim submitted successfully!'), backgroundColor: AppColors.foundTeal),
                      );
                    },
                    child: const Text('Submit Claim'),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text('Cancelling will return you to item details.', style: AppTextStyles.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
