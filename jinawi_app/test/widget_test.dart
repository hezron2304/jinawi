import 'package:flutter_test/flutter_test.dart';
import 'package:jinawi_app/main.dart';

void main() {
  testWidgets('App renders shell', (WidgetTester tester) async {
    await tester.pumpWidget(const JinawiApp());
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Pengadaan'), findsOneWidget);
  });
}
