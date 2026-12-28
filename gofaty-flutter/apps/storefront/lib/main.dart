import 'package:material_ui/material_ui.dart';
import 'package:gofaty_core/gofaty_core.dart';

void main() => runApp(const GofatyStoreApp());

class GofatyStoreApp extends StatelessWidget {
  const GofatyStoreApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Gofaty', debugShowCheckedModeBanner: false,
    theme: GofatyTheme.light(), home: const StoreHome());
}

class StoreHome extends StatefulWidget {
  const StoreHome({super.key});
  @override
  State<StoreHome> createState() => _StoreHomeState();
}

class _StoreHomeState extends State<StoreHome> {
  final api = GofatyApi();
  late Future<List<Map<String, dynamic>>> products;
  late Future<List<Map<String, dynamic>>> categories;
  final Map<String, Map<String, dynamic>> cart = {};
  String query = '';

  @override
  void initState() {
    super.initState();
    products = api.products();
    categories = api.categories();
  }

  Future<void> refresh() async {
    setState(() {
      products = api.products();
      categories = api.categories();
    });
    await Future.wait([products, categories]);
  }

  void add(Map<String, dynamic> product) {
    final id = '${product['id'] ?? product['name']}';
    setState(() {
      final current = cart[id];
      cart[id] = {
        'product': product,
        'qty': (current?['qty'] as int? ?? 0) + 1,
      };
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('${product['name']} ajouté au panier'),
      duration: const Duration(milliseconds: 900)));
  }

  int get cartCount => cart.values.fold(0, (n, item) => n + (item['qty'] as int));
  double get cartTotal => cart.values.fold(0.0, (n, item) =>
    n + ((item['product']['price'] as num?)?.toDouble() ?? 0) * (item['qty'] as int));

  void openCart() => Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => CartScreen(
      cart: cart,
      onChanged: (id, qty) => setState(() {
        if (qty <= 0) { cart.remove(id); }
        else { cart[id]!['qty'] = qty; }
      }),
    ),
  ));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('gofaty', style: TextStyle(color: GofatyTheme.green,
        fontWeight: FontWeight.w900, fontSize: 26)),
      actions: [
        Padding(padding: const EdgeInsets.only(right: 14),
          child: TextButton.icon(
            onPressed: openCart,
            icon: const Icon(Icons.shopping_basket_outlined),
            label: Text('Panier ($cartCount)'),
          )),
      ]),
    body: RefreshIndicator(onRefresh: refresh, child: ListView(
      padding: const EdgeInsets.all(18), children: [
        Container(padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(color: GofatyTheme.green,
            borderRadius: BorderRadius.circular(24)),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Le marché, simplement.', style: TextStyle(color: Colors.white,
                fontSize: 24, fontWeight: FontWeight.bold)),
              SizedBox(height: 6),
              Text('Vos essentiels du quotidien, livrés chez vous.',
                style: TextStyle(color: Colors.white)),
            ])),
        const SizedBox(height: 16),
        TextField(onChanged: (v) => setState(() => query = v),
          decoration: InputDecoration(hintText: 'Rechercher un produit',
            prefixIcon: const Icon(Icons.search), filled: true,
            fillColor: Colors.white, border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none))),
        const SizedBox(height: 20),
        Text('Catégories', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        FutureBuilder(future: categories, builder: (context, s) {
          if (s.hasError) return const Text('Catégories momentanément indisponibles.');
          if (!s.hasData) return const LinearProgressIndicator();
          return Wrap(spacing: 8, children: s.data!
            .map((c) => Chip(label: Text('${c['name'] ?? ''}'))).toList());
        }),
        const SizedBox(height: 20),
        Text('Le Marché', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        FutureBuilder(future: products, builder: (context, s) {
          if (s.connectionState == ConnectionState.waiting) {
            return const Center(child: Padding(padding: EdgeInsets.all(24),
              child: CircularProgressIndicator()));
          }
          if (s.hasError) return Column(children: [
            const Text('Impossible de charger le catalogue.'),
            TextButton(onPressed: refresh, child: const Text('Réessayer'))]);
          final rows = s.data!.where((p) =>
            '${p['name'] ?? ''}'.toLowerCase().contains(query.toLowerCase())).toList();
          if (rows.isEmpty) return const Text('Aucun produit trouvé.');
          return Column(children: rows.map((p) => Card(
            child: ListTile(
              leading: const CircleAvatar(backgroundColor: GofatyTheme.cream,
                child: Icon(Icons.shopping_basket_outlined, color: GofatyTheme.green)),
              title: Text('${p['name'] ?? 'Produit'}'),
              subtitle: Text('${p['category'] ?? 'Sélection Gofaty'}'),
              trailing: Column(mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('${p['price'] ?? 0} DH', style: const TextStyle(
                    color: GofatyTheme.green, fontWeight: FontWeight.bold)),
                  InkWell(onTap: () => add(p),
                    child: const Icon(Icons.add_circle, color: GofatyTheme.green)),
                ]),
            ))).toList());
        }),
      ])),
    bottomNavigationBar: SafeArea(child: Padding(
      padding: const EdgeInsets.all(12),
      child: FilledButton.icon(
        onPressed: openCart,
        icon: const Icon(Icons.shopping_basket_outlined),
        label: Text('Voir le panier • $cartCount article(s) • ${cartTotal.toStringAsFixed(2)} DH'),
      ))),
  );
}

class CartScreen extends StatefulWidget {
  const CartScreen({super.key, required this.cart, required this.onChanged});
  final Map<String, Map<String, dynamic>> cart;
  final void Function(String id, int quantity) onChanged;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    final items = widget.cart.entries.toList();
    final total = widget.cart.values.fold(0.0, (n, item) =>
      n + ((item['product']['price'] as num?)?.toDouble() ?? 0) * (item['qty'] as int));
    return Scaffold(
      appBar: AppBar(title: const Text('Mon panier')),
      body: items.isEmpty
        ? const Center(child: Text('Votre panier est vide.'))
        : ListView(padding: const EdgeInsets.all(16), children: [
          ...items.map((entry) {
            final product = entry.value['product'] as Map<String, dynamic>;
            final qty = entry.value['qty'] as int;
            final price = (product['price'] as num?)?.toDouble() ?? 0;
            return Card(child: ListTile(
              title: Text('${product['name'] ?? 'Produit'}'),
              subtitle: Text('${(price * qty).toStringAsFixed(2)} DH'),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(onPressed: () => setState(() =>
                  widget.onChanged(entry.key, qty - 1)),
                  icon: const Icon(Icons.remove_circle_outline)),
                Text('$qty'),
                IconButton(onPressed: () => setState(() =>
                  widget.onChanged(entry.key, qty + 1)),
                  icon: const Icon(Icons.add_circle_outline)),
              ]),
            ));
          }),
          const Divider(height: 28),
          ListTile(title: const Text('Sous-total'),
            trailing: Text('${total.toStringAsFixed(2)} DH',
              style: const TextStyle(fontWeight: FontWeight.bold))),
          const SizedBox(height: 12),
          const Text('La commande en ligne est temporairement désactivée. '
            'Le serveur Gofaty est encore en mode test. Aucun paiement ni commande ne sera envoyé.',
            style: TextStyle(color: Colors.deepOrange)),
          const SizedBox(height: 12),
          const FilledButton(
            onPressed: null,
            child: Text('Commander bientôt — service en préparation'),
          ),
        ]),
    );
  }
}
