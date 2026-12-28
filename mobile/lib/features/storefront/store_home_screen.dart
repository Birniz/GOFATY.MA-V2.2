import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../core/network/gofaty_api.dart';
import '../../core/theme/gofaty_theme.dart';

class StoreHomeScreen extends StatefulWidget {
  const StoreHomeScreen({super.key});
  @override
  State<StoreHomeScreen> createState() => _StoreHomeScreenState();
}

class _StoreHomeScreenState extends State<StoreHomeScreen> {
  final _api = GofatyApi();
  late Future<List<GofatyProduct>> _products;
  late Future<List<GofatyCategory>> _categories;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _products = _api.products();
    _categories = _api.categories();
  }

  Future<void> _refresh() async {
    setState(_load);
    await Future.wait([_products, _categories]);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('gofaty', style: TextStyle(
            color: GofatyTheme.green, fontWeight: FontWeight.w900,
            letterSpacing: -1)),
          actions: const [IconButton(onPressed: null,
            icon: Icon(Icons.shopping_basket_outlined), tooltip: 'Panier')],
        ),
        body: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(padding: const EdgeInsets.all(18), children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(color: GofatyTheme.green,
                borderRadius: BorderRadius.circular(24)),
              child: const Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Le marché, simplement.', style: TextStyle(
                    color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text('Vos essentiels du quotidien, livrés chez vous.',
                    style: TextStyle(color: Colors.white)),
                ]),
            ),
            const SizedBox(height: 18),
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Rechercher un produit',
                prefixIcon: const Icon(Icons.search),
                filled: true, fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none)),
            ),
            const SizedBox(height: 18),
            Text('Catégories', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            FutureBuilder<List<GofatyCategory>>(
              future: _categories,
              builder: (context, s) {
                if (s.hasError) return const Text('Catégories indisponibles.');
                if (!s.hasData) return const LinearProgressIndicator();
                return Wrap(spacing: 8, runSpacing: 8,
                  children: s.data!.map((c) => Chip(label: Text(c.name))).toList());
              }),
            const SizedBox(height: 18),
            Text('Le marché', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            FutureBuilder<List<GofatyProduct>>(
              future: _products,
              builder: (context, s) {
                if (s.connectionState == ConnectionState.waiting) {
                  return const Padding(padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()));
                }
                if (s.hasError) return Column(children: [
                  const Text('Le marché est momentanément indisponible.'),
                  TextButton(onPressed: _refresh, child: const Text('Réessayer'))]);
                final list = (s.data ?? []).where((p) =>
                  p.name.toLowerCase().contains(_query.toLowerCase()) ||
                  (p.category ?? '').toLowerCase().contains(_query.toLowerCase())).toList();
                if (list.isEmpty) return const Text('Aucun produit trouvé.');
                return Column(children: list.map((p) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: SizedBox(width: 58, height: 58,
                      child: p.imageUrl == null
                        ? const Icon(Icons.shopping_basket_outlined)
                        : Image.network(p.imageUrl!, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported))),
                    title: Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                    subtitle: Text(p.category ?? 'Sélection Gofaty'),
                    trailing: Text('${p.price.toStringAsFixed(2)} DH',
                      style: const TextStyle(color: GofatyTheme.green,
                        fontWeight: FontWeight.bold)),
                  ),
                )).toList());
              }),
            const SizedBox(height: 12),
            Text('API : ${AppConfig.apiBaseUrl}',
              style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      );
}
