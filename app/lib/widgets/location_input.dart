import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_spacing.dart';

class LocationResult {
  final String name;
  final double latitude;
  final double longitude;

  LocationResult({required this.name, required this.latitude, required this.longitude});
}

class LocationInput extends StatefulWidget {
  final Function(LocationResult) onSelected;
  final String? hintText;
  final TextEditingController? controller;

  const LocationInput({super.key, required this.onSelected, this.hintText, this.controller});

  @override
  State<LocationInput> createState() => _LocationInputState();
}

class _LocationInputState extends State<LocationInput> {
  late TextEditingController _controller;
  List<_Suggestion> _suggestions = [];
  bool _showSuggestions = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.length < 2) {
      setState(() { _suggestions = []; _showSuggestions = false; });
      return;
    }

    // Use Nominatim (OpenStreetMap) for POI + general locations in Rwanda
    final url = 'https://nominatim.openstreetmap.org/search'
        '?q=${Uri.encodeComponent(query)}, Rwanda'
        '&format=json'
        '&limit=8'
        '&addressdetails=1'
        '&viewbox=28.8,-2.9,30.9,-1.0'
        '&bounded=1';

    try {
      final response = await http.get(Uri.parse(url), headers: {'User-Agent': 'iFound-App'});
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        setState(() {
          _suggestions = data.map((f) {
            final type = f['type']?.toString() ?? 'place';
            final displayParts = (f['display_name'] ?? '').toString().split(',');
            final shortName = displayParts.length > 2
                ? '${displayParts[0].trim()}, ${displayParts[1].trim()}'
                : displayParts[0].trim();
            return _Suggestion(
              name: shortName,
              fullName: f['display_name'] ?? '',
              latitude: double.tryParse(f['lat']?.toString() ?? '') ?? 0,
              longitude: double.tryParse(f['lon']?.toString() ?? '') ?? 0,
              type: type,
            );
          }).toList();
          _showSuggestions = _suggestions.isNotEmpty;
        });
      }
    } catch (_) {}
  }

  IconData _iconForType(String type) {
    if (type.contains('university') || type.contains('school') || type.contains('college')) return Icons.school;
    if (type.contains('hospital') || type.contains('clinic') || type.contains('pharmacy')) return Icons.local_hospital;
    if (type.contains('market') || type.contains('shop') || type.contains('supermarket') || type.contains('mall')) return Icons.store;
    if (type.contains('restaurant') || type.contains('cafe') || type.contains('fast_food')) return Icons.restaurant;
    if (type.contains('bank') || type.contains('atm')) return Icons.account_balance;
    if (type.contains('hotel') || type.contains('guest_house')) return Icons.hotel;
    if (type.contains('church') || type.contains('mosque') || type.contains('place_of_worship')) return Icons.church;
    if (type.contains('bus') || type.contains('station') || type.contains('taxi')) return Icons.directions_bus;
    if (type.contains('residential') || type.contains('house')) return Icons.home;
    if (type.contains('administrative') || type.contains('suburb') || type.contains('city')) return Icons.location_city;
    return Icons.location_on;
  }

  void _openMapPicker() async {
    final result = await Navigator.push<LocationResult>(
      context,
      MaterialPageRoute(builder: (_) => const _MapPickerScreen()),
    );
    if (result != null && mounted) {
      _controller.text = result.name;
      setState(() => _showSuggestions = false);
      widget.onSelected(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: widget.hintText ?? 'Search location, business, institution...',
            prefixIcon: const Icon(Icons.search, size: 20),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_controller.text.isNotEmpty)
                  GestureDetector(
                    onTap: () { _controller.clear(); setState(() { _suggestions = []; _showSuggestions = false; }); },
                    child: const Icon(Icons.close, size: 18),
                  ),
                GestureDetector(
                  onTap: _openMapPicker,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Icon(Icons.map_outlined, size: 20, color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
          onChanged: (value) {
            _debounce?.cancel();
            _debounce = Timer(const Duration(milliseconds: 300), () => _search(value));
          },
        ),

        if (_showSuggestions)
          Container(
            margin: const EdgeInsets.only(top: 4),
            constraints: const BoxConstraints(maxHeight: 280),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: AppRadius.cardRadius,
              border: Border.all(color: AppColors.border),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 4))],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: _suggestions.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final s = _suggestions[index];
                return ListTile(
                  dense: true,
                  leading: Icon(_iconForType(s.type), size: 20, color: AppColors.primary),
                  title: Text(s.name, style: AppTextStyles.labelMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(s.fullName, style: AppTextStyles.caption.copyWith(fontSize: 10), maxLines: 1, overflow: TextOverflow.ellipsis),
                  onTap: () {
                    _controller.text = s.fullName;
                    setState(() => _showSuggestions = false);
                    widget.onSelected(LocationResult(name: s.fullName, latitude: s.latitude, longitude: s.longitude));
                  },
                );
              },
            ),
          ),
      ],
    );
  }
}

class _Suggestion {
  final String name;
  final String fullName;
  final double latitude;
  final double longitude;
  final String type;

  _Suggestion({required this.name, required this.fullName, required this.latitude, required this.longitude, required this.type});
}

// Full-screen map picker
class _MapPickerScreen extends StatefulWidget {
  const _MapPickerScreen();

  @override
  State<_MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<_MapPickerScreen> {
  MapboxMap? _mapboxMap;
  String _address = 'Move the map to select location';
  double _lat = -1.9403;
  double _lng = 29.8739;
  bool _loading = false;

  void _onMapCreated(MapboxMap map) {
    _mapboxMap = map;
  }

  Future<void> _onMapIdle() async {
    if (_mapboxMap == null) return;
    final camera = await _mapboxMap!.getCameraState();
    final center = camera.center;
    if (center == null) return;

    final coords = center.coordinates;
    _lat = coords.lat.toDouble();
    _lng = coords.lng.toDouble();

    setState(() => _loading = true);

    // Reverse geocode using Nominatim
    final url = 'https://nominatim.openstreetmap.org/reverse'
        '?lat=$_lat&lon=$_lng&format=json&addressdetails=1';

    try {
      final response = await http.get(Uri.parse(url), headers: {'User-Agent': 'iFound-App'});
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() => _address = data['display_name'] ?? 'Unknown location');
      } else {
        setState(() => _address = '${_lat.toStringAsFixed(5)}, ${_lng.toStringAsFixed(5)}');
      }
    } catch (_) {
      setState(() => _address = '${_lat.toStringAsFixed(5)}, ${_lng.toStringAsFixed(5)}');
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: Text('Pick Location', style: AppTextStyles.h3.copyWith(color: AppColors.primary)),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          MapWidget(
            styleUri: MapboxStyles.STANDARD,
            viewport: CameraViewportState(
              center: Point(coordinates: Position(29.8739, -1.9403)),
              zoom: 14.0,
            ),
            onMapCreated: _onMapCreated,
            onMapIdleListener: (_) => _onMapIdle(),
          ),

          // Center pin
          const Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: 36),
              child: Icon(Icons.location_pin, size: 48, color: AppColors.primary),
            ),
          ),

          // Bottom card
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.md + MediaQuery.of(context).padding.bottom),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, -2))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 18, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _loading
                            ? Text('Finding location...', style: AppTextStyles.caption)
                            : Text(_address, style: AppTextStyles.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity, height: 48,
                    child: ElevatedButton(
                      onPressed: _loading ? null : () {
                        Navigator.pop(context, LocationResult(name: _address, latitude: _lat, longitude: _lng));
                      },
                      child: const Text('Confirm Location'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
