import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import 'report_lost_step2.dart';

class ReportLostStep1 extends StatefulWidget {
  const ReportLostStep1({super.key});

  @override
  State<ReportLostStep1> createState() => _ReportLostStep1State();
}

class _ReportLostStep1State extends State<ReportLostStep1> {
  int _selectedCategory = 0;
  final _categories = ['Electronics', 'Personal Items', 'Documents', 'Keys', 'Others'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
        title: Text('iFound', style: AppTextStyles.h3.copyWith(color: AppColors.primary)),
        centerTitle: true,
        actions: [Padding(padding: const EdgeInsets.only(right: 16), child: Center(child: Text('Step 1 of 3', style: AppTextStyles.caption)))],
      ),
      body: Column(
        children: [
          // Progress bar
          Container(height: 3, color: AppColors.background, child: FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: 0.33, child: Container(color: AppColors.primary))),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.sm),
                  Text('Report Lost Item', style: AppTextStyles.displayMedium),
                  const SizedBox(height: 4),
                  Text('Help return this item to its owner by providing clear details.', style: AppTextStyles.bodySmall),
                  const SizedBox(height: AppSpacing.lg),

                  // Photos
                  Text('Photos ', style: AppTextStyles.labelLarge, ),
                  Text('(Required)', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
                  const SizedBox(height: AppSpacing.sm),
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      height: 140,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.primary, style: BorderStyle.solid),
                        borderRadius: AppRadius.cardRadius,
                        color: AppColors.primaryLight.withValues(alpha: 0.3),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.camera_alt_outlined, size: 32, color: AppColors.textSecondary),
                          const SizedBox(height: 8),
                          Text('Tap to upload photos', style: AppTextStyles.bodySmall),
                          Text('JPEG, PNG UP TO 10MB', style: AppTextStyles.caption.copyWith(fontSize: 10)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Item Name
                  Text('Item Name', style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    decoration: InputDecoration(hintText: 'e.g. Brown Leather Wallet', hintStyle: AppTextStyles.bodySmall),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Category
                  Text('Category', style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_categories.length, (i) {
                      final selected = _selectedCategory == i;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: selected ? AppColors.primary : AppColors.white,
                            borderRadius: AppRadius.chipRadius,
                            border: Border.all(color: selected ? AppColors.primary : AppColors.border),
                          ),
                          child: Text(_categories[i], style: AppTextStyles.labelMedium.copyWith(color: selected ? AppColors.white : AppColors.textPrimary)),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Description
                  Text('Description', style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    maxLines: 3,
                    decoration: InputDecoration(hintText: 'Describe unique features, markings, or contents...', hintStyle: AppTextStyles.bodySmall),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  Text('Where is the item now?', style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'e.g. With me at home, at the office...',
                      hintStyle: AppTextStyles.bodySmall,
                      prefixIcon: const Icon(Icons.location_on_outlined, size: 20),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),

          // Bottom bar
          Container(
            padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm + MediaQuery.of(context).padding.bottom),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border, width: 0.5))),
            child: Row(
              children: [
                Text('Step 1 of 2', style: AppTextStyles.caption),
                const SizedBox(width: 4),
                Text('Details & Photos', style: AppTextStyles.caption),
                const Spacer(),
                SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportLostStep2())),
                    style: ElevatedButton.styleFrom(minimumSize: const Size(120, 44)),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [Text('Next'), SizedBox(width: 4), Icon(Icons.arrow_forward, size: 16)]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
