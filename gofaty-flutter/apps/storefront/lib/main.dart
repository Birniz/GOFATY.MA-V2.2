import 'package:flutter/material.dart';
import 'package:gofaty_core/gofaty_core.dart';

void main() => runApp(const GofatyStoreApp());

class GofatyStoreApp extends StatelessWidget {
  const GofatyStoreApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Gofaty',
    debugShowCheckedModeBanner: false,
    theme: GofatyTheme.light(),
    home: const StoreHome(),
  );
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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('gofaty', style: TextStyle(
      color: GofatyTheme.green, fontWeight: FontWeight.w900, fontSize: 26))),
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
              trailing: Text('${p['price'] ?? 0} DH',
                style: const TextStyle(color: GofatyTheme.green,
                  fontWeight: FontWeight.bold)),
            ))).toList());
        }),
      ])),
  );
}
