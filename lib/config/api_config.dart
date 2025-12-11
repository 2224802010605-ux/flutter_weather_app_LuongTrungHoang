// lib/config/api_config.dart
// Không cần import 'package:flutter_dotenv/flutter_dotenv.dart' nữa
import 'package:flutter_dotenv/flutter_dotenv.dart';
class ApiConfig {
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5';
  static final String apiKey = dotenv.env['OPENWEATHER_API_KEY'] ?? 'default_key_if_missing';
  // Endpoints
  static const String currentWeather = '/weather';
  static const String forecast = '/forecast';
  static const String oneCall = '/onecall';

  // Hàm buildUrl mới yêu cầu tham số apiKey
  static String buildUrl(
      String endpoint,
      Map<String, dynamic> params,
      String apiKey, // Tham số BẮT BUỘC
      ) {
    final uri = Uri.parse('$baseUrl$endpoint');

    // Thêm các tham số mặc định và API Key
    params['appid'] = apiKey;
    params['units'] = 'metric'; // Đơn vị Celsius

    // Đảm bảo tất cả giá trị trong params là String trước khi chuyển thành query
    return uri.replace(queryParameters: params.map((key, value) =>
        MapEntry(key, value.toString()))).toString();
  }
}