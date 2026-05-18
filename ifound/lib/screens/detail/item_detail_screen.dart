import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import 'claim_verification_screen.dart';

class ItemDetailScreen extends StatelessWidget {
  const ItemDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: Text('iFound', style: AppTextStyles.h3.copyWith(color: AppColors.primary)),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.share, color: AppColors.textPrimary), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image with badges
                  Stack(
                    children: [
                      Image.network(
                        'https://images.unsplash.com/photo-1627123424574-724758594e93?w=600&h=400&fit=crop',
                        height: 220,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(height: 220, color: AppColors.background),
                      ),
                      Positioned(
                        top: 12, left: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.primary, borderRadius: AppRadius.chipRadius),
                          child: Text('LOST', style: AppTextStyles.chipText.copyWith(color: AppColors.white)),
                        ),
                      ),
                      Positioned(
                        top: 40, left: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.white, borderRadius: AppRadius.chipRadius),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.location_on, size: 12, color: AppColors.primary),
                              const SizedBox(width: 3),
                              Text('Remera, Kigali', style: AppTextStyles.caption.copyWith(fontSize: 11)),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 12, right: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: AppRadius.cardRadius,
                            boxShadow: const [AppShadows.card],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('91%', style: AppTextStyles.h3.copyWith(color: AppColors.foundTeal)),
                              const SizedBox(width: 4),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Match', style: AppTextStyles.caption.copyWith(fontSize: 10)),
                                  Text('Confidence', style: AppTextStyles.caption.copyWith(fontSize: 10)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Reward banner
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(color: AppColors.matchedYellowBg, borderRadius: AppRadius.inputRadius),
                          child: Row(
                            children: [
                              const Icon(Icons.card_giftcard, size: 16, color: AppColors.matchedYellow),
                              const SizedBox(width: 8),
                              Text('Reward offered: 5,000 RWF', style: AppTextStyles.labelMedium.copyWith(color: AppColors.matchedYellow)),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        Text('Leather Wallet (Black)', style: AppTextStyles.h1),
                        const SizedBox(height: 4),
                        Text('Reported 2 hours ago', style: AppTextStyles.caption),
                        const SizedBox(height: AppSpacing.md),

                        Wrap(
                          spacing: 8,
                          children: [_tag('Personal Item'), _tag('Electronics-Free'), _tag('Found Near Stadiu')],
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // Description
                        Row(
                          children: [
                            Container(width: 3, height: 18, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(2))),
                            const SizedBox(width: 8),
                            Text('Description', style: AppTextStyles.h3),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Found a black leather bifold wallet near the Amahoro Stadium entrance. It contains several identification cards and a small amount of cash. The leather has some visible wear on the edges.',
                          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textDark, height: 1.6),
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // About the reporter
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: AppColors.white, borderRadius: AppRadius.cardRadius, border: Border.all(color: AppColors.border)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('About the reporter', style: AppTextStyles.labelMedium),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 22,
                                    backgroundImage: const NetworkImage('https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100&h=100&fit=crop&crop=face'),
                                    onBackgroundImageError: (e, s) {},
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(children: [
                                          Text('Aline M.', style: AppTextStyles.labelMedium),
                                          const SizedBox(width: 4),
                                          Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.foundTeal, shape: BoxShape.circle)),
                                        ]),
                                        Row(children: [
                                          const Icon(Icons.star, size: 12, color: AppColors.matchedYellow),
                                          const SizedBox(width: 2),
                                          Text('4.9', style: AppTextStyles.caption),
                                          const SizedBox(width: 6),
                                          Text('12 successful returns', style: AppTextStyles.caption),
                                        ]),
                                      ],
                                    ),
                                  ),
                                  OutlinedButton(
                                    onPressed: () {},
                                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), minimumSize: Size.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
                                    child: Text('View\nProfile', textAlign: TextAlign.center, style: AppTextStyles.caption.copyWith(fontSize: 10)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // Precise Location
                        Row(
                          children: [
                            Text('Precise Location', style: AppTextStyles.h3),
                            const Spacer(),
                            Text('Get Directions', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ClipRRect(
                          borderRadius: AppRadius.cardRadius,
                          child: Stack(
                            children: [
                              Image.network(
                                'https://images.unsplash.com/photo-1569336415962-a4bd9f69cd83?w=400&h=200&fit=crop',
                                height: 160, width: double.infinity, fit: BoxFit.cover,
                                errorBuilder: (c, e, s) => Container(height: 160, color: AppColors.background),
                              ),
                              Positioned.fill(
                                child: Center(
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                                    child: const Icon(Icons.location_on, color: AppColors.white, size: 20),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Center(child: Text('Found near the main entrance gate of Amahoro Stadium.', style: AppTextStyles.caption, textAlign: TextAlign.center)),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom CTA
          Container(
            padding: EdgeInsets.fromLTRB(AppSpacing.md, 10, AppSpacing.md, 10 + MediaQuery.of(context).padding.bottom),
            decoration: const BoxDecoration(color: AppColors.white, border: Border(top: BorderSide(color: AppColors.border, width: 0.5))),
            child: Row(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.chat_bubble_outline, size: 18, color: AppColors.textSecondary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 42,
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ClaimVerificationScreen())),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(21)),
                        elevation: 0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('This is mine — Claim it', style: AppTextStyles.buttonMedium),
                          const SizedBox(width: 6),
                          const Icon(Icons.verified, size: 15, color: AppColors.white),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: AppRadius.chipRadius),
      child: Text(text, style: AppTextStyles.caption.copyWith(fontSize: 11)),
    );
  }
}
