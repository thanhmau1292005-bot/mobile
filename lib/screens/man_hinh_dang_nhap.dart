import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/dich_vu_xac_thuc.dart';

class ManHinhDangNhap extends StatefulWidget {
  const ManHinhDangNhap({super.key});

  @override
  State<ManHinhDangNhap> createState() => _ManHinhDangNhapState();
}

class _ManHinhDangNhapState extends State<ManHinhDangNhap> {
  final _formKey = GlobalKey<FormState>();
  final _hoTenCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _matKhauCtrl = TextEditingController();

  bool _laDangKy = false;
  bool _dangTai = false;

  Future<void> _xuLyXacThuc() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _dangTai = true);

    try {
      if (_laDangKy) {
        await DichVuXacThuc.instance.dangKy(
          _hoTenCtrl.text,
          _emailCtrl.text,
          _matKhauCtrl.text,
        );
      } else {
        await DichVuXacThuc.instance.dangNhap(
          _emailCtrl.text,
          _matKhauCtrl.text,
        );
      }
    } on FirebaseAuthException catch (e) {
      String thongBao = 'Đã xảy ra lỗi: ${e.message}';
      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        thongBao = 'Email hoặc mật khẩu không chính xác!';
      } else if (e.code == 'email-already-in-use') {
        thongBao = 'Email này đã được đăng ký!';
      } else if (e.code == 'weak-password') {
        thongBao = 'Mật khẩu quá yếu (tối thiểu 6 ký tự).';
      } else if (e.code == 'invalid-email') {
        thongBao = 'Định dạng email không hợp lệ.';
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(thongBao), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _dangTai = false);
    }
  }

  @override
  void dispose() {
    _hoTenCtrl.dispose();
    _emailCtrl.dispose();
    _matKhauCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.fitness_center,
                  size: 72,
                  color: Color(0xFF0F766E),
                ),
                const SizedBox(height: 12),
                Text(
                  _laDangKy ? 'ĐĂNG KÝ TÀI KHOẢN' : 'ĐĂNG NHẬP HỆ THỐNG',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                if (_laDangKy) ...[
                  TextFormField(
                    controller: _hoTenCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Họ và tên',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Vui lòng nhập họ tên'
                        : null,
                  ),
                  const SizedBox(height: 14),
                ],
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Vui lòng nhập email hợp lệ'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _matKhauCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Mật khẩu',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.length < 6)
                      ? 'Mật khẩu phải từ 6 ký tự trở lên'
                      : null,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _dangTai ? null : _xuLyXacThuc,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: _dangTai
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : Text(
                    _laDangKy ? 'TẠO TÀI KHOẢN' : 'ĐĂNG NHẬP',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => setState(() => _laDangKy = !_laDangKy),
                  child: Text(
                    _laDangKy
                        ? 'Đã có tài khoản? Quay lại Đăng nhập'
                        : 'Chưa có tài khoản? Đăng ký ngay',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}