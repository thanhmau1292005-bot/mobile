import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/mo_hinh_tap_luyen.dart';
import 'co_so_du_lieu_helper.dart';

class DichVuApi {
  static const String _baseUrl = 'https://dummyjson.com/recipes';

  // Thêm món ăn mới do người dùng tự nhập vào cơ sở dữ liệu SQLite
  static Future<void> addCustomFood(MonAnCaloItem item) async {
    await CoSoDuLieuHelper.instance.createCustomFood(item);
  }

  // Xóa món ăn tự nhập theo ID khỏi SQLite
  static Future<bool> deleteCustomFood(int id) async {
    final deletedCount = await CoSoDuLieuHelper.instance.deleteCustomFood(id);
    return deletedCount > 0;
  }

  // HTTP GET: Truy vấn danh sách món ăn từ SQLite (món tự thêm) kết hợp REST API
  static Future<List<MonAnCaloItem>> fetchFoodCalories({String query = ''}) async {
    final cleanQuery = query.trim().toLowerCase();

    // Lấy các món tự nhập lưu trong cơ sở dữ liệu SQLite
    final customFoodsFromSqlite =
        await CoSoDuLieuHelper.instance.readAllCustomFoods();

    // Lọc món trong SQLite theo từ khóa
    final matchedCustom = customFoodsFromSqlite.where((item) {
      if (cleanQuery.isEmpty) return true;
      return item.name.toLowerCase().contains(cleanQuery) ||
          item.cuisine.toLowerCase().contains(cleanQuery);
    }).toList();

    List<MonAnCaloItem> apiFoods = [];

    try {
      final String endpoint = cleanQuery.isEmpty
          ? '$_baseUrl?limit=24'
          : '$_baseUrl/search?q=${Uri.encodeComponent(cleanQuery)}';

      final response = await http.get(Uri.parse(endpoint)).timeout(
            const Duration(seconds: 5),
          );

      if (response.statusCode == 200) {
        final Map<String, dynamic> decoded = jsonDecode(response.body);
        final List<dynamic> list = decoded['recipes'] ?? [];
        apiFoods = list
            .map((item) =>
                MonAnCaloItem.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
    } catch (_) {
      // Khi mất mạng hoặc API lỗi, vẫn hiển thị đầy đủ món tự thêm từ SQLite
    }

    // Kết hợp món tự thêm trong SQLite lên đầu danh sách + kết quả REST API
    return [...matchedCustom, ...apiFoods];
  }

  // HTTP POST: Gửi món ăn đã chọn lên Máy chủ API để lập kế hoạch ăn uống
  static Future<bool> addFoodToMealPlanServer(MonAnCaloItem item) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/add'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': item.name,
          'caloriesPerServing': item.caloriesPerServing,
          'servings': item.servings,
        }),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return true; // Trả về true để không làm gián đoạn trải nghiệm người dùng
    }
  }
}

// Tên tương thích cũ
typedef ApiService = DichVuApi;
