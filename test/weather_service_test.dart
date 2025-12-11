// test/weather_service_test.dart
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';
import 'package:weather_app/services/weather_service.dart'; // Đảm bảo đường dẫn đúng
import 'package:weather_app/exceptions/weather_api_exception.dart'; // Import exception
import 'mock_client.mocks.dart'; // Import file mock đã tạo

// Mock data cho phản hồi thành công (200 OK)
const String mockSuccessJson = '''
{
  "weather": [{"description": "clear sky", "icon": "01d"}],
  "main": {"temp": 30.0, "temp_min": 25.0, "temp_max": 32.0, "humidity": 70, "pressure": 1010},
  "wind": {"speed": 2.57},
  "visibility": 10000,
  "dt": 1678886400,
  "sys": {"country": "VN"},
  "name": "Ho Chi Minh City"
}
''';

void main() {
  // Khai báo mock client để sử dụng trong tất cả các bài kiểm tra
  late MockHttpClient mockClient;
  late WeatherService weatherService;

  // Khởi tạo trước mỗi bài kiểm tra
  setUp(() {
    mockClient = MockHttpClient();
    // Khởi tạo WeatherService với mock client
    weatherService = WeatherService(httpClient: mockClient);

    // Lưu ý: Bạn cần đảm bảo WeatherService của bạn nhận http.Client qua constructor:
    // class WeatherService { final http.Client httpClient; WeatherService({required this.httpClient}); ... }
  });

  group('WeatherService API Tests', () {
    const String testCity = 'Ho Chi Minh City';

    // CASE 1: Thành công (200 OK)
    test('Nên trả về WeatherModel khi phản hồi 200 OK', () async {
      // Thiết lập hành vi mock: khi gọi get(), trả về Response 200 OK với mock JSON
      when(
        mockClient.get(any),
      ).thenAnswer(
              (_) async => http.Response(mockSuccessJson, 200)
      );

      final weather = await weatherService.fetchCurrentWeather(testCity);

      // Kiểm tra kết quả
      expect(weather, isNotNull);
      expect(weather.cityName, equals(testCity));
      expect(weather.temperature, equals(30.0));
      expect(weather.mainCondition, equals('Clear'));
    });

    // CASE 2: Không tìm thấy thành phố (404 Not Found)
    test('Nên throw WeatherApiException khi phản hồi 404', () async {
      // Thiết lập hành vi mock: trả về Response 404 Not Found
      when(
        mockClient.get(any),
      ).thenAnswer(
              (_) async => http.Response('{"message": "city not found"}', 404)
      );

      // Kiểm tra xem hàm có throw ngoại lệ mong muốn không
      expect(
            () => weatherService.fetchCurrentWeather('NonExistentCity'),
        throwsA(isA<WeatherApiException>()),
      );
    });

    // CASE 3: Lỗi Máy chủ (500 Internal Server Error)
    test('Nên throw WeatherApiException khi phản hồi 500', () async {
      // Thiết lập hành vi mock: trả về Response 500
      when(
        mockClient.get(any),
      ).thenAnswer(
              (_) async => http.Response('Internal Server Error', 500)
      );

      // Kiểm tra xem hàm có throw ngoại lệ mong muốn không
      expect(
            () => weatherService.fetchCurrentWeather(testCity),
        throwsA(isA<WeatherApiException>()),
      );
    });

    // CASE 4: Lỗi Parsing (JSON không hợp lệ)
    test('Nên throw FormatException khi JSON không hợp lệ', () async {
      // Thiết lập hành vi mock: trả về Response 200 nhưng nội dung không phải JSON
      when(
        mockClient.get(any),
      ).thenAnswer(
              (_) async => http.Response('Đây không phải JSON', 200)
      );

      // Kiểm tra xem hàm có throw FormatException (lỗi parsing JSON) không
      expect(
            () => weatherService.fetchCurrentWeather(testCity),
        throwsA(isA<FormatException>()),
      );
    });
  });
}