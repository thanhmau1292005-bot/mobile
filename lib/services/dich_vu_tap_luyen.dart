import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/mo_hinh_tap_luyen.dart';

class DichVuTapLuyen {
  static final DichVuTapLuyen instance = DichVuTapLuyen._();
  DichVuTapLuyen._();

  FirebaseDatabase get _db => FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL:
            'https://mobile-3b0bc-default-rtdb.asia-southeast1.firebasedatabase.app',
      );

  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? 'khach';
  DatabaseReference get _ref => _db.ref('workout_logs/$_uid');

  // Thêm bài tập mới lên Firebase Realtime Database
  Future<void> themBaiTap(BaiTapItem item) async {
    final newRef = _ref.push();
    final data = item.toMap();
    data['id'] = newRef.key;
    await newRef.set(data);
  }

  Future<void> createWorkout(BaiTapItem item) => themBaiTap(item);

  // Sửa bài tập trên Firebase
  Future<void> capNhatBaiTap(BaiTapItem item) async {
    if (item.id != null && item.id!.isNotEmpty) {
      await _ref.child(item.id!).update(item.toMap());
    }
  }

  Future<void> updateWorkout(BaiTapItem item) => capNhatBaiTap(item);

  // Xóa bài tập trên Firebase
  Future<void> xoaBaiTap(String id) async {
    if (id.isNotEmpty) {
      await _ref.child(id).remove();
    }
  }

  Future<void> deleteWorkout(dynamic id) async {
    if (id != null) {
      await xoaBaiTap(id.toString());
    }
  }

  // Lắng nghe danh sách bài tập thời gian thực qua StreamBuilder
  Stream<List<BaiTapItem>> langNgheNhatKy() async* {
    await for (final event in _ref.onValue) {
      final raw = event.snapshot.value;
      if (raw is Map) {
        final list = <BaiTapItem>[];
        raw.forEach((key, value) {
          if (value is Map) {
            final mapData = Map<String, dynamic>.from(value);
            mapData['id'] = key.toString();
            list.add(BaiTapItem.fromMap(mapData, key: key.toString()));
          }
        });
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        yield list;
      } else {
        yield <BaiTapItem>[];
      }
    }
  }

  Stream<List<BaiTapItem>> watchWorkouts() => langNgheNhatKy();
}

typedef WorkoutService = DichVuTapLuyen;
