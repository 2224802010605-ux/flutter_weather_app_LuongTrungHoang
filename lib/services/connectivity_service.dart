import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  // Kiểm tra trạng thái kết nối mạng hiện tại
  Future<bool> isConnected() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    // Bất kỳ trạng thái nào ngoài None và Bluetooth đều được coi là kết nối
    return connectivityResult != ConnectivityResult.none && connectivityResult != ConnectivityResult.bluetooth;
  }

  // Lắng nghe sự thay đổi trạng thái kết nối
  Stream<bool> get connectivityStream {
    return _connectivity.onConnectivityChanged.map((connectivityResult) {
      return connectivityResult != ConnectivityResult.none && connectivityResult != ConnectivityResult.bluetooth;
    });
  }
}