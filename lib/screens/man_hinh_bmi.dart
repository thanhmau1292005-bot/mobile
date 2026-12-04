import 'package:flutter/material.dart';
import '../models/mo_hinh_tap_luyen.dart';
import '../services/dich_vu_bmi.dart';

class ManHinhBmi extends StatefulWidget {
  const ManHinhBmi({super.key});

  @override
  State<ManHinhBmi> createState() => _ManHinhBmiState();
}

class _ManHinhBmiState extends State<ManHinhBmi> {
  final TextEditingController _chieuCaoCtrl = TextEditingController(text: '170');
  final TextEditingController _canNangCtrl = TextEditingController(text: '65');
  final TextEditingController _tuoiCtrl = TextEditingController(text: '21');

  double _bmiHienTai = 22.5;
  String _phanLoai = 'Cân đối (Chuẩn)';
  String _loiKhuyen =
      'Chỉ số cơ thể lý tưởng! Hãy duy trì chế độ ăn cân bằng năng lượng và tập luyện thể thao 3-4 buổi/tuần.';
  bool _dangLuu = false;

  @override
  void dispose() {
    _chieuCaoCtrl.dispose();
    _canNangCtrl.dispose();
    _tuoiCtrl.dispose();
    super.dispose();
  }

  Map<String, String> _danhGiaBmi(double bmi) {
    if (bmi < 18.5) {
      return {
        'phanLoai': 'Thiếu cân (Gầy)',
        'loiKhuyen':
        'Cần bổ sung thêm dinh dưỡng giàu đạm, tinh bột tốt và tập kháng lực để tăng cơ lành mạnh.',
      };
    } else if (bmi < 25.0) {
      return {
        'phanLoai': 'Cân đối (Chuẩn)',
        'loiKhuyen':
        'Chỉ số cơ thể lý tưởng! Hãy duy trì chế độ ăn cân bằng năng lượng và tập luyện thể thao 3-4 buổi/tuần.',
      };
    } else if (bmi < 30.0) {
      return {
        'phanLoai': 'Thừa cân',
        'loiKhuyen':
        'Nên giảm bớt tinh bột nhanh, đường ngọt và tăng cường các bài tập Cardio 30-45 phút mỗi ngày.',
      };
    } else {
      return {
        'phanLoai': 'Béo phì',
        'loiKhuyen':
        'Cần xây dựng lộ trình thâm hụt calo khoa học và kết hợp vận động đều đặn để bảo vệ tim mạch.',
      };
    }
  }

  String _dinhDangThoiGian(DateTime dt) {
    final nam = dt.year.toString();
    final thang = dt.month.toString().padLeft(2, '0');
    final ngay = dt.day.toString().padLeft(2, '0');
    final gio = dt.hour.toString().padLeft(2, '0');
    final phut = dt.minute.toString().padLeft(2, '0');
    return '$nam-$thang-$ngay $gio:$phut';
  }

  Future<void> _tinhVaLuuBmi() async {
    final chieuCaoCm = double.tryParse(_chieuCaoCtrl.text.trim());
    final canNangKg = double.tryParse(_canNangCtrl.text.trim());
    final tuoi = int.tryParse(_tuoiCtrl.text.trim()) ?? 21;

    if (chieuCaoCm == null ||
        canNangKg == null ||
        chieuCaoCm <= 0 ||
        canNangKg <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập chiều cao và cân nặng hợp lệ!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final chieuCaoM = chieuCaoCm / 100.0;
    final bmi = double.parse((canNangKg / (chieuCaoM * chieuCaoM)).toStringAsFixed(1));
    final ketQua = _danhGiaBmi(bmi);

    setState(() {
      _bmiHienTai = bmi;
      _phanLoai = ketQua['phanLoai']!;
      _loiKhuyen = ketQua['loiKhuyen']!;
      _dangLuu = true;
    });

    final banGhiMoi = BanGhiBmi(
      heightCm: chieuCaoCm,
      weightKg: canNangKg,
      age: tuoi,
      bmi: bmi,
      category: _phanLoai,
      timestamp: _dinhDangThoiGian(DateTime.now()),
    );

    try {
      await DichVuBmi.instance.themBanGhi(banGhiMoi);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã lưu chỉ số BMI lên Firebase thành công!'),
            backgroundColor: Color(0xFF0F6E6E),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi lưu Firebase: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _dangLuu = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E2229) : const Color(0xFFF3F5F7);

    // Tính vị trí chấm trắng trên thanh thước đo (từ BMI 15 đến 35)
    final tiLeThuoc = ((_bmiHienTai - 15.0) / (35.0 - 15.0)).clamp(0.0, 1.0);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Khung nhập liệu đo BMI
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Đo Chỉ Số Cơ Thể (BMI)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _chieuCaoCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Chiều cao (cm)',
                          prefixIcon: const Icon(Icons.height),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _canNangCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Cân nặng (kg)',
                          prefixIcon: const Icon(Icons.monitor_weight_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _tuoiCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Tuổi tác',
                    prefixIcon: const Icon(Icons.cake_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _dangLuu ? null : _tinhVaLuuBmi,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F6E6E),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: _dangLuu
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : const Icon(Icons.analytics_outlined),
                    label: Text(
                      _dangLuu ? 'ĐANG LƯU DỮ LIỆU...' : 'TÍNH CHỈ SỐ BMI & LƯU LỊCH SỬ',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. Thẻ hiển thị kết quả BMI & Thanh thước đo LayoutBuilder
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF3A9D44), Color(0xFF142129)],
              ),
            ),
            child: Column(
              children: [
                const Text(
                  'CHỈ SỐ BMI CỦA BẠN',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _bmiHienTai.toStringAsFixed(1),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 46,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _phanLoai,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final viTriCham = (constraints.maxWidth - 14) * tiLeThuoc;
                    return SizedBox(
                      height: 16,
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          Container(
                            height: 6,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              gradient: const LinearGradient(
                                colors: [
                                  Colors.lightBlueAccent,
                                  Colors.greenAccent,
                                  Colors.orangeAccent,
                                  Colors.redAccent,
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            left: viTriCham,
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                Text(
                  _loiKhuyen,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 3. Lịch sử đo BMI thời gian thực từ Firebase Realtime Database
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: StreamBuilder<List<BanGhiBmi>>(
              stream: DichVuBmi.instance.langNgheLichSu(),
              builder: (context, snapshot) {
                final danhSach = snapshot.data ?? [];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.cloud_sync_outlined, color: Color(0xFF0F6E6E)),
                            SizedBox(width: 8),
                            Text(
                              'Lịch Sử Đo BMI',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        if (danhSach.isNotEmpty)
                          TextButton.icon(
                            onPressed: () async {
                              await DichVuBmi.instance.xoaTatCa();
                            },
                            icon: const Icon(Icons.cleaning_services_outlined,
                                size: 16, color: Colors.redAccent),
                            label: const Text(
                              'Dọn dẹp',
                              style: TextStyle(color: Colors.redAccent),
                            ),
                          ),
                      ],
                    ),
                    const Divider(),
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (snapshot.hasError)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'Lỗi tải dữ liệu: ${snapshot.error}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      )
                    else if (danhSach.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text('Chưa có bản ghi BMI nào được lưu.'),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: danhSach.length,
                          separatorBuilder: (_, _) => const Divider(height: 12),
                          itemBuilder: (context, index) {
                            final item = danhSach[index];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFF0F6E6E),
                                foregroundColor: Colors.white,
                                child: Text(
                                  item.bmi.toStringAsFixed(1),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                '${item.category} (${item.weightKg.toStringAsFixed(0)}kg - ${item.heightCm.toStringAsFixed(0)}cm)',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                'Thời gian: ${item.timestamp}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.grey),
                                onPressed: () async {
                                  if (item.id != null) {
                                    await DichVuBmi.instance.xoaBanGhi(item.id!);
                                  }
                                },
                              ),
                            );
                          },
                        ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

typedef BmiScreen = ManHinhBmi;