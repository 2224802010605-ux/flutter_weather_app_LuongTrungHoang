import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _lastSearch = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus(); // Tự động mở bàn phím
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // Hàm tìm kiếm và xử lý lỗi
  void _searchWeather(BuildContext context) {
    final cityName = _controller.text.trim();
    if (cityName.isNotEmpty && cityName != _lastSearch) {
      _lastSearch = cityName;

      Provider.of<WeatherProvider>(context, listen: false)
          .fetchWeatherByCity(cityName)
          .then((_) {
        // Quay lại màn hình chính sau khi tìm kiếm thành công
        Navigator.pop(context);
      }).catchError((e) {
        // Xử lý lỗi tìm kiếm (ví dụ: Thành phố không tồn tại)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Không tìm thấy thành phố $cityName. Vui lòng thử lại.'),
            backgroundColor: Colors.red,
          ),
        );
      });
    }
  }

  // Hàm xử lý khi nhấp vào thành phố yêu thích
  void _selectFavoriteCity(BuildContext context, String cityName) {
    Provider.of<WeatherProvider>(context, listen: false)
        .fetchWeatherByCity(cityName)
        .then((_) {
      Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tìm kiếm & Yêu thích'),
        // Tích hợp thanh tìm kiếm ngay trong AppBar
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60.0),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              decoration: InputDecoration(
                hintText: 'Nhập tên thành phố...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => _searchWeather(context),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onSubmitted: (_) => _searchWeather(context),
            ),
          ),
        ),
      ),
      body: Consumer<WeatherProvider>(
        builder: (context, provider, child) {

          if (provider.state == WeatherState.loading && _lastSearch.isNotEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final favorites = provider.favoriteCities;

          // Hiển thị danh sách yêu thích
          if (favorites.isNotEmpty) {
            return ListView.separated(
              itemCount: favorites.length + 1, // +1 cho tiêu đề
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                // Tiêu đề
                if (index == 0) {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'Thành phố Yêu thích',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  );
                }

                final city = favorites[index - 1];
                return ListTile(
                  leading: const Icon(Icons.location_city, color: Colors.blue),
                  title: Text(city),
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite, color: Colors.red),
                    onPressed: () => provider.toggleFavorite(city), // Xóa yêu thích
                  ),
                  onTap: () => _selectFavoriteCity(context, city), // Chọn thành phố
                );
              },
            );
          }

          // Mặc định nếu không có yêu thích
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.star_border, size: 80, color: Colors.grey),
                SizedBox(height: 16),
                Text('Thêm thành phố vào yêu thích để dễ dàng truy cập!', style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        },
      ),
    );
  }
}