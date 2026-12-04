import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/mo_hinh_tap_luyen.dart';

class DichVuBmi {
  static final DichVuBmi instance = DichVuBmi._();
  DichVuBmi._();

  // Kết nối trực tiếp tới Realtime Database máy chủ Singapore của bạn
  FirebaseDatabase get _db => FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL:
            'https://mobile-3b0bc-default-rtdb.asia-southeast1.firebasedatabase.app',
      );

  // Lấy UID của người dùng đang đăng nhập để phân tách dữ liệu từng tài khoản
  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? 'khach';

  // Tham chiếu tới nhánh dữ liệu trên Firebase: /bmi_records/{uid}
  DatabaseReference get _bmiRef => _db.ref('bmi_records/$_uid');

  // 1. Lưu bản ghi BMI mới lên Firebase Realtime Database
  Future<void> themBanGhi(BanGhiBmi record) async {
    final newRef = _bmiRef.push();
    final data = record.toMap();
    data['id'] = newRef.key; // Lưu kèm key của node để dễ xóa lẻ từng dòng
    await newRef.set(data);
  }

  // Hàm tương thích
  Future<void> saveBmiRecord(BanGhiBmi record) async {
    await themBanGhi(record);
  }

  // 2. Lắng nghe dữ liệu thời gian thực từ Firebase qua StreamBuilder (async* / yield)
  Stream<List<BanGhiBmi>> langNgheLichSu() async* {
    await for (final event in _bmiRef.onValue) {
      final rawData = event.snapshot.value;
      if (rawData is Map) {
        final List<BanGhiBmi> danhSach = [];
        rawData.forEach((key, value) {
          if (value is Map) {
            final mapItem = Map<String, dynamic>.from(value);
            mapItem['id'] = key.toString();
            danhSach.add(
              BanGhiBmi.fromMap(
                mapItem,
                key: key.toString(),
              ),
            );
          }
        });
        // Sắp xếp bản ghi mới nhất lên đầu
        danhSach.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        yield danhSach;
      } else {
        yield <BanGhiBmi>[];
      }
    }
  }

  // Hàm tương thích
  Stream<List<BanGhiBmi>> watchBmiRecords() {
    return langNgheLichSu();
  }

  // 3. Xóa 1 bản ghi cụ thể theo khóa node (key) trên Firebase
  Future<void> xoaBanGhi(String key) async {
    if (key.isEmpty) return;
    await _bmiRef.child(key).remove();
  }

  // Hàm tương thích với đối tượng BanGhiBmi
  Future<void> removeBmiRecord(BanGhiBmi record) async {
    if (record.key != null && record.key!.isNotEmpty) {
      await xoaBanGhi(record.key!);
    }
  }

  // Hàm tương thích với index
  Future<void> removeBmiRecordAt(int index, {List<BanGhiBmi>? records}) async {
    if (records != null && index >= 0 && index < records.length) {
      final key = records[index].key;
      if (key != null && key.isNotEmpty) {
        await xoaBanGhi(key);
      }
    }
  }

  // 4. Dọn dẹp (xóa toàn bộ lịch sử đo BMI của tài khoản hiện tại)
  Future<void> xoaTatCa() async {
    await _bmiRef.remove();
  }

  // Hàm tương thích
  Future<void> clearBmiRecords() async {
    await xoaTatCa();
  }
}

typedef BmiService = DichVuBmi;
