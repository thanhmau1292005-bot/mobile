import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/giao_dien_provider.dart';
import '../services/dich_vu_xac_thuc.dart';
import 'man_hinh_bmi.dart';
import 'man_hinh_nhat_ky_tap.dart';
import 'man_hinh_dong_ho.dart';
import 'man_hinh_calo.dart';

class ManHinhChinh extends StatefulWidget {
  const ManHinhChinh({super.key});

  @override
  State<ManHinhChinh> createState() => _ManHinhChinhState();
}

class _ManHinhChinhState extends State<ManHinhChinh> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    ManHinhBmi(),
    ManHinhNhatKyTap(),
    ManHinhDongHo(),
    ManHinhCalo(),
  ];

  final List<String> _titles = const [
    'Chỉ Số BMI & Sức Khỏe',
    'Nhật Ký Tập Luyện (SQLite)',
    'Đồng Hồ Nghỉ Hiệp Tập',
    'Tra Cứu Calo Món Ăn',
  ];

  void _xacNhanDangXuat() {
    final email = DichVuXacThuc.instance.nguoiDungHienTai?.email ?? '';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận đăng xuất'),
        content: Text('Bạn có muốn đăng xuất khỏi tài khoản $email?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await DichVuXacThuc.instance.dangXuat();
            },
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProv = context.watch<GiaoDienProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        actions: [
          IconButton(
            tooltip: 'Đổi chế độ Sáng / Tối',
            icon: Icon(
              themeProv.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
            onPressed: () => themeProv.toggleTheme(),
          ),
          IconButton(
            tooltip: 'Đăng xuất',
            icon: const Icon(Icons.logout),
            onPressed: _xacNhanDangXuat,
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF0F766E),
        onTap: (idx) => setState(() => _selectedIndex = idx),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.monitor_weight_outlined),
            label: 'Đo BMI',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: 'Nhật ký tập',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.timer_outlined),
            label: 'Nghỉ hiệp',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_outlined),
            label: 'Calo món',
          ),
        ],
      ),
    );
  }
}

typedef MainScreen = ManHinhChinh;