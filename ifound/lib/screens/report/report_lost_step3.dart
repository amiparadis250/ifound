import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';

class ReportLostStep3 extends StatefulWidget {
  const ReportLostStep3({super.key});

  @override
  State<ReportLostStep3> createState() => _ReportLostStep3State();
}

class _ReportLostStep3State extends State<ReportLostStep3> {
  bool _offerReward = true;
  int _contactPref = 0; // 0 = in-app, 1 = phone

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: Text('Report Lost Item', style: AppTextStyles.h3.copyWith(color: AppColors.primary)),
        centerTitle: true,
        actions: [IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.popUntil(context, (r) => r.isFirst))],
      ),
      body: Column(
        children: [
          // Progress bar
          Container(height: 3, color: AppColors.background, child: FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: 1.0, child: Container(color: AppColors.primary))),

          // Step indicator
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
            child: Row(
              children: [
                Text('Step 3 of 3', style: AppTextStyles.caption),
                const Spacer(),
                Text('Final Review', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.sm),

                  // Reward toggle
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: AppRadius.inputRadius),
                    child: Row(
                      children: [
                        const Icon(Icons.monetization_on_outlined, size: 20, color: AppColors.textSecondary),
                        const SizedBox(width: 8),
                        Text('Offer a reward?', style: AppTextStyles.labelMedium),
                        const Spacer(),
                        Switch(
                          value: _offerReward,
                          onChanged: (v) => setState(() => _offerReward = v),
                          activeColor: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                  if (_offerReward) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: AppRadius.inputRadius),
                      child: Row(
                        children: [
                          Text('RWF', style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary)),
                          const SizedBox(width: 10),
                          Text('25000', style: AppTextStyles.h2),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('Rewards encourage faster returns in Kigali.', style: AppTextStyles.caption),
                  ],
                  const SizedBox(height: AppSpacing.lg),

                  // Contact Preference
                  Text('CONTACT PREFERENCE', style: AppTextStyles.labelSmall.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                  const SizedBox(height: AppSpacing.sm),
                  _contactOption(0, 'In-app message only', 'Keep your number private'),
                  const SizedBox(height: AppSpacing.sm),
                  _contactOption(1, 'Show my phone number', 'Direct calls for faster recovery'),
                  const SizedBox(height: AppSpacing.xl),

                  // Listing Preview
                  Text('LISTING PREVIEW', style: AppTextStyles.labelSmall.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.all(12),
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
                            'https://images.unsplash.com/photo-1632633173522-47456de71b76?w=200&h=200&fit=crop',
                            width: 64, height: 64, fit: BoxFit.cover,
                            errorBuilder: (c, e, s) => Container(width: 64, height: 64, color: AppColors.background),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Blue iPhone 13 Pro', style: AppTextStyles.labelLarge),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.location_on, size: 12, color: AppColors.textSecondary),
                                  const SizedBox(width: 2),
                                  Text('Kimironko Market, Kigali', style: AppTextStyles.caption),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.card_giftcard, size: 12, color: AppColors.primary),
                                  const SizedBox(width: 4),
                                  Text('RWF 25,000 Reward', style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),

          // Submit button
          Padding(
            padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md + MediaQuery.of(context).padding.bottom),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.popUntil(context, (r) => r.isFirst);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Lost report submitted successfully!'), backgroundColor: AppColors.foundTeal),
                  );
                },
                child: const Text('Submit Lost Report'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactOption(int value, String title, String subtitle) {
    final selected = _contactPref == value;
    return GestureDetector(
      onTap: () => setState(() => _contactPref = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: selected ? 1.5 : 1),
          borderRadius: AppRadius.inputRadius,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.labelMedium),
                  Text(subtitle, style: AppTextStyles.caption),
                ],
              ),
            ),
            Container(
              width: 22, height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: 2),
              ),
              child: selected ? Center(child: Container(width: 12, height: 12, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle))) : null,
            ),
          ],
        ),
      ),
    );
  }
}
