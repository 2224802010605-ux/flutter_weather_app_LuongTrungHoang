️ FLUTTER WEATHER APP
Mô tả Dự án
Đây là một ứng dụng thời tiết toàn diện được phát triển bằng Flutter và sử dụng OpenWeatherMap API  
để cung cấp thông tin thời tiết theo thời gian thực. Dự án này thể hiện các kỹ năng tích hợp RESTful
API, quản lý trạng thái nâng cao bằng Provider, và triển khai chiến lược caching để hỗ trợ chế độ ngoại tuyến (Offline-First).
 
Các Tính năng Chính
Ứng dụng đáp ứng và vượt qua các yêu cầu cốt lõi và nâng cao của bài tập.

1. Dữ liệu Thời tiết
Thời tiết Hiện tại: Hiển thị nhiệt độ, cảm giác thực (feels like), độ ẩm, tốc độ gió, áp suất khí 
quyển, và tầm nhìn.
Dự báo: Cung cấp dự báo hàng giờ (Hourly) và dự báo 5-7 ngày (Daily) với nhiệt độ min/max.
Vị trí: Tự động phát hiện vị trí hiện tại bằng GPS và tìm kiếm thời tiết theo tên thành phố.

2. Tính năng Nâng cao
Hỗ trợ Ngoại tuyến (Offline Support): Cache dữ liệu thời tiết và dự báo gần nhất. Ứng dụng sẽ tự 
động hiển thị dữ liệu đã lưu khi không có kết nối mạng.
Quản lý Yêu thích: Cho phép người dùng lưu trữ nhiều thành phố yêu thích để dễ dàng truy cập.
Cài đặt (Settings): Hỗ trợ tính năng dọn dẹp bộ nhớ cache để giải phóng dung lượng.
Giao diện Động: Sử dụng Lottie Animations để hiển thị hình ảnh động thời tiết thay vì icon tĩnh 
(tính năng điểm thưởng).
   
  Công nghệ và Thư viện
 Mục đích
Flutter (Dart)Khung phát triển ứng dụng di động đa nền tảng.
Provider"Quản lý trạng thái cho các trạng thái Loading, Loaded, Error."
HTTPThực hiện các yêu cầu RESTful API đến OpenWeatherMap.
shared_preferencesCaching dữ liệu thời tiết và lưu trữ danh sách thành phố yêu thích.
geolocator  geocoding,Xử lý quyền truy cập vị trí và chuyển đổi tọa độ thành tên thành phố.
lottie Hiển thị hình ảnh động thời tiết.

Hướng dẫn Cài đặt API
Lấy API Key
Truy cập trang đăng ký của OpenWeatherMap và đăng ký tài khoản.
Lấy API Key miễn phí.

Thiết lập Biến Môi trường
Trong thư mục gốc của dự án, sẽ thấy file .env.example (đã được commit lên GitHub).
Sao chép file này và đổi tên thành .env (file này đã được .gitignore loại trừ).
Mở file .env và thêm key vào:

Chạy Dự án
Mở Terminal trong thư mục dự án.
Đảm bảo tất cả các gói đã được cài đặt:
flutter pub get
Chạy ứng dụng:
flutter run

Các Vấn đề Đã Biết (Known Limitations)
Tên thành phố: Hệ thống chuyển đổi tọa độ thành tên thành phố (geocoding) có thể trả về tên khu vực 
thay vì tên thành phố lớn (ví dụ: trả về Quận thay vì Hà Nội).
Tốc độ API: Tốc độ cập nhật dữ liệu phụ thuộc vào giới hạn tốc độ của OpenWeatherMap 
(1,000 requests/ngày). Caching được triển khai để giảm thiểu việc này.