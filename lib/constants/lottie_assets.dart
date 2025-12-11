// lib/constants/lottie_assets.dart

class LottieAssets {
  static const String _basePath = 'assets/lottie/'; // Giả định bạn đã tạo thư mục này

  // Ánh xạ điều kiện thời tiết chính (mainCondition) từ OpenWeatherMap
  // sang tên file Lottie (cần tải các file này)
  static String getWeatherAnimation(String mainCondition) {
    String condition = mainCondition.toLowerCase();

    // Lưu ý: Cần tải các file assets tương ứng
    switch (condition) {
      case 'thunderstorm':
        return '${_basePath}thunder.json';
      case 'drizzle':
      case 'rain':
        return '${_basePath}rain.json';
      case 'snow':
        return '${_basePath}snow.json';
      case 'clear':
        return '${_basePath}sunny.json';
      case 'clouds':
        return '${_basePath}cloudy.json';
      case 'mist':
      case 'smoke':
      case 'haze':
      case 'fog':
        return '${_basePath}fog.json';
      default:
      // Mặc định là mây rải rác
        return '${_basePath}partly_cloudy.json';
    }
  }
}