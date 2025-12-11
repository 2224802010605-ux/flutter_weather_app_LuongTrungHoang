// lib/screens/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cài đặt'),
      ),
      body: ListView(
        children: [
          // 1. Tính năng Xóa Cache
          ListTile(
            leading: const Icon(Icons.cached, color: Colors.blue),
            title: const Text('Xóa Cache Dữ liệu'),
            subtitle: const Text('Buộc ứng dụng tải lại dữ liệu thời tiết mới nhất.'),
            onTap: () {
              // Gọi hàm xóa cache trong Provider
              Provider.of<WeatherProvider>(context, listen: false).clearCache();

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Đã xóa cache. Dữ liệu sẽ được tải lại.')),
              );
            },
          ),
          const Divider(),

          // 2. Tùy chọn UI (Mẫu)
          ListTile(
            leading: const Icon(Icons.palette, color: Colors.blue),
            title: const Text('Chế độ Tối (Dark Mode)'),
            subtitle: const Text('Tính năng này sẽ được phát triển sau.'),
            trailing: Switch(value: false, onChanged: (v){}), // Mẫu Switch
          ),
          const Divider(),
        ],
      ),
    );
  }
}