import 'package:gofaty_core/gofaty_core.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const GofatyStoreApp());

class GofatyStoreApp extends StatelessWidget {
  const GofatyStoreApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Gofaty', debugShowCheckedModeBanner: false,
    theme: GofatyTheme.light(), home: const StoreHome());
}

class StoreHome extends StatefulWidget {
  const StoreHome({super.key, this.api});
  final GofatyApi? api;
  @override
  State<StoreHome> createState() => _StoreHomeState();
}

class _StoreHomeState extends State<StoreHome> {
  late final GofatyApi api;
  final search = TextEditingController();
  late Future<List<Map<String, dynamic>>> products;
  late Future<List<Map<String, dynamic>>> categories;
  final Map<String, Map<String, dynamic>> cart = {};
  String query = '';
  String selectedCategory = 'Tout';

  @override
  void initState() {
    super.initState();
    api = widget.api ?? GofatyApi();
    products = api.products();
    categories = api.categories();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Future<void> refresh() async {
    setState(() {
      products = api.products();
      categories = api.categories();
    });
    await Future.wait([products, categories]);
  }

  String nameOf(Map<String, dynamic> p) =>
      '${p['name'] ?? p['title'] ?? 'Produit Gofaty'}';
  String categoryOf(Map<String, dynamic> p) =>
      '${p['category'] ?? p['category_name'] ?? ''}';
  double priceOf(Map<String, dynamic> p) =>
      (p['price'] as num?)?.toDouble() ??
      (p['sale_price'] as num?)?.toDouble() ?? 0;

  String? imageOf(Map<String, dynamic> p) {
    dynamic candidate = p['image_url'] ?? p['image'] ?? p['photo'];
    if (candidate is Map) {
      candidate = candidate['url'] ?? candidate['src'] ?? candidate['path'];
    }
    if ((candidate == null || candidate.toString().trim().isEmpty) &&
        p['images'] is List && (p['images'] as List).isNotEmpty) {
      candidate = (p['images'] as List).first;
      if (candidate is Map) {
        candidate = candidate['url'] ?? candidate['src'] ?? candidate['path'];
      }
    }
    if (candidate is! String || candidate.trim().isEmpty) return null;
    final value = candidate.trim();
    final parsed = Uri.tryParse(value);
    if (parsed != null && (parsed.scheme == 'http' || parsed.scheme == 'https')) {
      return value;
    }
    if (GofatyApi.baseUrl.isEmpty) return null;
    return Uri.parse(GofatyApi.baseUrl).resolve(value).toString();
  }

  void add(Map<String, dynamic> p) {
    final id = '${p['id'] ?? nameOf(p)}';
    setState(() {
      final old = cart[id];
      cart[id] = {'product': p, 'qty': (old?['qty'] as int? ?? 0) + 1};
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('${nameOf(p)} ajouté au panier'),
        duration: const Duration(milliseconds: 800)));
  }

  int get cartCount => cart.values.fold(0, (n, x) => n + (x['qty'] as int));
  double get cartTotal => cart.values.fold(0.0, (n, x) =>
    n + priceOf(x['product'] as Map<String, dynamic>) * (x['qty'] as int));

  void openCart() => Navigator.push(context, MaterialPageRoute(builder: (_) =>
    CartScreen(cart: cart, nameOf: nameOf, priceOf: priceOf,
      onChanged: (id, qty) => setState(() {
        if (qty <= 0) { cart.remove(id); } else if (cart.containsKey(id)) {
          cart[id]!['qty'] = qty;
        }
      }))));

  void openProduct(Map<String, dynamic> p) => Navigator.push(context,
    MaterialPageRoute(builder: (_) => ProductDetailScreen(
      product: p, name: nameOf(p), category: categoryOf(p),
      price: priceOf(p), imageUrl: imageOf(p), onAdd: () => add(p))));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('gofaty', style: TextStyle(
        color: GofatyTheme.green, fontSize: 28,
        fontWeight: FontWeight.w900, letterSpacing: -1)),
      actions: [
        IconButton(onPressed: refresh, tooltip: 'Actualiser',
          icon: const Icon(Icons.refresh_rounded)),
        Padding(padding: const EdgeInsets.only(right: 10),
          child: IconButton(onPressed: openCart, tooltip: 'Mon panier',
            icon: Badge(isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_bag_outlined)))),
      ]),
    body: RefreshIndicator(onRefresh: refresh, child: ListView(
      padding: const EdgeInsets.fromLTRB(16, 5, 16, 24), children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [GofatyTheme.deepGreen, GofatyTheme.green],
              begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(24)),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Le marché, simplement.', style: TextStyle(
                color: Colors.white, fontSize: 25, height: 1.1,
                fontWeight: FontWeight.w900)),
              SizedBox(height: 9),
              Text('Vos essentiels du quotidien, livrés chez vous.',
                style: TextStyle(color: Colors.white70)),
              SizedBox(height: 16),
              Row(children: [
                Icon(Icons.local_shipping_outlined,
                  color: GofatyTheme.lime, size: 19),
                SizedBox(width: 7),
                Text('Pratique  •  Proche  •  Gofaty',
                  style: TextStyle(color: GofatyTheme.lime,
                    fontWeight: FontWeight.w800)),
              ]),
            ]),
        ),
        const SizedBox(height: 17),
        TextField(controller: search,
          onChanged: (v) => setState(() => query = v.trim().toLowerCase()),
          decoration: InputDecoration(
            hintText: 'Rechercher dans le marché',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: query.isEmpty ? null : IconButton(
              onPressed: () { search.clear(); setState(() => query = ''); },
              icon: const Icon(Icons.close_rounded)),
            filled: true, fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none))),
        const SizedBox(height: 22),
        const _Heading(title: 'Catégories',
          subtitle: 'Tout ce qu’il vous faut, au même endroit'),
        const SizedBox(height: 11),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: categories, builder: (context, s) {
            if (s.hasError) return const Text('Catégories indisponibles.');
            if (!s.hasData) return const LinearProgressIndicator();
            final names = s.data!.map((c) => '${c['name'] ?? c['title'] ?? ''}')
              .where((v) => v.trim().isNotEmpty).toSet().toList();
            return SizedBox(height: 42, child: ListView(
              scrollDirection: Axis.horizontal,
              children: ['Tout', ...names].map((name) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(label: Text(name),
                  selected: selectedCategory == name,
                  onSelected: (_) => setState(() => selectedCategory = name),
                  selectedColor: GofatyTheme.lime,
                  backgroundColor: Colors.white, side: BorderSide.none,
                  labelStyle: TextStyle(fontWeight: FontWeight.w700,
                    color: selectedCategory == name
                      ? GofatyTheme.deepGreen : Colors.black87)),
              )).toList()));
          }),
        const SizedBox(height: 23),
        _Heading(title: selectedCategory == 'Tout'
          ? 'Le Marché' : selectedCategory,
          subtitle: 'Les essentiels de votre quotidien'),
        const SizedBox(height: 11),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: products, builder: (context, s) {
            if (s.connectionState == ConnectionState.waiting) {
              return const Padding(padding: EdgeInsets.all(30),
                child: Center(child: CircularProgressIndicator()));
            }
            if (s.hasError) return _Retry(onRetry: refresh);
            final rows = s.data!.where((p) {
              final words = '${nameOf(p)} ${categoryOf(p)}'.toLowerCase();
              final categoryMatch = selectedCategory == 'Tout' ||
                categoryOf(p).toLowerCase() == selectedCategory.toLowerCase();
              return words.contains(query) && categoryMatch;
            }).toList();
            if (rows.isEmpty) return const _Empty();
            return LayoutBuilder(builder: (context, box) {
              final columns = box.maxWidth > 620 ? 3 : 2;
              return GridView.builder(
                shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                itemCount: rows.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns, crossAxisSpacing: 11,
                  mainAxisSpacing: 11,
                  childAspectRatio: columns == 2 ? .72 : .78),
                itemBuilder: (context, i) {
                  final p = rows[i];
                  return _ProductCard(name: nameOf(p),
                    category: categoryOf(p), price: priceOf(p),
                    imageUrl: imageOf(p), onTap: () => openProduct(p),
                    onAdd: () => add(p));
                });
            });
          }),
        const SizedBox(height: 18),
        const Center(child: Text('Une expérience pensée au Maroc 🇲🇦',
          style: TextStyle(color: Colors.black54,
            fontWeight: FontWeight.w600))),
      ])),
    bottomNavigationBar: SafeArea(minimum: const EdgeInsets.fromLTRB(14, 7, 14, 10),
      child: FilledButton.icon(onPressed: openCart,
        icon: const Icon(Icons.shopping_bag_outlined),
        label: Text('Mon panier  •  $cartCount article(s)  •  '
          '${cartTotal.toStringAsFixed(2)} DH'),
        style: FilledButton.styleFrom(backgroundColor: GofatyTheme.green,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))))),
  );
}

class _Heading extends StatelessWidget {
  const _Heading({required this.title, required this.subtitle});
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(
        color: GofatyTheme.deepGreen, fontWeight: FontWeight.w900)),
      const SizedBox(height: 3),
      Text(subtitle, style: Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: Colors.black54)),
    ]);
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.name, required this.category,
    required this.price, required this.imageUrl,
    required this.onTap, required this.onAdd});
  final String name, category;
  final double price;
  final String? imageUrl;
  final VoidCallback onTap, onAdd;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
    child: InkWell(onTap: onTap, child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Container(width: double.infinity,
          color: const Color(0xFFF5F2E9),
          child: imageUrl == null ? const _ProductPlaceholder() :
            Image.network(imageUrl!, fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const _ProductPlaceholder()))),
        Padding(padding: const EdgeInsets.fromLTRB(10, 9, 8, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(category.isEmpty ? 'Sélection Gofaty' : category,
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.black54, fontSize: 11)),
            const SizedBox(height: 3),
            Text(name, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            const SizedBox(height: 7),
            Row(children: [
              Expanded(child: Text('${price.toStringAsFixed(2)} DH',
                style: const TextStyle(color: GofatyTheme.green,
                  fontWeight: FontWeight.w900))),
              InkWell(onTap: onAdd, borderRadius: BorderRadius.circular(20),
                child: const Padding(padding: EdgeInsets.all(3),
                  child: Icon(Icons.add_circle, color: GofatyTheme.green, size: 27))),
            ]),
          ])),
      ])),
  );
}

class _ProductPlaceholder extends StatelessWidget {
  const _ProductPlaceholder();
  @override
  Widget build(BuildContext context) => const Center(
    child: Icon(Icons.shopping_basket_outlined,
      size: 43, color: GofatyTheme.green));
}

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.product,
    required this.name, required this.category, required this.price,
    required this.imageUrl, required this.onAdd});
  final Map<String, dynamic> product;
  final String name, category;
  final double price;
  final String? imageUrl;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Détail du produit')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      ClipRRect(borderRadius: BorderRadius.circular(22),
        child: Container(height: 285, color: const Color(0xFFF5F2E9),
          child: imageUrl == null ? const _ProductPlaceholder() :
            Image.network(imageUrl!, fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const _ProductPlaceholder()))),
      const SizedBox(height: 20),
      Text(category, style: const TextStyle(color: GofatyTheme.green,
        fontWeight: FontWeight.w800)),
      const SizedBox(height: 7),
      Text(name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(
        color: GofatyTheme.deepGreen, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      Text('${price.toStringAsFixed(2)} DH', style: const TextStyle(
        fontSize: 24, color: GofatyTheme.green, fontWeight: FontWeight.w900)),
      if ('${product['description'] ?? ''}'.trim().isNotEmpty) ...[
        const SizedBox(height: 18), Text('${product['description']}'),
      ],
      const SizedBox(height: 24),
      FilledButton.icon(onPressed: onAdd,
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Ajouter au panier'),
        style: FilledButton.styleFrom(backgroundColor: GofatyTheme.green,
          padding: const EdgeInsets.symmetric(vertical: 15))),
      const SizedBox(height: 10),
      const Text('Disponibilité et livraison confirmées au moment de la commande.',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.black54, fontSize: 12)),
    ]),
  );
}

class CartScreen extends StatefulWidget {
  const CartScreen({super.key, required this.cart, required this.onChanged,
    required this.priceOf, required this.nameOf});
  final Map<String, Map<String, dynamic>> cart;
  final void Function(String id, int quantity) onChanged;
  final double Function(Map<String, dynamic>) priceOf;
  final String Function(Map<String, dynamic>) nameOf;
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    final items = widget.cart.entries.toList();
    final total = widget.cart.values.fold(0.0, (n, item) {
      final p = item['product'] as Map<String, dynamic>;
      return n + widget.priceOf(p) * (item['qty'] as int);
    });
    return Scaffold(appBar: AppBar(title: const Text('Mon panier')),
      body: items.isEmpty ? const Center(child: Text('Votre panier est vide.')) :
        ListView(padding: const EdgeInsets.all(16), children: [
          ...items.map((entry) {
            final p = entry.value['product'] as Map<String, dynamic>;
            final qty = entry.value['qty'] as int;
            final price = widget.priceOf(p);
            return Card(child: ListTile(
              title: Text(widget.nameOf(p)),
              subtitle: Text('${(price * qty).toStringAsFixed(2)} DH'),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(onPressed: () => setState(() =>
                  widget.onChanged(entry.key, qty - 1)),
                  icon: const Icon(Icons.remove_circle_outline)),
                Text('$qty'),
                IconButton(onPressed: () => setState(() =>
                  widget.onChanged(entry.key, qty + 1)),
                  icon: const Icon(Icons.add_circle_outline)),
              ])));
          }),
          const Divider(height: 28),
          ListTile(title: const Text('Sous-total',
            style: TextStyle(fontWeight: FontWeight.w800)),
            trailing: Text('${total.toStringAsFixed(2)} DH',
              style: const TextStyle(color: GofatyTheme.green,
                fontWeight: FontWeight.w900))),
          const SizedBox(height: 12),
          const Text('La commande en ligne est temporairement désactivée. '
            'Le serveur Gofaty est encore en mode test. Aucun paiement ni '
            'commande ne sera envoyé.',
            style: TextStyle(color: Colors.deepOrange)),
          const SizedBox(height: 12),
          const FilledButton(onPressed: null,
            child: Text('Commander bientôt — service en préparation')),
        ]));
  }
}

class _Retry extends StatelessWidget {
  const _Retry({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Column(children: [
    const Text('Impossible de charger le catalogue.'),
    TextButton(onPressed: onRetry, child: const Text('Réessayer')),
  ]);
}

class _Empty extends StatelessWidget {
  const _Empty();
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 34),
    child: Center(child: Column(children: [
      Icon(Icons.search_off_rounded, size: 38, color: Colors.black38),
      SizedBox(height: 8), Text('Aucun produit trouvé.'),
    ])));
}
