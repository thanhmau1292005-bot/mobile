import 'package:firebase_auth/firebase_auth.dart';

class DichVuXacThuc {
  static final DichVuXacThuc instance = DichVuXacThuc._();
  DichVuXacThuc._();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Lấy thông tin người dùng hiện tại
  User? get nguoiDungHienTai => _auth.currentUser;

  // Luồng lắng nghe trạng thái đăng nhập/đăng xuất tự động
  Stream<User?> get trangThaiDangNhap => _auth.authStateChanges();

  // Đăng nhập bằng Email & Mật khẩu
  Future<void> dangNhap(String email, String matKhau) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: matKhau,
    );
  }

  // Đăng ký tài khoản mới và lưu tên hiển thị
  Future<void> dangKy(String hoTen, String email, String matKhau) async {
    final ketQua = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: matKhau,
    );
    await ketQua.user?.updateDisplayName(hoTen.trim());
    await ketQua.user?.reload();
  }

  // Đăng xuất
  Future<void> dangXuat() async {
    await _auth.signOut();
  }
}