import 'package:flutter_test/flutter_test.dart';
import 'package:gofaty_admin/main.dart';

void main() {
  testWidgets('Admin renders its dashboard shell', (tester) async {
    await tester.pumpWidget(const GofatyAdminApp());
    expect(find.text('Gofaty Admin'), findsOneWidget);
  });
}
