import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../models/forecast_model.dart';
import '../services/weather_service.dart';

class ForecastList extends StatelessWidget {
  final List<ForecastModel> forecast;

  const ForecastList({
    super.key,
    required this.forecast,
  });

  @override
  Widget build(BuildContext context) {
    // Khởi tạo WeatherService để lấy URL icon
    final weatherService = WeatherService(apiKey: '');

    // Lọc chỉ lấy 8 mục đầu tiên (24 giờ) hoặc 8 mục đại diện cho 5 ngày
    // OpenWeatherMap cung cấp 40 mục (5 ngày * 8 mục/ngày)
    final dailyForecast = _filterDailyForecast(forecast);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Dự báo 5 ngày',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 150, // Chiều cao cố định cho danh sách ngang
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: dailyForecast.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = dailyForecast[index];
              return _buildForecastItem(context, item, weatherService);
            },
          ),
        ),
      ],
    );
  }

  // Lọc chỉ lấy một mục duy nhất mỗi ngày (ví dụ: dự báo lúc 12h trưa)
  List<ForecastModel> _filterDailyForecast(List<ForecastModel> allForecasts) {
    Map<String, ForecastModel> dailyMap = {};

    for (var f in allForecasts) {
      final date = DateFormat('yyyy-MM-dd').format(f.dateTime);

      // Lấy dự báo trưa (12h) hoặc dự báo đầu tiên của ngày mới
      if (!dailyMap.containsKey(date) || f.dateTime.hour == 12) {
        dailyMap[date] = f;
      }
    }

    // Giới hạn 5 ngày
    return dailyMap.values.toList().take(5).toList();
  }


  Widget _buildForecastItem(BuildContext context, ForecastModel item, WeatherService service) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Text(
            item.dateTime.day == DateTime.now().day
                ? 'Hôm nay'
                : DateFormat('EEE').format(item.dateTime), // T3, T4...
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          CachedNetworkImage(
            imageUrl: service.getIconUrl(item.icon),
            width: 40,
            height: 40,
            placeholder: (context, url) => const SizedBox(width: 40, height: 40),
            errorWidget: (context, url, error) => const Icon(Icons.error, size: 40),
          ),
          Text(
            '${item.temperature.toStringAsFixed(0)}°C',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          Text(
            '${item.tempMin.toStringAsFixed(0)}°/${item.tempMax.toStringAsFixed(0)}°',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}