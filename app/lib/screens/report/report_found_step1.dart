import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import '../../core/services/item_service.dart';
import '../../widgets/location_input.dart';

class ReportFoundStep1 extends StatefulWidget {
  const ReportFoundStep1({super.key});

  @override
  State<ReportFoundStep1> createState() => _ReportFoundStep1State();
}

class _ReportFoundStep1State extends State<ReportFoundStep1> {
  int _selectedCategory = 0;
  final _categories = ['ELECTRONICS', 'PERSONAL_ITEMS', 'DOCUMENTS', 'KEYS', 'OTHERS'];
  final _categoryLabels = ['Electronics', 'Personal Items', 'Documents', 'Keys', 'Others'];
  final List<File> _selectedImages = [];
  final _picker = ImagePicker();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _locationController = TextEditingController();
  double _lat = -1.9403;
  double _lng = 29.8739;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _retrieveLostImage();
  }

  Future<void> _retrieveLostImage() async {
    final LostDataResponse response = await _picker.retrieveLostData();
    if (response.isEmpty || response.file == null) return;
    if (mounted) {
      setState(() => _selectedImages.add(File(response.file!.path)));
    }
  }

  Future<void> _pickImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null || !mounted) return;

    try {
      final image = await _picker.pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 1024,
        maxHeight: 1024,
        preferredCameraDevice: CameraDevice.rear,
        requestFullMetadata: false,
      );
      if (image != null && mounted) {
        final file = File(image.path);
        if (await file.exists()) {
          setState(() => _selectedImages.add(file));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to capture image: $e')),
        );
      }
    }
  }

  Future<void> _submit() async {
    if (_nameController.text.trim().isEmpty || _descController.text.trim().isEmpty || _locationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all required fields')));
      return;
    }

    setState(() => _loading = true);
    try {
      final response = await ItemService.createItem(
        type: 'FOUND',
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        category: _categories[_selectedCategory],
        latitude: _lat,
        longitude: _lng,
        locationName: _locationController.text.trim(),
        photos: _selectedImages.isNotEmpty ? _selectedImages : null,
      );

      if (!mounted) return;
      if (response['status'] == 'success') {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Found item reported successfully!'), backgroundColor: AppColors.foundTeal),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response['data']?['validation'] ?? 'Failed to report')));
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Network error')));
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
        title: Text('Report Found Item', style: AppTextStyles.h3.copyWith(color: AppColors.primary)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Photos
                  Text('Photos', style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  GestureDetector(
                    onTap: _pickImage,
                    child: _selectedImages.isEmpty
                        ? Container(
                            height: 120, width: double.infinity,
                            decoration: BoxDecoration(border: Border.all(color: AppColors.primary), borderRadius: AppRadius.cardRadius, color: AppColors.primaryLight.withValues(alpha: 0.3)),
                            child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.camera_alt_outlined, size: 32, color: AppColors.textSecondary), SizedBox(height: 8), Text('Tap to upload photos')]),
                          )
                        : SizedBox(
                            height: 120,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                ..._selectedImages.map((file) => Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: Stack(children: [
                                    ClipRRect(borderRadius: AppRadius.cardRadius, child: Image.file(file, height: 120, width: 100, fit: BoxFit.cover)),
                                    Positioned(top: 4, right: 4, child: GestureDetector(onTap: () => setState(() => _selectedImages.remove(file)), child: Container(padding: const EdgeInsets.all(4), decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle), child: const Icon(Icons.close, size: 12, color: Colors.white)))),
                                  ]),
                                )),
                                GestureDetector(onTap: _pickImage, child: Container(width: 100, height: 120, decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: AppRadius.cardRadius), child: const Icon(Icons.add_a_photo, color: AppColors.textSecondary))),
                              ],
                            ),
                          ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  Text('Item Name', style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(controller: _nameController, decoration: const InputDecoration(hintText: 'e.g. Brown Leather Wallet')),
                  const SizedBox(height: AppSpacing.lg),

                  Text('Category', style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: List.generate(_categories.length, (i) {
                      final selected = _selectedCategory == i;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(color: selected ? AppColors.primary : AppColors.white, borderRadius: AppRadius.chipRadius, border: Border.all(color: selected ? AppColors.primary : AppColors.border)),
                          child: Text(_categoryLabels[i], style: AppTextStyles.labelMedium.copyWith(color: selected ? AppColors.white : AppColors.textPrimary)),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  Text('Description', style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(controller: _descController, maxLines: 3, decoration: const InputDecoration(hintText: 'Describe unique features...')),
                  const SizedBox(height: AppSpacing.lg),

                  Text('Where is the item now?', style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  LocationInput(
                    controller: _locationController,
                    hintText: 'e.g. Kimironko Market, Kigali',
                    onSelected: (result) {
                      _lat = result.latitude;
                      _lng = result.longitude;
                    },
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),

          Container(
            padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm + MediaQuery.of(context).padding.bottom),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border, width: 0.5))),
            child: SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white)) : const Text('Submit Found Report'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
