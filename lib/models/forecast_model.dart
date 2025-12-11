// lib/models/forecast_model.dart
import 'package:intl/intl.dart';

class ForecastModel {
  final DateTime dateTime;
  final double temperature;
  final String description;
  final String icon;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final double windSpeed;

  ForecastModel({
    required this.dateTime,
    required this.temperature,
    required this.description,
    required this.icon,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.windSpeed,
  });

  // PHƯƠNG THỨC TẠO MODEL TỪ DỮ LIỆU API HOẶC CACHE
  factory ForecastModel.fromJson(Map<String, dynamic> json) {
    // 1. Nếu đọc từ cache (sử dụng cấu trúc đơn giản của toJson)
    if (json.containsKey('temp')) {
      return ForecastModel(
        dateTime: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),
        temperature: (json['temp'] as num).toDouble(),
        description: json['description'],
        icon: json['icon'],
        tempMin: (json['temp_min'] as num).toDouble(),
        tempMax: (json['temp_max'] as num).toDouble(),
        humidity: json['humidity'] as int,
        windSpeed: (json['wind_speed'] as num).toDouble(),
      );
    }

    // 2. Nếu đọc từ API (cấu trúc phức tạp từ OpenWeatherMap)
    return ForecastModel(
      dateTime: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),
      temperature: (json['main']['temp'] as num).toDouble(),
      description: json['weather'][0]['description'],
      icon: json['weather'][0]['icon'],
      tempMin: (json['main']['temp_min'] as num).toDouble(),
      tempMax: (json['main']['temp_max'] as num).toDouble(),
      humidity: json['main']['humidity'] as int,
      windSpeed: (json['wind']['speed'] as num).toDouble(),
    );
  }

  // PHƯƠNG THỨC CHUYỂN MODEL SANG JSON ĐỂ LƯU CACHE
  Map<String, dynamic> toJson() {
    return {
      'dt': dateTime.millisecondsSinceEpoch ~/ 1000,
      'temp': temperature,
      'temp_min': tempMin,
      'temp_max': tempMax,
      'humidity': humidity,
      'description': description,
      'icon': icon,
      'wind_speed': windSpeed,
    };
  }
}