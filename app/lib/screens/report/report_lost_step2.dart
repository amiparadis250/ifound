import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import '../../widgets/location_input.dart';
import 'report_lost_step3.dart';

class ReportLostStep2 extends StatefulWidget {
  final List<File> photos;
  final String name;
  final String description;
  final String category;

  const ReportLostStep2({
    super.key,
    required this.photos,
    required this.name,
    required this.description,
    required this.category,
  });

  @override
  State<ReportLostStep2> createState() => _ReportLostStep2State();
}

class _ReportLostStep2State extends State<ReportLostStep2> {
  final _locationController = TextEditingController();
  double _lat = -1.9403;
  double _lng = 29.8739;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  void _next() {
    if (_locationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter the location')));
      return;
    }

    Navigator.push(context, MaterialPageRoute(
      builder: (_) => ReportLostStep3(
        photos: widget.photos,
        name: widget.name,
        description: widget.description,
        category: widget.category,
        locationName: _locationController.text.trim(),
        latitude: _lat,
        longitude: _lng,
        lostDate: _selectedDate.toIso8601String().split('T')[0],
        lostTime: '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
      ),
    ));
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: Text('Report Lost Item', style: AppTextStyles.h3.copyWith(color: AppColors.primary)),
        centerTitle: true,
        actions: [Padding(padding: const EdgeInsets.only(right: 16), child: Center(child: Text('Step 2 of 3', style: AppTextStyles.caption)))],
      ),
      body: Column(
        children: [
          Container(height: 3, color: AppColors.background, child: FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: 0.66, child: Container(color: AppColors.primary))),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Where & When?', style: AppTextStyles.displayMedium),
                  const SizedBox(height: 4),
                  Text('Help us narrow down the search area.', style: AppTextStyles.bodySmall),
                  const SizedBox(height: AppSpacing.lg),

                  // Location
                  Text('Where did you lose it?', style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  LocationInput(
                    controller: _locationController,
                    hintText: 'e.g. Kimironko Market, near Gate 2',
                    onSelected: (result) {
                      _lat = result.latitude;
                      _lng = result.longitude;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Date
                  Text('When was it lost?', style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  GestureDetector(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2023),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) setState(() => _selectedDate = picked);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: AppRadius.inputRadius),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 20, color: AppColors.primary),
                          const SizedBox(width: 10),
                          Text('${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}', style: AppTextStyles.bodyMedium),
                          const Spacer(),
                          const Icon(Icons.chevron_right, size: 20, color: AppColors.textSecondary),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Time
                  Text('Approximate Time', style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  GestureDetector(
                    onTap: () async {
                      final picked = await showTimePicker(context: context, initialTime: _selectedTime);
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
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),

          // Bottom
          Container(
            padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm + MediaQuery.of(context).padding.bottom),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border, width: 0.5))),
            child: Row(
              children: [
                SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Back'),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: _next,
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
