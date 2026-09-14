import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:smarthospital/services/maps/maps_service.dart';

class MapsController {
  GoogleMapController? mapController;

  // Toa do mac dinh (Dai hoc Nong Lam)
  static const LatLng defaultLocation = LatLng(10.8706, 106.8024);

  // Tai danh sach cac ghim (Marker) len ban do
  Future<Set<Marker>> loadMarkers(Function(double, double) onTap) async {
    Position? pos;
    try {
      pos = await mapsService.layViTriHienTai();
    } catch (_) {
      // Neu loi GPS thi pos = null, van tiep tuc de hien thi
    }

    // Tao cac ghim benh vien (dung .map() cho ngan gon)
    return mapsService.danhSachBenhVien.map((bv) {
      // Co GPS thi tinh khoang cach km, khong co thi hien so dien thoai
      String moTa = (pos != null)
          ? mapsService.tinhKhoangCach(pos.latitude, pos.longitude,
              bv.location.latitude, bv.location.longitude)
          : bv.phone;

      return Marker(
        markerId: MarkerId(bv.id),
        position: bv.location,
        infoWindow: InfoWindow(
          title: bv.name,
          snippet: moTa,
          onTap: () => onTap(bv.location.latitude, bv.location.longitude),
        ),
      );
    }).toSet();
  }

  // Mo ung dung Google Maps ngoai de chi duong
  Future<void> openDirections(double lat, double lng) async {
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }
}
