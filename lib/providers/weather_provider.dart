// lib/providers/weather_provider.dart
import 'package:flutter/material.dart';
import '../services/weather_service.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';
import '../services/connectivity_service.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart';

enum WeatherState { initial, loading, loaded, error }

class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService;
  final LocationService _locationService;
  final StorageService _storageService;
  final ConnectivityService _connectivityService;

  List<String> _favoriteCities = [];
  WeatherModel? _currentWeather;
  List<ForecastModel> _forecast = [];
  WeatherState _state = WeatherState.initial;
  String? _errorMessage; // Đã sửa: Cho phép giá trị null

  WeatherProvider(
      this._weatherService,
      this._locationService,
      this._storageService,
      this._connectivityService,
      ) {
    // Lắng nghe sự thay đổi trạng thái mạng
    _connectivityService.connectivityStream.listen((isConnected) {
      if (isConnected && _state == WeatherState.error) {
        // Tự động thử lại nếu mạng kết nối lại và đang ở trạng thái lỗi
        fetchWeatherByLocation();
        _loadFavorites();
      }
    });
  }

  // Getters công khai
  WeatherModel? get currentWeather => _currentWeather;
  List<ForecastModel> get forecast => _forecast;
  WeatherState get state => _state;
  String get errorMessage => _errorMessage ?? 'Đã xảy ra lỗi không xác định.'; // Sửa getter
  List<String> get favoriteCities => _favoriteCities; // <--- GETTER MỚI
  bool isFavorite(String city) => _favoriteCities.contains(city);
  // Load cache khi khởi động hoặc không có mạng
  Future<void> loadCachedWeather() async {
    final cachedWeather = await _storageService.getCachedWeather();
    if (cachedWeather != null) {
      _currentWeather = cachedWeather;
      // Lưu ý: Hiện tại không có cách lưu forecast, nên chúng ta chỉ hiển thị currentWeather
      // Cần phải có một hàm riêng để lưu/tải forecast nếu muốn hiển thị đủ.
      // Lấy forecast từ model đã cache (nếu có)
      _forecast = cachedWeather.forecast ?? [];
      _state = WeatherState.loaded;
      notifyListeners();
    }
  }

  // Hàm chính để tải dữ liệu (hỗ trợ ngoại tuyến)
  Future<void> fetchWeatherByLocation({bool forceFetch = false}) async {
    // 1. Cố gắng tải cache nếu không bắt buộc phải gọi API và cache còn hợp lệ
    final bool cacheValid = await _storageService.isCacheValid();

    if (!forceFetch && cacheValid) {
      await loadCachedWeather();
      if (_currentWeather != null) {
        _state = WeatherState.loaded;
        notifyListeners();
        return;
      }
    }

    // 2. Kiểm tra kết nối mạng
    final isConnected = await _connectivityService.isConnected();

    if (!isConnected) {
      await loadCachedWeather();

      if (_currentWeather != null) {
        _errorMessage = 'Đang hiển thị dữ liệu cũ. Bạn đang ngoại tuyến.';
        _state = WeatherState.loaded;
        notifyListeners();
        return;
      } else {
        _errorMessage = 'Bạn đang ngoại tuyến và không có dữ liệu đã lưu.';
        _state = WeatherState.error;
        notifyListeners();
        return;
      }
    }

    // 3. Có mạng: Gọi API
    _state = WeatherState.loading;
    _errorMessage = null; // Đã sửa lỗi Null Safety
    notifyListeners();

    try {
      final position = await _locationService.getCurrentLocation();
      // Đã sửa lỗi phương thức: Gọi hàm đã được thêm vào LocationService
      final cityName = await _locationService.getCityNameFromCoordinates(
          position.latitude, position.longitude);

      await _fetchAndCacheData(cityName);

    } on Exception catch (e) {
      await loadCachedWeather();
      if (_currentWeather != null) {
        _errorMessage = 'Lỗi mạng, đang hiển thị dữ liệu cũ. (${e.toString()})';
        _state = WeatherState.loaded;
      } else {
        _errorMessage = e.toString().contains('404')
            ? 'Không tìm thấy vị trí.'
            : 'Lỗi tải dữ liệu. (${e.toString()})';
        _state = WeatherState.error;
      }
    }
    notifyListeners();
  }

  // Refresh data
  Future<void> refreshWeather() async {
    if (_currentWeather != null) {
      await _fetchAndCacheData(_currentWeather!.cityName);
    } else {
      await fetchWeatherByLocation(forceFetch: true);
    }
  }

  // Search by city
  Future<void> fetchWeatherByCity(String cityName) async {
    _state = WeatherState.loading;
    _errorMessage = null; // Đã sửa lỗi Null Safety
    notifyListeners();

    if (!await _connectivityService.isConnected()) {
      throw Exception("Bạn đang ngoại tuyến. Không thể tìm kiếm thành phố mới.");
    }

    try {
      await _fetchAndCacheData(cityName);
    } catch (e) {
      _errorMessage = e.toString().contains('404')
          ? 'Không tìm thấy thành phố "$cityName".'
          : 'Lỗi tìm kiếm: ${e.toString()}';
      _state = WeatherState.error;
      notifyListeners();
      rethrow;
    }
  }

  // Hàm helper để gọi API, lưu cache và cập nhật trạng thái
  Future<void> _fetchAndCacheData(String cityName) async {
    final weather = await _weatherService.getCurrentWeatherByCity(cityName);
    final forecastData = await _weatherService.getForecast(cityName);
    final weatherWithForecast = WeatherModel(
      //  tất cả các trường từ weather
      cityName: weather.cityName,
      country: weather.country,
      temperature: weather.temperature,
      feelsLike: weather.feelsLike,
      humidity: weather.humidity,
      windSpeed: weather.windSpeed,
      pressure: weather.pressure,
      description: weather.description,
      icon: weather.icon,
      mainCondition: weather.mainCondition,
      dateTime: weather.dateTime,
      tempMin: weather.tempMin,
      tempMax: weather.tempMax,
      visibility: weather.visibility,
      cloudiness: weather.cloudiness,
      forecast: forecastData, // <--- GÁN DỮ LIỆU DỰ BÁO
    );
    // Lưu cache thành công
    await _storageService.saveWeatherData(weather);

    _currentWeather = weather;
    _forecast = forecastData;
    _state = WeatherState.loaded;
    _errorMessage = null; // Đã sửa lỗi Null Safety
    notifyListeners();
  }
  Future<void> _loadFavorites() async {
    _favoriteCities = await _storageService.getFavoriteCities();
    notifyListeners();
  }
  Future<void> toggleFavorite(String cityName) async {
    if (isFavorite(cityName)) {
      _favoriteCities.remove(cityName);
    } else {
      _favoriteCities.add(cityName);
    }
    // Lưu lại vào bộ nhớ
    await _storageService.saveFavoriteCities(_favoriteCities);
    notifyListeners();
  }
  Future<void> clearCache() async {
    // Xóa cache trong StorageService
    await _storageService.clearAllCache();
    // Sau khi xóa, bắt buộc tải lại dữ liệu
    await fetchWeatherByLocation(forceFetch: true);
  }
}