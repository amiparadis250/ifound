import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import '../../core/services/item_service.dart';
import '../../core/services/location_service.dart';

class ReportLostStep3 extends StatefulWidget {
  final List<File> photos;
  final String name;
  final String description;
  final String category;
  final String locationName;
  final double latitude;
  final double longitude;
  final String lostDate;
  final String lostTime;

  const ReportLostStep3({
    super.key,
    required this.photos,
    required this.name,
    required this.description,
    required this.category,
    required this.locationName,
    required this.latitude,
    required this.longitude,
    required this.lostDate,
    required this.lostTime,
  });

  @override
  State<ReportLostStep3> createState() => _ReportLostStep3State();
}

class _ReportLostStep3State extends State<ReportLostStep3> {
  bool _offerReward = false;
  final _rewardController = TextEditingController();
  String _contactPref = 'IN_APP';
  bool _loading = false;

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      // Get real GPS coordinates
      double lat = widget.latitude;
      double lng = widget.longitude;
      final position = await LocationService.getCurrentLocation();
      if (position != null && lat == -1.9403) {
        lat = position.latitude;
        lng = position.longitude;
      }

      final response = await ItemService.createItem(
        type: 'LOST',
        name: widget.name,
        description: widget.description,
        category: widget.category,
        latitude: lat,
        longitude: lng,
        locationName: widget.locationName,
        reward: _offerReward && _rewardController.text.isNotEmpty ? int.tryParse(_rewardController.text) : null,
        contactPref: _contactPref,
        lostDate: widget.lostDate,
        lostTime: widget.lostTime,
        photos: widget.photos.isNotEmpty ? widget.photos : null,
      );

      if (!mounted) return;
      if (response['status'] == 'success') {
        // Pop all report screens back to home
        Navigator.popUntil(context, (route) => route.isFirst);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lost item reported! We\'ll notify you of matches.'), backgroundColor: AppColors.foundTeal),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['data']?['validation'] ?? response['message'] ?? 'Failed to report')),
        );
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Network error. Please try again.')));
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _rewardController.dispose();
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
        actions: [
          IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.popUntil(context, (r) => r.isFirst)),
        ],
      ),
      body: Column(
        children: [
          Container(height: 3, color: AppColors.background, child: FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: 1.0, child: Container(color: AppColors.primary))),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Final Details', style: AppTextStyles.displayMedium),
                  const SizedBox(height: 4),
                  Text('Add reward and review your report.', style: AppTextStyles.bodySmall),
                  const SizedBox(height: AppSpacing.lg),

                  // Reward
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: AppRadius.inputRadius),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.card_giftcard, size: 20, color: AppColors.matchedYellow),
                            const SizedBox(width: 8),
                            Text('Offer a reward?', style: AppTextStyles.labelMedium),
                            const Spacer(),
                            Switch(value: _offerReward, onChanged: (v) => setState(() => _offerReward = v), activeColor: AppColors.primary),
                          ],
                        ),
                        if (_offerReward) ...[
                          const SizedBox(height: AppSpacing.sm),
                          TextField(
                            controller: _rewardController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(hintText: 'Amount in RWF', prefixText: 'RWF '),
                          ),
                          const SizedBox(height: 6),
                          Text('Rewards encourage faster returns in Kigali.', style: AppTextStyles.caption),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Contact preference
                  Text('Contact Preference', style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  _contactOption('IN_APP', 'In-app message only', 'Keep your number private'),
                  const SizedBox(height: 8),
                  _contactOption('PHONE', 'Show phone number', 'Direct calls for faster recovery'),
                  const SizedBox(height: AppSpacing.xl),

                  // Preview
                  Text('Preview', style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.background, borderRadius: AppRadius.cardRadius),
                    child: Row(
                      children: [
                        if (widget.photos.isNotEmpty)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(widget.photos[0], width: 60, height: 60, fit: BoxFit.cover),
                          )
                        else
                          Container(width: 60, height: 60, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.image)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(widget.name, style: AppTextStyles.labelMedium),
                              const SizedBox(height: 4),
                              Row(children: [
                                const Icon(Icons.location_on, size: 12, color: AppColors.textSecondary),
                                const SizedBox(width: 2),
                                Expanded(child: Text(widget.locationName, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis)),
                              ]),
                              if (_offerReward && _rewardController.text.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text('Reward: ${_rewardController.text} RWF', style: AppTextStyles.caption.copyWith(color: AppColors.matchedYellow)),
                              ],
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

          // Submit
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
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      child: _loading
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white))
                          : const Text('Submit Lost Report'),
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

  Widget _contactOption(String value, String title, String subtitle) {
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
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: AppTextStyles.labelMedium),
              Text(subtitle, style: AppTextStyles.caption),
            ])),
            Container(
              width: 22, height: 22,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: 2)),
              child: selected ? Center(child: Container(width: 12, height: 12, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle))) : null,
            ),
          ],
        ),
      ),
    );
  }
}
