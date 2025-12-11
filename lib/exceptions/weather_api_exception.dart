// lib/exceptions/weather_api_exception.dart

class WeatherApiException implements Exception {
  final String message;

  WeatherApiException(this.message);

  @override
  String toString() => 'WeatherApiException: $message';
}