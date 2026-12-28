import 'package:flutter_test/flutter_test.dart';
import 'package:gofaty_storefront/main.dart';

void main() {
  testWidgets('Storefront renders its branded home screen', (tester) async {
    await tester.pumpWidget(const GofatyStoreApp());
    expect(find.text('gofaty'), findsOneWidget);
    expect(find.text('Le marché, simplement.'), findsOneWidget);
  });
}
