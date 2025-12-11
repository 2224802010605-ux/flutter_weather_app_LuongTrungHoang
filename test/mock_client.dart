// test/mock_client.dart
import 'package:http/http.dart' as http;
import 'package:mockito/annotations.dart';

// Định nghĩa lớp cần mock. mockito sẽ tạo MockHttpClient trong mock_client.mocks.dart
@GenerateMocks([http.Client])
void main() {}