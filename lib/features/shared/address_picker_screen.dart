import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong2.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../core/widgets/custom_button.dart';
import '../../providers/app_providers.dart';

class AddressPickerScreen extends ConsumerStatefulWidget {
  final LatLng? initialLocation;
  
  const AddressPickerScreen({
    super.key,
    this.initialLocation,
  });

  @override
  ConsumerState<AddressPickerScreen> createState() => _AddressPickerScreenState();
}

class _AddressPickerScreenState extends ConsumerState<AddressPickerScreen> {
  final MapController _mapController = MapController();
  LatLng? _pickedLocation;
  bool _isLocating = false;

  static final LatLng _defaultLocation = LatLng(20.5937, 78.9629); // India Center

  @override
  void initState() {
    super.initState();
    _pickedLocation = widget.initialLocation;
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLocating = true);
    try {
      final position = await ref.read(locationServiceProvider).getCurrentLocation();
      if (position != null) {
        final newLoc = LatLng(position.latitude, position.longitude);
        _mapController.move(newLoc, 15);
        setState(() => _pickedLocation = newLoc);
      }
    } finally {
      setState(() => _isLocating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Select Location', style: AppTextStyles.titleMedium),
        actions: [
          if (_pickedLocation != null)
            TextButton(
              onPressed: () => Navigator.of(context).pop(_pickedLocation),
              child: const Text('DONE'),
            ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _pickedLocation ?? _defaultLocation,
              initialZoom: _pickedLocation != null ? 15 : 5,
              onTap: (tapPosition, latLng) {
                setState(() => _pickedLocation = latLng);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.urbanserve_2',
              ),
              if (_pickedLocation != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _pickedLocation!,
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.location_on,
                        size: 40,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          
          // Floating Controls
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FloatingActionButton(
                  heroTag: 'locate_me',
                  backgroundColor: Colors.white,
                  onPressed: _getCurrentLocation,
                  child: _isLocating 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Icon(Icons.my_location, color: AppColors.primary),
                ),
                const SizedBox(height: 16),
                if (_pickedLocation != null)
                  CustomButton(
                    text: 'Confirm Location',
                    onPressed: () => Navigator.of(context).pop(_pickedLocation),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
