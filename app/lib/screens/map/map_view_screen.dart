import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/services/item_service.dart';

class MapViewScreen extends StatefulWidget {
  const MapViewScreen({super.key});

  @override
  State<MapViewScreen> createState() => _MapViewScreenState();
}

class _MapViewScreenState extends State<MapViewScreen> {
  MapboxMap? _mapboxMap;
  List<dynamic> _nearbyItems = [];

  @override
  void initState() {
    super.initState();
    _loadNearbyItems();
  }

  Future<void> _loadNearbyItems() async {
    try {
      // Default to Kigali center
      final response = await ItemService.getNearby(-1.9403, 29.8739, radius: 10);
      if (response['status'] == 'success') {
        setState(() => _nearbyItems = response['data'] ?? []);
        _addMarkers();
      }
    } catch (_) {}
  }

  void _onMapCreated(MapboxMap mapboxMap) {
    _mapboxMap = mapboxMap;
    _addMarkers();
  }

  Future<void> _addMarkers() async {
    if (_mapboxMap == null || _nearbyItems.isEmpty) return;

    final circleManager = await _mapboxMap!.annotations.createCircleAnnotationManager();

    for (final item in _nearbyItems) {
      final lat = (item['latitude'] as num?)?.toDouble();
      final lng = (item['longitude'] as num?)?.toDouble();
      if (lat == null || lng == null) continue;

      final isLost = item['type'] == 'LOST';

      await circleManager.create(
        CircleAnnotationOptions(
          geometry: Point(coordinates: Position(lng, lat)),
          circleRadius: 10,
          circleColor: isLost ? 0xFFE53935 : 0xFF26A69A,
          circleStrokeWidth: 2,
          circleStrokeColor: 0xFFFFFFFF,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
              child: Row(
                children: [
                  Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(7)),
                    child: const Icon(Icons.map, color: AppColors.white, size: 14),
                  ),
                  const SizedBox(width: 6),
                  Text('iFound', style: AppTextStyles.h3.copyWith(color: AppColors.primary)),
                  const Spacer(),
                  Text('${_nearbyItems.length} items nearby', style: AppTextStyles.caption),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Map
            Expanded(
              child: ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    MapWidget(
                      key: const ValueKey('mapWidget'),
                      styleUri: MapboxStyles.STANDARD,
                      viewport: CameraViewportState(
                        center: Point(coordinates: Position(29.8739, -1.9403)),
                        zoom: 13.0,
                      ),
                      onMapCreated: _onMapCreated,
                    ),

                    // Legend
                    Positioned(
                      bottom: _nearbyItems.isEmpty ? 20 : 130,
                      left: 0, right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(color: AppColors.white, borderRadius: AppRadius.chipRadius, boxShadow: const [AppShadows.card]),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
                              const SizedBox(width: 4),
                              Text('Lost', style: AppTextStyles.caption.copyWith(fontSize: 10)),
                              const SizedBox(width: 12),
                              Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.foundTeal, shape: BoxShape.circle)),
                              const SizedBox(width: 4),
                              Text('Found', style: AppTextStyles.caption.copyWith(fontSize: 10)),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Bottom panel
                    if (_nearbyItems.isNotEmpty)
                      Positioned(
                        bottom: 0, left: 0, right: 0,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, -2))],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Center(child: Container(margin: const EdgeInsets.only(top: 10), width: 36, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(AppSpacing.md, 12, AppSpacing.md, 0),
                                child: Row(
                                  children: [
                                    Text('Nearby Items', style: AppTextStyles.h3),
                                    const Spacer(),
                                    Text('${_nearbyItems.length} found', style: AppTextStyles.caption),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 90,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                                  itemCount: _nearbyItems.length > 5 ? 5 : _nearbyItems.length,
                                  itemBuilder: (context, index) {
                                    final item = _nearbyItems[index];
                                    return GestureDetector(
                                      onTap: () => Navigator.pushNamed(context, '/item-detail', arguments: item['id']),
                                      child: Container(
                                        width: 200,
                                        margin: const EdgeInsets.only(right: 10),
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(color: AppColors.white, borderRadius: AppRadius.cardRadius, border: Border.all(color: AppColors.border)),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: item['type'] == 'LOST' ? AppColors.primary : AppColors.foundTeal,
                                                borderRadius: AppRadius.chipRadius,
                                              ),
                                              child: Text(item['type'] ?? '', style: AppTextStyles.chipText.copyWith(color: AppColors.white, fontSize: 9)),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(item['name'] ?? '', style: AppTextStyles.labelSmall.copyWith(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                                            const SizedBox(height: 4),
                                            Row(children: [
                                              const Icon(Icons.location_on, size: 10, color: AppColors.textSecondary),
                                              const SizedBox(width: 2),
                                              Expanded(child: Text(item['locationName'] ?? '', style: AppTextStyles.caption.copyWith(fontSize: 9), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                            ]),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
