import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:provider/provider.dart';
import 'package:android/main.dart';
import 'package:android/providers/giao_dien_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();

  setUpAll(() async {
    await Firebase.initializeApp();
  });

  testWidgets('UngDungSucKhoeBmi builds smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => GiaoDienProvider(),
        child: const UngDungSucKhoeBmi(),
      ),
    );
    expect(find.byType(UngDungSucKhoeBmi), findsOneWidget);
  });
}
