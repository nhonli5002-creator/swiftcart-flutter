class ApiService {
  // - Nếu chạy máy ảo Android Emulator: Dùng 'http://10.0.2.2:5000'
  // - Nếu chạy máy ảo iOS Simulator: Dùng 'http://localhost:5000'
  // - Nếu chạy điện thoại thật cắm cáp: Dùng IP của máy tính trong mạng Wi-Fi (ví dụ: 'http://192.168.1.5:5000')
  static const String baseUrl = 'http://192.168.1.15:5000/api';
}