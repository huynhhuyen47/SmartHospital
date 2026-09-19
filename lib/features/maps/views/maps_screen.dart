import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:smarthospital/features/maps/controllers/maps_controller.dart';
import 'package:smarthospital/features/notification/views/notification_screen.dart';
import 'package:smarthospital/shared/theme/app_colors.dart';

class MapsScreen extends StatefulWidget {
  const MapsScreen({super.key});

  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen> {
  final MapsController _controller = MapsController();
  Set<Marker> _markers = {};
  bool _isLoading = false;

  static const CameraPosition _initialCamera = CameraPosition(
    target: MapsController.defaultLocation,
    zoom: 13.0,
  );

  @override
  void initState() {
    super.initState();
    _loadHospitals();
  }

  Future<void> _loadHospitals() async {
    setState(() => _isLoading = true);
    final markers = await _controller.loadMarkers(_openDirections);
    setState(() {
      _markers = markers;
      _isLoading = false;
    });
  }

  void _openDirections(double lat, double lng) {
    _controller.openDirections(lat, lng);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bản đồ bệnh viện'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const NotificationScreen(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadHospitals,
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: _initialCamera,
            onMapCreated: (controller) {
              _controller.mapController = controller;
            },
            markers: _markers,
            myLocationEnabled: true,       // Cham xanh dinh vi cua Google Maps API
            myLocationButtonEnabled: true,  // Nut vuong ngam tam o goc tren phai cua Google Maps API
          ),
          if (_isLoading)
            Container(
              color: Colors.black26,
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
        ],
      ),
    );
  }
}
