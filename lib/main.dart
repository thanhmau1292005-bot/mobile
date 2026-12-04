import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/giao_dien_provider.dart';
import 'services/dich_vu_xac_thuc.dart';
import 'screens/man_hinh_chinh.dart';
import 'screens/man_hinh_dang_nhap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(
    ChangeNotifierProvider(
      create: (_) => GiaoDienProvider(),
      child: const UngDungSucKhoeBmi(),
    ),
  );
}

class UngDungSucKhoeBmi extends StatelessWidget {
  const UngDungSucKhoeBmi({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<GiaoDienProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sổ Tay Sức Khỏe & BMI',
      themeMode: themeProvider.themeMode,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E),
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF14B8A6),
          brightness: Brightness.dark,
        ),
      ),
      home: StreamBuilder<User?>(
        stream: DichVuXacThuc.instance.trangThaiDangNhap,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasData) {
            return const ManHinhChinh();
          }
          return const ManHinhDangNhap();
        },
      ),
    );
  }
}