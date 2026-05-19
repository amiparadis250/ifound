import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../core/theme/app_radius.dart';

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
  List<LocationResult> _suggestions = [];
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
    if (query.length < 3) {
      setState(() { _suggestions = []; _showSuggestions = false; });
      return;
    }

    final token = dotenv.env['NEXT_PUBLIC_MAPBOX_TOKEN'] ?? '';
    final url = 'https://api.mapbox.com/geocoding/v5/mapbox.places/${Uri.encodeComponent(query)}.json?access_token=$token&country=rw&limit=5';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final features = data['features'] as List? ?? [];
        setState(() {
          _suggestions = features.map((f) => LocationResult(
            name: f['place_name'] ?? '',
            longitude: (f['center'][0] as num).toDouble(),
            latitude: (f['center'][1] as num).toDouble(),
          )).toList();
          _showSuggestions = _suggestions.isNotEmpty;
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: widget.hintText ?? 'Search location in Kigali...',
            prefixIcon: const Icon(Icons.location_on_outlined, size: 20),
            suffixIcon: _controller.text.isNotEmpty
                ? GestureDetector(
                    onTap: () { _controller.clear(); setState(() { _suggestions = []; _showSuggestions = false; }); },
                    child: const Icon(Icons.close, size: 18),
                  )
                : null,
          ),
          onChanged: (value) {
            _debounce?.cancel();
            _debounce = Timer(const Duration(milliseconds: 400), () => _search(value));
          },
        ),

        if (_showSuggestions)
          Container(
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: AppRadius.cardRadius,
              border: Border.all(color: AppColors.border),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 4))],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _suggestions.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final suggestion = _suggestions[index];
                return ListTile(
                  dense: true,
                  leading: const Icon(Icons.location_on, size: 18, color: AppColors.primary),
                  title: Text(suggestion.name, style: AppTextStyles.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                  onTap: () {
                    _controller.text = suggestion.name;
                    setState(() => _showSuggestions = false);
                    widget.onSelected(suggestion);
                  },
                );
              },
            ),
          ),
      ],
    );
  }
}
