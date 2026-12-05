class BaiTapItem {
  final String? id;
  final String name;
  final int sets;
  final int reps;
  final int calories;
  final String createdAt;

  BaiTapItem({
    this.id,
    required this.name,
    required this.sets,
    required this.reps,
    required this.calories,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'sets': sets,
      'reps': reps,
      'calories': calories,
      'createdAt': createdAt,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory BaiTapItem.fromMap(Map<String, dynamic> map, {String? key}) {
    final itemId = key ?? map['id']?.toString();
    return BaiTapItem(
      id: itemId,
      name: map['name']?.toString() ?? '',
      sets: (map['sets'] as num?)?.toInt() ?? 1,
      reps: (map['reps'] as num?)?.toInt() ?? 10,
      calories: (map['calories'] as num?)?.toInt() ?? 100,
      createdAt: map['createdAt']?.toString() ?? '',
    );
  }
}

// Tên tương thích cũ
typedef WorkoutItem = BaiTapItem;

class MonAnCaloItem {
  final int id;
  final String name;
  final int caloriesPerServing;
  final int prepTimeMinutes;
  final int servings;
  final String cuisine;
  final String image;

  MonAnCaloItem({
    required this.id,
    required this.name,
    required this.caloriesPerServing,
    required this.prepTimeMinutes,
    required this.servings,
    required this.cuisine,
    required this.image,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'caloriesPerServing': caloriesPerServing,
      'prepTimeMinutes': prepTimeMinutes,
      'servings': servings,
      'cuisine': cuisine,
      'image': image,
    };
  }

  factory MonAnCaloItem.fromMap(Map<String, dynamic> map) {
    return MonAnCaloItem(
      id: (map['id'] as num?)?.toInt() ?? 0,
      name: map['name']?.toString() ?? 'Món ăn dinh dưỡng',
      caloriesPerServing: (map['caloriesPerServing'] as num?)?.toInt() ?? 250,
      prepTimeMinutes: (map['prepTimeMinutes'] as num?)?.toInt() ?? 15,
      servings: (map['servings'] as num?)?.toInt() ?? 1,
      cuisine: map['cuisine']?.toString() ?? 'Quốc tế',
      image: map['image']?.toString() ?? '',
    );
  }

  factory MonAnCaloItem.fromJson(Map<String, dynamic> json) =>
      MonAnCaloItem.fromMap(json);
}

// Tên tương thích cũ
typedef FoodCalorieItem = MonAnCaloItem;

class BanGhiBmi {
  final String? key;
  final String? id;
  final double bmi;
  final String status;
  final double heightCm;
  final double weightKg;
  final int age;
  final String timestamp;

  String get category => status;

  BanGhiBmi({
    this.key,
    this.id,
    required this.bmi,
    String? status,
    String? category,
    required this.heightCm,
    required this.weightKg,
    int? age,
    required this.timestamp,
  })  : status = status ?? category ?? '',
        age = age ?? 21;

  Map<String, dynamic> toMap() {
    return {
      'bmi': bmi,
      'status': status,
      'category': category,
      'heightCm': heightCm,
      'weightKg': weightKg,
      'age': age,
      'timestamp': timestamp,
    };
  }

  factory BanGhiBmi.fromMap(Map<String, dynamic> map, {String? key}) {
    final k = key ?? map['id']?.toString() ?? map['key']?.toString();
    return BanGhiBmi(
      key: k,
      id: k,
      bmi: (map['bmi'] as num?)?.toDouble() ?? 0.0,
      status: map['status']?.toString() ?? map['category']?.toString() ?? '',
      heightCm: (map['heightCm'] as num?)?.toDouble() ?? 0.0,
      weightKg: (map['weightKg'] as num?)?.toDouble() ?? 0.0,
      age: (map['age'] as num?)?.toInt() ?? 21,
      timestamp: map['timestamp']?.toString() ?? '',
    );
  }
}

// Tên tương thích cũ
typedef BmiRecord = BanGhiBmi;
