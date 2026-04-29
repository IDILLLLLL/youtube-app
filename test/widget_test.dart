import 'package:flutter_test/flutter_test.dart';
import 'package:tugas7/main.dart';

void main() {
  testWidgets('Aplikasi berhasil dibuka',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Tugas 7 Database'),
        findsOneWidget);
  });
}