import 'package:flutter_test/flutter_test.dart';
import 'package:gofaty_mobile/app/gofaty_app.dart';

void main() {
  testWidgets('Storefront entrypoint renders customer experience', (tester) async {
    await tester.pumpWidget(const GofatyApp(appKind: GofatyAppKind.storefront));
    expect(find.text('Bienvenue sur Gofaty'), findsOneWidget);
    expect(find.text('Espace opérations'), findsNothing);
  });

  testWidgets('Admin entrypoint renders separate operations experience', (tester) async {
    await tester.pumpWidget(const GofatyApp(appKind: GofatyAppKind.admin));
    expect(find.text('Espace opérations'), findsOneWidget);
    expect(find.text('Bienvenue sur Gofaty'), findsNothing);
  });
}
