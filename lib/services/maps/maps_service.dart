import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

// Lop benh vien
class HospitalModel {
  final String id;
  final String name;
  final String address;
  final LatLng location;
  final String phone;

  HospitalModel({
    required this.id,
    required this.name,
    required this.address,
    required this.location,
    required this.phone,
  });
}

final mapsService = MapsService();

class MapsService {
  // danh sach 3 benh vien
  final List<HospitalModel> danhSachBenhVien = [
    HospitalModel(
      id: 'bv001',
      name: 'BV Thanh pho Thu Duc',
      address: '29 Phu Chau, Tam Phu, TP. Thu Duc',
      location: const LatLng(10.864313, 106.745684),
      phone: '028 2215 3115',
    ),
    HospitalModel(
      id: 'bv003',
      name: 'BV Da khoa Khu vuc Thu Duc',
      address: 'TP. Thu Duc, TP.HCM',
      location: const LatLng(10.861557, 106.780528),
      phone: '028 3896 1234',
    ),
    HospitalModel(
      id: 'bv004',
      name: 'BV Le Van Viet',
      address: 'TP. Thu Duc, TP.HCM',
      location: const LatLng(10.845027, 106.790128),
      phone: '028 3726 5555',
    ),
  ];

  // tra ve Position khi lay duoc vi tri
  // async: thao tac can cho
  // await: dung o day, cho xong moi tiep tuc
  Future<Position> layViTriHienTai() async {
    // xin quyen GPS
    await Geolocator.requestPermission();
    // lay vi tri hien tai
    return await Geolocator.getCurrentPosition();
  }

  // lat: vi do, lng: kinh do
  // tra ve chuoi khoang cach (m hoac km)
  String tinhKhoangCach(
      double tuLat, double tuLng, double denLat, double denLng) {
    double met = Geolocator.distanceBetween(tuLat, tuLng, denLat, denLng);
    if (met < 1000) {
      return '${met.toStringAsFixed(0)} m';
    } else {
      return '${(met / 1000).toStringAsFixed(1)} km';
    }
  }
}
