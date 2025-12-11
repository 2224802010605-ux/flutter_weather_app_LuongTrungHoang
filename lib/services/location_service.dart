// lib/services/location_service.dart
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {
  // Kiểm tra quyền truy cập vị trí
  Future<void> _checkLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Yêu cầu bật dịch vụ vị trí
      throw Exception('Dịch vụ vị trí bị vô hiệu hóa.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Quyền truy cập vị trí bị từ chối.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
          'Quyền truy cập vị trí bị từ chối vĩnh viễn, không thể yêu cầu lại.');
    }
  }

  // Lấy vị trí hiện tại (Latitude và Longitude)
  Future<Position> getCurrentLocation() async {
    await _checkLocationPermission();
    try {
      // Lấy vị trí với độ chính xác cao
      return await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
    } catch (e) {
      throw Exception('Không thể lấy vị trí hiện tại: $e');
    }
  }

  // Phương thức MỚI ĐƯỢC THÊM: Chuyển đổi tọa độ thành tên thành phố
  Future<String> getCityNameFromCoordinates(double lat, double lon) async {
    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(lat, lon);
      if (placemarks.isNotEmpty) {
        // Trả về thành phố (locality) hoặc tên sub-administrative area nếu thành phố không có
        return placemarks.first.locality ?? placemarks.first.subAdministrativeArea ?? 'Vị trí không xác định';
      }
      return 'Vị trí không xác định';
    } catch (e) {
      throw Exception('Không thể tìm thấy tên thành phố từ tọa độ: $e');
    }
  }
}