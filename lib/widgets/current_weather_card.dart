// lib/widgets/current_weather_card.dart
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart'; // Đã thêm
import '../constants/lottie_assets.dart'; // Đã thêm
import '../models/weather_model.dart';

class CurrentWeatherCard extends StatelessWidget {
  final WeatherModel weather;

  const CurrentWeatherCard({
    super.key,
    required this.weather,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
      margin: const EdgeInsets.symmetric(vertical: 12.0),
      color: _getCardColor(weather.mainCondition), // Màu sắc động
      child: Padding(
        padding: const EdgeInsets.all(28.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              weather.cityName,
              style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            Text(
              '${weather.country} | Cập nhật lúc: ${weather.dateTime.hour}:${weather.dateTime.minute.toString().padLeft(2, '0')}',
              style: const TextStyle(fontSize: 14, color: Colors.white70),
            ),
            const SizedBox(height: 24),

            // Hình ảnh động Lottie
            Lottie.asset(
              LottieAssets.getWeatherAnimation(weather.mainCondition),
              width: 150,
              height: 150,
              fit: BoxFit.contain,
              repeat: true,
            ),

            const SizedBox(height: 16),
            Text(
              '${weather.temperature.toStringAsFixed(0)}°C',
              style: const TextStyle(fontSize: 80, fontWeight: FontWeight.w100, color: Colors.white),
            ),
            Text(
              weather.description.toUpperCase(),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.white70),
            ),
            const SizedBox(height: 24),

            // Chi tiết thời tiết
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDetailItem(Icons.arrow_downward, 'Thấp nhất', '${weather.tempMin?.toStringAsFixed(0) ?? '-'}°C'),
                _buildDetailItem(Icons.arrow_upward, 'Cao nhất', '${weather.tempMax?.toStringAsFixed(0) ?? '-'}°C'),
                _buildDetailItem(Icons.air, 'Gió', '${weather.windSpeed} m/s'),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDetailItem(Icons.water_drop, 'Độ ẩm', '${weather.humidity}%'),
                _buildDetailItem(Icons.speed, 'Áp suất', '${weather.pressure} hPa'),
                // weather.visibility là int? và phải chia cho 1000 để ra km
                _buildDetailItem(Icons.visibility, 'Tầm nhìn', '${((weather.visibility ?? 0) / 1000).toStringAsFixed(1)} km'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 24, color: Colors.white),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.white70)),
      ],
    );
  }

  Color _getCardColor(String mainCondition) {
    switch (mainCondition.toLowerCase()) {
      case 'clear':
        return Colors.lightBlue.shade700;
      case 'clouds':
        return Colors.blueGrey.shade600;
      case 'rain':
      case 'drizzle':
        return Colors.indigo.shade600;
      case 'thunderstorm':
        return Colors.deepPurple.shade700;
      case 'snow':
        return Colors.cyan.shade600;
      default:
        return Colors.blue.shade600;
    }
  }
}