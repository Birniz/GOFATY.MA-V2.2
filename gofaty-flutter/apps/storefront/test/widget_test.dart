import 'package:flutter_test/flutter_test.dart';
import 'package:gofaty_core/gofaty_core.dart';
import 'package:gofaty_storefront/main.dart';
import 'package:material_ui/material_ui.dart';

class _FakeGofatyApi extends GofatyApi {
  @override
  Future<List<Map<String, dynamic>>> products() async => [
        {'id': 1, 'name': 'Lait', 'category': 'Épicerie', 'price': 12},
        {'id': 2, 'name': 'Pommes', 'category': 'Fruits', 'price': 9},
      ];

  @override
  Future<List<Map<String, dynamic>>> categories() async => [
        {'name': 'Épicerie'},
        {'name': 'Fruits'},
      ];
}

void main() {
  testWidgets('Storefront filters categories and opens product details',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
      theme: GofatyTheme.light(),
      home: StoreHome(api: _FakeGofatyApi()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Le marché, simplement.'), findsOneWidget);
    expect(find.text('Lait'), findsOneWidget);
    expect(find.text('Pommes'), findsOneWidget);

    final fruitsChip = find.byWidgetPredicate((widget) =>
        widget is ChoiceChip &&
        widget.label is Text &&
        (widget.label as Text).data == 'Fruits');
    await tester.tap(fruitsChip);
    await tester.pumpAndSettle();

    expect(find.text('Pommes'), findsOneWidget);
    expect(find.text('Lait'), findsNothing);

    await tester.tap(find.text('Pommes'));
    await tester.pumpAndSettle();
    expect(find.text('Détail du produit'), findsOneWidget);
    expect(find.text('Ajouter au panier'), findsOneWidget);
  });

  testWidgets('Storefront adds a product and displays cart subtotal',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
      theme: GofatyTheme.light(),
      home: StoreHome(api: _FakeGofatyApi()),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add_circle).first);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Mon panier').first);
    await tester.pumpAndSettle();

    expect(find.text('Mon panier'), findsOneWidget);
    expect(find.text('12.00 DH'), findsNWidgets(2));
  });
}
