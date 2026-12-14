import 'package:flutter/material.dart';
import '../order/order_history_screen.dart';

final ValueNotifier<ThemeMode> appThemeModeNotifier =
ValueNotifier<ThemeMode>(ThemeMode.light);

class SettingsScreen extends StatefulWidget {
  final int userId;

  const SettingsScreen({super.key, this.userId = 1});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Dữ liệu hồ sơ mẫu (có thể lấy từ API / AuthProvider)
  String _fullName = 'Phan Minh Nhơn';
  String _email = 'nhon.phan@swiftcart.vn';
  String _phone = '0901234567';

  // Cài đặt ứng dụng (khớp cột bảng dbo.UserSettings)
  bool _pushNotifications = true;
  bool _promoEmails = false;
  bool _darkMode = appThemeModeNotifier.value == ThemeMode.dark;
  String _selectedLanguage = 'Tiếng Việt';

  void _toggleDarkMode(bool value) {
    setState(() => _darkMode = value);
    appThemeModeNotifier.value = value ? ThemeMode.dark : ThemeMode.light;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(value ? 'Đã bật giao diện tối' : 'Đã tắt giao diện tối'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _openEditProfileSheet() async {
    final nameCtrl = TextEditingController(text: _fullName);
    final emailCtrl = TextEditingController(text: _email);
    final phoneCtrl = TextEditingController(text: _phone);
    final formKey = GlobalKey<FormState>();

    final updated = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        final bottomInset = MediaQuery.of(sheetContext).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 24),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Chỉnh sửa hồ sơ cá nhân',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Họ và tên',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'Vui lòng nhập họ tên'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) {
                    if (val == null || !val.contains('@')) {
                      return 'Email không hợp lệ';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Số điện thoại',
                    prefixIcon: Icon(Icons.phone_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) => (val == null || val.trim().length < 9)
                      ? 'Số điện thoại không hợp lệ'
                      : null,
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                        Navigator.pop(sheetContext, true);
                      }
                    },
                    child: const Text('Lưu thay đổi'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (updated == true && mounted) {
      setState(() {
        _fullName = nameCtrl.text.trim();
        _email = emailCtrl.text.trim();
        _phone = phoneCtrl.text.trim();
      });

      // TODO: Gọi API PUT /api/users/:id để lưu vào SQL Server (dbo.Users)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã cập nhật hồ sơ cá nhân!')),
      );
    }

    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
  }

  Widget _buildSectionLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildCardGroup(BuildContext context, List<Widget> children) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E22) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.shade200,
        ),
      ),
      child: Column(children: children),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121214) : Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Cài Đặt',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: isDark ? const Color(0xFF1E1E22) : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // 1. NHÓM TÀI KHOẢN & ĐƠN HÀNG
          _buildSectionLabel('TÀI KHOẢN & BẢO MẬT'),
          _buildCardGroup(context, [
            ListTile(
              leading: const Icon(Icons.receipt_long_outlined, color: Colors.deepOrange),
              title: const Text(
                'Lịch sử đơn hàng',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              subtitle: const Text(
                'Xem các đơn đã đặt, hủy đơn hoặc theo dõi giao hàng',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderHistoryScreen(userId: widget.userId),
                  ),
                );
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.person_outline, color: Colors.blueAccent),
              title: const Text(
                'Chỉnh sửa hồ sơ cá nhân',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                '$_fullName • $_phone',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
              onTap: _openEditProfileSheet,
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.lock_outline, color: Colors.blueAccent),
              title: const Text(
                'Đổi mật khẩu',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
              onTap: () => Navigator.pushNamed(context, '/forgot-password'),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.location_on_outlined, color: Colors.blueAccent),
              title: const Text(
                'Sổ địa chỉ giao hàng',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
              onTap: () {},
            ),
          ]),
          const SizedBox(height: 20),

          // 2. NHÓM THÔNG BÁO & GIAO DIỆN
          _buildSectionLabel('TÙY CHỈNH ỨNG DỤNG'),
          _buildCardGroup(context, [
            SwitchListTile(
              secondary: const Icon(Icons.notifications_active_outlined, color: Colors.deepOrange),
              title: const Text(
                'Thông báo đẩy (Đơn hàng)',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              value: _pushNotifications,
              activeThumbColor: Colors.blueAccent,
              onChanged: (val) => setState(() => _pushNotifications = val),
            ),
            const Divider(height: 1),
            SwitchListTile(
              secondary: const Icon(Icons.local_offer_outlined, color: Colors.deepOrange),
              title: const Text(
                'Nhận tin khuyến mãi & Voucher',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              value: _promoEmails,
              activeThumbColor: Colors.blueAccent,
              onChanged: (val) => setState(() => _promoEmails = val),
            ),
            const Divider(height: 1),
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined, color: Colors.purple),
              title: const Text(
                'Chế độ tối (Dark Mode)',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              value: _darkMode,
              activeThumbColor: Colors.blueAccent,
              onChanged: _toggleDarkMode,
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.language_outlined, color: Colors.teal),
              title: const Text(
                'Ngôn ngữ',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _selectedLanguage,
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
                ],
              ),
              onTap: () {
                setState(() {
                  _selectedLanguage =
                  _selectedLanguage == 'Tiếng Việt' ? 'English' : 'Tiếng Việt';
                });
              },
            ),
          ]),
          const SizedBox(height: 20),

          // 3. NHÓM HỖ TRỢ & THÔNG TIN
          _buildSectionLabel('THÔNG TIN KHÁC'),
          _buildCardGroup(context, [
            const ListTile(
              leading: Icon(Icons.info_outline, color: Colors.grey),
              title: Text(
                'Phiên bản ứng dụng',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              trailing: Text(
                'v1.0.0 (SwiftCart)',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
              title: const Text(
                'Xóa bộ nhớ đệm (Cache)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.redAccent,
                ),
              ),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã dọn dẹp 24.5 MB bộ nhớ đệm!')),
                );
              },
            ),
          ]),
        ],
      ),
    );
  }
}