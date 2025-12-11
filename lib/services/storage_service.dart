import 'dart:convert';
import 'package:flutter/material.dart'; // <--- DÒNG MỚI ĐÃ THÊM
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_model.dart';

class StorageService {
  static const String _weatherKey = 'cached_weather';
  static const String _lastUpdateKey = 'last_update';
  static const String _favoriteCitiesKey = 'favorite_cities';

  // Thời gian cache hợp lệ là 30 phút
  static const int _cacheDurationMinutes = 30;

  // Lưu dữ liệu thời tiết
  Future<void> saveWeatherData(WeatherModel weather) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_weatherKey, json.encode(weather.toJson()));
    await prefs.setInt(_lastUpdateKey, DateTime.now().millisecondsSinceEpoch);
  }

  // Lấy dữ liệu thời tiết đã cache
  Future<WeatherModel?> getCachedWeather() async {
    final prefs = await SharedPreferences.getInstance();
    final weatherJson = prefs.getString(_weatherKey);

    if (weatherJson != null) {
      try {
        // Thêm try-catch để xử lý lỗi giải mã JSON (Corrupted Cache)
        return WeatherModel.fromJson(json.decode(weatherJson));
      } catch (e) {
        // Nếu giải mã lỗi, xóa cache để tránh lỗi lặp lại và trả về null
        await prefs.remove(_weatherKey);
        await prefs.remove(_lastUpdateKey);
        // Bây giờ debugPrint hoạt động nhờ import ở trên
        debugPrint('Cache Error: Failed to decode weather JSON. Cache cleared: $e');
        return null;
      }
    }
    return null;
  }

  // Kiểm tra cache có còn hợp lệ không (dưới 30 phút)
  Future<bool> isCacheValid() async {
    final prefs = await SharedPreferences.getInstance();
    final lastUpdate = prefs.getInt(_lastUpdateKey);
    if (lastUpdate == null) return false;

    final difference = DateTime.now().millisecondsSinceEpoch - lastUpdate;
    return difference < _cacheDurationMinutes * 60 * 1000;
  }

  // Lưu/lấy các thành phố yêu thích
  Future<void> saveFavoriteCities(List<String> cities) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoriteCitiesKey, cities);
  }

  Future<List<String>> getFavoriteCities() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_favoriteCitiesKey) ?? [];
  }
  Future<void> clearAllCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_weatherKey);
    await prefs.remove(_lastUpdateKey);
    // Có thể chọn xóa luôn cả favorites
    // await prefs.remove(_favoriteCitiesKey);
  }
}