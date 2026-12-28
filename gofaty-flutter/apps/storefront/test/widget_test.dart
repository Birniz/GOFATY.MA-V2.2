import 'package:flutter_test/flutter_test.dart';
import 'package:gofaty_core/gofaty_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gofaty_storefront/main.dart';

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

  testWidgets('Storefront adds a product and updates cart quantity',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: GofatyTheme.light(),
      home: StoreHome(api: _FakeGofatyApi()),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lait'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajouter au panier'));
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Mon panier'));
    await tester.pumpAndSettle();
    expect(find.text('Mon panier'), findsOneWidget);
    expect(find.text('12.00 DH'), findsOneWidget);
  });
}
