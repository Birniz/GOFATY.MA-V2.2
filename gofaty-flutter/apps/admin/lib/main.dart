import 'package:gofaty_core/gofaty_core.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const GofatyAdminApp());

class GofatyAdminApp extends StatelessWidget {
  const GofatyAdminApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Gofaty Admin',
    debugShowCheckedModeBanner: false,
    theme: GofatyTheme.light(),
    home: const AdminHome(),
  );
}

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});
  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  final api = GofatyApi();
  late Future<_AdminSnapshot> snapshot;

  @override
  void initState() {
    super.initState();
    snapshot = load();
  }

  Future<_AdminSnapshot> load() async {
    final summary = await api.adminSummary();
    final orders = await api.adminOrders();
    return _AdminSnapshot(summary, orders);
  }

  Future<void> refresh() async {
    setState(() => snapshot = load());
    await snapshot;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Gofaty Admin'),
      backgroundColor: GofatyTheme.deepGreen, foregroundColor: Colors.white,
      actions: [IconButton(onPressed: refresh, icon: const Icon(Icons.refresh))]),
    body: FutureBuilder<_AdminSnapshot>(future: snapshot, builder: (context, s) {
      if (s.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }
      if (s.hasError) {
        return const Center(child: Padding(
          padding: EdgeInsets.all(24), child: Text(
            'Accès opérations indisponible. Authentification administrateur requise.')));
      }
      final d = s.data!;
      return RefreshIndicator(onRefresh: refresh, child: ListView(
        padding: const EdgeInsets.all(18), children: [
          Text('Vue d’ensemble', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Wrap(spacing: 10, runSpacing: 10, children: [
            _Metric('Commandes', d.summary['orders']),
            _Metric('À traiter', d.summary['open_orders']),
            _Metric('Produits', d.summary['products']),
            _Metric('Boutiques', d.summary['shops']),
            _Metric('Zones', d.summary['zones']),
          ]),
          const SizedBox(height: 20),
          Text('Commandes récentes', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (d.orders.isEmpty) {
            const Text('Aucune commande.')
          } else {
            ...d.orders.take(30).map((o) => Card(child: ListTile(
              title: Text('${o['order_ref'] ?? 'Commande #${o['id']}'}'),
              subtitle: Text('${o['customer_name'] ?? 'Client'} · ${o['status'] ?? ''}'),
              trailing: Text('${o['total'] ?? 0} DH')))),
          }
        ]));
    }),
  );
}

class _AdminSnapshot {
  const _AdminSnapshot(this.summary, this.orders);
  final Map<String, dynamic> summary;
  final List<Map<String, dynamic>> orders;
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value);
  final String label;
  final dynamic value;
  @override
  Widget build(BuildContext context) => SizedBox(width: 145, child: Card(
    child: Padding(padding: const EdgeInsets.all(14), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${value ?? 0}', style: Theme.of(context).textTheme.headlineMedium
          ?.copyWith(color: GofatyTheme.green, fontWeight: FontWeight.bold)),
        Text(label),
      ]))));
}
