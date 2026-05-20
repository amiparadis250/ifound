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
  List<dynamic> _items = [];
  int _selectedIndex = -1;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    try {
      final response = await ItemService.getItems(limit: 200);
      if (response['status'] == 'success') {
        setState(() => _items = response['data']['items'] ?? []);
        _addMarkers();
      }
    } catch (_) {}
  }

  void _onMapCreated(MapboxMap mapboxMap) {
    _mapboxMap = mapboxMap;
    _addMarkers();
  }

  Future<void> _addMarkers() async {
    if (_mapboxMap == null || _items.isEmpty) return;

    final circleMgr = await _mapboxMap!.annotations.createCircleAnnotationManager();
    for (final item in _items) {
      final lat = (item['latitude'] as num?)?.toDouble();
      final lng = (item['longitude'] as num?)?.toDouble();
      if (lat == null || lng == null) continue;

      final isLost = item['type'] == 'LOST';
      await circleMgr.create(CircleAnnotationOptions(
        geometry: Point(coordinates: Position(lng, lat)),
        circleRadius: 10,
        circleColor: isLost ? 0xFFE53935 : 0xFF26A69A,
        circleStrokeWidth: 3,
        circleStrokeColor: 0xFFFFFFFF,
      ));
    }

    // Fit camera to show all items
    if (_items.length > 1) {
      double minLat = 90, maxLat = -90, minLng = 180, maxLng = -180;
      for (final item in _items) {
        final lat = (item['latitude'] as num?)?.toDouble();
        final lng = (item['longitude'] as num?)?.toDouble();
        if (lat == null || lng == null) continue;
        if (lat < minLat) minLat = lat;
        if (lat > maxLat) maxLat = lat;
        if (lng < minLng) minLng = lng;
        if (lng > maxLng) maxLng = lng;
      }
      await _mapboxMap!.flyTo(
        CameraOptions(
          center: Point(coordinates: Position(
            (minLng + maxLng) / 2,
            (minLat + maxLat) / 2,
          )),
          zoom: _calculateZoom(minLat, maxLat, minLng, maxLng),
        ),
        MapAnimationOptions(duration: 1000),
      );
    }
  }

  double _calculateZoom(double minLat, double maxLat, double minLng, double maxLng) {
    final latDiff = maxLat - minLat;
    final lngDiff = maxLng - minLng;
    final maxDiff = latDiff > lngDiff ? latDiff : lngDiff;
    if (maxDiff > 5) return 6;
    if (maxDiff > 2) return 7;
    if (maxDiff > 1) return 8;
    if (maxDiff > 0.5) return 9;
    if (maxDiff > 0.2) return 10;
    if (maxDiff > 0.1) return 11;
    if (maxDiff > 0.05) return 12;
    return 13;
  }

  @override
  Widget build(BuildContext context) {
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
              Text('${_items.length} items', style: AppTextStyles.caption),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Map
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              MapWidget(
                key: const ValueKey('mapWidget'),
                styleUri: MapboxStyles.STANDARD,
                viewport: CameraViewportState(
                  center: Point(coordinates: Position(29.8739, -1.9403)),
                  zoom: 8.0,
                ),
                onMapCreated: _onMapCreated,
              ),

              // Legend
              Positioned(
                top: 12, right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: AppColors.white, borderRadius: AppRadius.chipRadius, boxShadow: const [AppShadows.card]),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        Container(width: 10, height: 10, decoration: const BoxDecoration(color: Color(0xFFE53935), shape: BoxShape.circle)),
                        const SizedBox(width: 4),
                        Text('Lost', style: AppTextStyles.caption.copyWith(fontSize: 10)),
                      ]),
                      const SizedBox(height: 4),
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        Container(width: 10, height: 10, decoration: const BoxDecoration(color: Color(0xFF26A69A), shape: BoxShape.circle)),
                        const SizedBox(width: 4),
                        Text('Found', style: AppTextStyles.caption.copyWith(fontSize: 10)),
                      ]),
                    ],
                  ),
                ),
              ),

              // Bottom items carousel
              if (_items.isNotEmpty)
                Positioned(
                  bottom: 0, left: 0, right: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, -2))],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Center(child: Container(margin: const EdgeInsets.only(top: 8), width: 36, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 10, AppSpacing.md, 0),
                          child: Row(
                            children: [
                              Text('All Items', style: AppTextStyles.h3),
                              const Spacer(),
                              Text('${_items.length} total', style: AppTextStyles.caption),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 85,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                            itemCount: _items.length,
                            itemBuilder: (context, index) {
                              final item = _items[index];
                              final isLost = item['type'] == 'LOST';
                              final selected = _selectedIndex == index;
                              return GestureDetector(
                                onTap: () {
                                  setState(() => _selectedIndex = index);
                                  final lat = (item['latitude'] as num?)?.toDouble();
                                  final lng = (item['longitude'] as num?)?.toDouble();
                                  if (lat != null && lng != null && _mapboxMap != null) {
                                    _mapboxMap!.flyTo(
                                      CameraOptions(center: Point(coordinates: Position(lng, lat)), zoom: 15),
                                      MapAnimationOptions(duration: 500),
                                    );
                                  }
                                },
                                onDoubleTap: () => Navigator.pushNamed(context, '/item-detail', arguments: item['id']),
                                child: Container(
                                  width: 200,
                                  margin: const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: AppRadius.cardRadius,
                                    border: Border.all(color: selected ? (isLost ? AppColors.primary : AppColors.foundTeal) : AppColors.border, width: selected ? 2 : 1),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(color: isLost ? AppColors.primary : AppColors.foundTeal, borderRadius: AppRadius.chipRadius),
                                            child: Text(item['type'] ?? '', style: AppTextStyles.chipText.copyWith(color: AppColors.white, fontSize: 9)),
                                          ),
                                          const Spacer(),
                                          GestureDetector(
                                            onTap: () => Navigator.pushNamed(context, '/item-detail', arguments: item['id']),
                                            child: Text('View ›', style: AppTextStyles.caption.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600)),
                                          ),
                                        ],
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
                        SizedBox(height: 8 + MediaQuery.of(context).padding.bottom),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
