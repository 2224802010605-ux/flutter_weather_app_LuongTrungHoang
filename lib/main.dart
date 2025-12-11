import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'config/api_config.dart';
import 'providers/weather_provider.dart';
import 'screens/home_screen.dart';
import 'services/location_service.dart';
import 'services/storage_service.dart';
import 'services/weather_service.dart';
import 'services/connectivity_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/material.dart';
Future main() async {
  // Đảm bảo Flutter binding đã được khởi tạo trước khi gọi bất kỳ native code nào
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  // 1. Tải file .env
  try {
    await dotenv.load(fileName: ".env");

    // 2. Lấy API Key và kiểm tra
    final apiKey = dotenv.env['OPENWEATHER_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception("Lỗi: OPENWEATHER_API_KEY không được tìm thấy trong file .env");
    }

    // 3. Khởi tạo các Service
    final weatherService = WeatherService(apiKey: apiKey);
    final locationService = LocationService();
    final storageService = StorageService();
    final connectivityService = ConnectivityService();
    // 4. Khởi chạy ứng dụng với MultiProvider
    runApp(MyApp(
      weatherService: weatherService,
      locationService: locationService,
      storageService: storageService,
      connectivityService: connectivityService,
    ));

  } catch (e) {
    // Hiển thị màn hình lỗi nếu API Key hoặc .env bị lỗi
    runApp(ErrorApp(error: e.toString()));
  }
}

class MyApp extends StatelessWidget {
  final WeatherService weatherService;
  final LocationService locationService;
  final StorageService storageService;
  final ConnectivityService connectivityService;

  const MyApp({
    super.key,
    required this.weatherService,
    required this.locationService,
    required this.storageService,
    required this.connectivityService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => WeatherProvider(
            weatherService,
            locationService,
            storageService,
            connectivityService,
          ),
        ),
        // Có thể thêm các Provider khác ở đây
      ],
      child: MaterialApp(
        title: 'Weather App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}

// Widget đơn giản để hiển thị lỗi khởi tạo
class ErrorApp extends StatelessWidget {
  final String error;
  const ErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Lỗi Khởi tạo')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Ứng dụng không thể khởi chạy:\n$error',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red, fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }
}