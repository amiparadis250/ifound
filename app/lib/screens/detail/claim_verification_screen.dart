import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import '../../core/services/claim_service.dart';
import '../../widgets/location_input.dart';

class ClaimVerificationScreen extends StatefulWidget {
  final String itemId;
  final String itemName;
  const ClaimVerificationScreen({super.key, required this.itemId, required this.itemName});

  @override
  State<ClaimVerificationScreen> createState() => _ClaimVerificationScreenState();
}

class _ClaimVerificationScreenState extends State<ClaimVerificationScreen> {
  final _detailController = TextEditingController();
  final _locationController = TextEditingController();
  bool _rewardConfirmed = false;
  bool _loading = false;

  @override
  void dispose() {
    _detailController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_detailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please describe a hidden detail')));
      return;
    }

    setState(() => _loading = true);
    try {
      final response = await ClaimService.createClaim(
        itemId: widget.itemId,
        hiddenDetail: _detailController.text.trim(),
        lastLocation: _locationController.text.trim().isNotEmpty ? _locationController.text.trim() : null,
        rewardConfirmed: _rewardConfirmed,
      );

      if (!mounted) return;
      if (response['status'] == 'success') {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Claim submitted successfully!'), backgroundColor: AppColors.foundTeal),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['data']?['itemId'] ?? response['message'] ?? 'Failed')),
        );
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Network error')));
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: Text('Verify Ownership', style: AppTextStyles.h3),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Item info
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.background, borderRadius: AppRadius.cardRadius),
                    child: Row(
                      children: [
                        const Icon(Icons.inventory_2, color: AppColors.primary),
                        const SizedBox(width: 10),
                        Expanded(child: Text(widget.itemName, style: AppTextStyles.labelMedium)),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  Text('Describe a hidden detail', style: AppTextStyles.labelLarge),
                  const SizedBox(height: 4),
                  Text('Something not visible in photos (contents, serial number, scratches)', style: AppTextStyles.bodySmall),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _detailController,
                    maxLines: 4,
                    decoration: const InputDecoration(hintText: 'e.g. There is a coffee stain inside the cash pocket...'),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  Text('Last location remembered', style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  LocationInput(
                    controller: _locationController,
                    hintText: 'Where did you last have it?',
                    onSelected: (result) {
                      _locationController.text = result.name;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Reward confirmation
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: AppRadius.inputRadius),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Confirm reward for finder', style: AppTextStyles.labelMedium),
                              Text('Encourages honesty and gratitude', style: AppTextStyles.caption),
                            ],
                          ),
                        ),
                        Switch(
                          value: _rewardConfirmed,
                          onChanged: (v) => setState(() => _rewardConfirmed = v),
                          activeColor: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Privacy notice
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: AppRadius.cardRadius),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.shield_outlined, size: 20, color: AppColors.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Your answers are only shared with the finder to verify your identity.',
                            style: AppTextStyles.caption,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm + MediaQuery.of(context).padding.bottom),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white))
                    : const Text('Submit Claim'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
