import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/forecast_list.dart';
import 'search_screen.dart'; // Bỏ comment để chuẩn bị cho màn hình tìm kiếm
import 'settings_screen.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Tải dữ liệu khi màn hình được tạo
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<WeatherProvider>(context, listen: false);
      if (provider.currentWeather == null) {
        // Chỉ fetch nếu chưa có dữ liệu (khi ứng dụng khởi động lần đầu hoặc cache hết hạn)
        provider.fetchWeatherByLocation();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ứng dụng Thời tiết'),
        actions: [ // Bắt đầu khối actions

          // 1. Nút Yêu thích (Favorites)
          Consumer<WeatherProvider>(
            builder: (context, weatherProvider, child) {
              final cityName = weatherProvider.currentWeather?.cityName;
              // Chỉ hiển thị nếu đã có dữ liệu thời tiết
              if (cityName == null || weatherProvider.state == WeatherState.error) {
                return const SizedBox.shrink();
              }

              final isFav = weatherProvider.isFavorite(cityName);

              return IconButton(
                icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? Colors.red : null),
                onPressed: () => weatherProvider.toggleFavorite(cityName),
              );
            },
          ),

          // 2. Nút Cài đặt (Settings)
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  // LOẠI BỎ 'const' ở đây để giải quyết lỗi biên dịch
                  builder: (context) => SettingsScreen(),
                ),
              );
            },
          ),

          // 3. Nút Tìm kiếm (Search)
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
            },
          ),

          // 4. Nút Refresh (Tùy chọn)
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<WeatherProvider>(context, listen: false).refreshWeather();
            },
          ),
        ], // Kết thúc khối actions
      ),
      body: Consumer<WeatherProvider>(
        builder: (context, weatherProvider, child) {
          switch (weatherProvider.state) {
            case WeatherState.initial:
            case WeatherState.loading:
            // TODO: Thay thế bằng LoadingShimmer cho giao diện đẹp hơn
              return const Center(child: CircularProgressIndicator());

            case WeatherState.error:
            // Nếu có lỗi, hiển thị lỗi và nút thử lại
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.cloud_off, size: 60, color: Colors.redAccent),
                      const SizedBox(height: 16),
                      Text(
                        'Lỗi: ${weatherProvider.errorMessage}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => weatherProvider.refreshWeather(),
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                ),
              );

            case WeatherState.loaded:
              final weather = weatherProvider.currentWeather;
              if (weather == null) {
                return const Center(child: Text('Không có dữ liệu thời tiết.'));
              }

              return RefreshIndicator(
                onRefresh: weatherProvider.refreshWeather,
                child: ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    // 1. Card Thời tiết Hiện tại
                    CurrentWeatherCard(weather: weather),

                    const SizedBox(height: 20),

                    // 2. Danh sách Dự báo 5 ngày
                    ForecastList(forecast: weatherProvider.forecast),

                    const SizedBox(height: 20),

                    // 3. Thông tin bổ sung
                    const Text(
                      'Thông tin khác:',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    ListTile(
                      leading: const Icon(Icons.thermostat_auto),
                      title: const Text('Cảm giác như'),
                      trailing: Text('${weather.feelsLike.toStringAsFixed(0)}°C'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.cloud),
                      title: const Text('Mây'),
                      trailing: Text('${weather.cloudiness ?? '-'}%'),
                    ),
                  ],
                ),
              );
          }
        },
      ),
    );
  }
}