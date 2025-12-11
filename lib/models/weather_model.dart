import 'package:flutter/material.dart';
import 'forecast_model.dart';
class WeatherModel {
  final String cityName;
  final String country;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final int pressure;
  final String description;
  final String icon;
  final String mainCondition;
  final DateTime dateTime;
  final double? tempMin;
  final double? tempMax;
  final int? visibility;
  final int? cloudiness;
  final List<ForecastModel>? forecast;
  WeatherModel({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.description,
    required this.icon,
    required this.mainCondition,
    required this.dateTime,
    this.tempMin,
    this.tempMax,
    this.visibility,
    this.cloudiness,
    this.forecast,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    List<ForecastModel>? loadedForecast;
    if (json.containsKey('forecast') && json['forecast'] != null) {
      loadedForecast = (json['forecast'] as List<dynamic>)
          .map((f) => ForecastModel.fromJson(f as Map<String, dynamic>))
          .toList();
    }
    return WeatherModel(
      cityName: json['name'],
      country: json['sys']['country'],
      // Đảm bảo sử dụng toDouble() và kiểm tra null an toàn cho các giá trị double/int
      temperature: (json['main']['temp'] as num).toDouble(),
      feelsLike: (json['main']['feels_like'] as num).toDouble(),
      humidity: json['main']['humidity'] as int, // Bắt buộc phải là int, nếu null sẽ crash
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      pressure: json['main']['pressure'] as int,
      description: json['weather'][0]['description'],
      icon: json['weather'][0]['icon'],
      mainCondition: json['weather'][0]['main'],
      dateTime: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),

      // SỬA LỖI Ở ĐÂY: Sử dụng toán tử kiểm tra null an toàn
      // và cung cấp giá trị mặc định (e.g., 0) cho các trường có thể là null
      tempMin: (json['main']['temp_min'] as num?)?.toDouble(),
      tempMax: (json['main']['temp_max'] as num?)?.toDouble(),

      // Lỗi của bạn nằm ở các trường này. Chúng có thể là null trong phản hồi JSON!
      visibility: json['visibility'] as int?, // Thay vì .toInt(), ép kiểu an toàn
      cloudiness: json['clouds']?['all'] as int?, // Lấy giá trị từ Map an toàn
      forecast: loadedForecast,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'name': cityName,
      'sys': {'country': country},
      'main': {
        'temp': temperature,
        'feels_like': feelsLike,
        'humidity': humidity,
        'pressure': pressure,
        'temp_min': tempMin,
        'temp_max': tempMax,
      },
      'wind': {'speed': windSpeed},
      'weather': [
        {
          'description': description,
          'icon': icon,
          'main': mainCondition,
        }
      ],
      'dt': dateTime.millisecondsSinceEpoch ~/ 1000,
      'visibility': visibility,
      'clouds': {'all': cloudiness},
      'forecast': forecast?.map((f) => f.toJson()).toList(),
    };
  }
}