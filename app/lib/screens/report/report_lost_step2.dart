import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import 'report_lost_step3.dart';

class ReportLostStep2 extends StatefulWidget {
  const ReportLostStep2({super.key});

  @override
  State<ReportLostStep2> createState() => _ReportLostStep2State();
}

class _ReportLostStep2State extends State<ReportLostStep2> {
  int _selectedNeighborhood = 1; // Nyabugogo selected
  final _neighborhoods = ['Remera', 'Nyabugogo', 'Kicukiro', 'Gisozi', 'Downtown', 'Kanombe'];
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 14, minute: 30);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
        title: Text('Report Lost Item', style: AppTextStyles.h3.copyWith(color: AppColors.primary)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Progress bar
          Container(height: 3, color: AppColors.background, child: FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: 0.66, child: Container(color: AppColors.primary))),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.sm),
                  Text('Where did you lose it?', style: AppTextStyles.displayMedium),
                  const SizedBox(height: 4),
                  Text('Specify the location and time to help our community find your item faster.', style: AppTextStyles.bodySmall),
                  const SizedBox(height: AppSpacing.lg),

                  // Neighborhoods
                  Text('KIGALI NEIGHBORHOODS', style: AppTextStyles.labelSmall.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_neighborhoods.length, (i) {
                      final selected = _selectedNeighborhood == i;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedNeighborhood = i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          decoration: BoxDecoration(
                            color: selected ? AppColors.primary : AppColors.white,
                            borderRadius: AppRadius.chipRadius,
                            border: Border.all(color: selected ? AppColors.primary : AppColors.border),
                          ),
                          child: Text(_neighborhoods[i], style: AppTextStyles.labelMedium.copyWith(color: selected ? AppColors.white : AppColors.textPrimary)),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Specific location
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'More specific location (e.g. Amahoro Stadium Gate 4)',
                      hintStyle: AppTextStyles.bodySmall,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Calendar - tap to pick date
                  GestureDetector(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2023),
                        lastDate: DateTime.now(),
                        builder: (context, child) => Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.light(primary: AppColors.primary),
                          ),
                          child: child!,
                        ),
                      );
                      if (picked != null) setState(() => _selectedDate = picked);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: AppRadius.cardRadius),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 20, color: AppColors.primary),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('When was it lost?', style: AppTextStyles.labelMedium),
                              const SizedBox(height: 2),
                              Text(
                                '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                                style: AppTextStyles.bodyMedium,
                              ),
                            ],
                          ),
                          const Spacer(),
                          const Icon(Icons.chevron_right, size: 20, color: AppColors.textSecondary),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Time picker
                  Text('Approximate Time', style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  GestureDetector(
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _selectedTime,
                        builder: (context, child) => Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.light(primary: AppColors.primary),
                          ),
                          child: child!,
                        ),
                      );
                      if (picked != null) setState(() => _selectedTime = picked);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: AppRadius.inputRadius),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time, size: 20, color: AppColors.primary),
                          const SizedBox(width: 10),
                          Text(_selectedTime.format(context), style: AppTextStyles.bodyMedium),
                          const Spacer(),
                          const Icon(Icons.chevron_right, size: 20, color: AppColors.textSecondary),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Map preview
                  ClipRRect(
                    borderRadius: AppRadius.cardRadius,
                    child: Image.network(
                      'https://images.unsplash.com/photo-1569336415962-a4bd9f69cd83?w=400&h=200&fit=crop',
                      height: 120,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => Container(height: 120, color: AppColors.background, child: const Icon(Icons.map, size: 40, color: AppColors.textSecondary)),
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
                SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(minimumSize: const Size(90, 44)),
                    child: const Text('Back'),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportLostStep3())),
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
