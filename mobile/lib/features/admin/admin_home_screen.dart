import 'package:flutter/material.dart';
import '../../core/network/gofaty_api.dart';
import '../../core/theme/gofaty_theme.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});
  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final _api = GofatyApi();
  late Future<_AdminData> _data;

  @override
  void initState() {
    super.initState();
    _data = _load();
  }

  Future<_AdminData> _load() async {
    final summary = await _api.adminSummary();
    final orders = await _api.adminOrders();
    return _AdminData(summary, orders);
  }

  Future<void> _refresh() async {
    setState(() => _data = _load());
    await _data;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Gofaty Admin'),
      backgroundColor: GofatyTheme.deepGreen, foregroundColor: Colors.white,
      actions: [IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh))]),
    body: FutureBuilder<_AdminData>(
      future: _data,
      builder: (context, s) {
        if (s.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (s.hasError) return Center(child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.lock_outline, size: 42),
            const SizedBox(height: 12),
            const Text('Connexion administrateur requise.',
              textAlign: TextAlign.center),
            const Text('Une session autorisée doit être ouverte avant l’accès aux opérations.',
              textAlign: TextAlign.center),
            TextButton(onPressed: _refresh, child: const Text('Réessayer')),
          ])));
        final d = s.data!;
        return RefreshIndicator(onRefresh: _refresh, child: ListView(
          padding: const EdgeInsets.all(18), children: [
            Text('Vue d’ensemble', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Wrap(spacing: 10, runSpacing: 10, children: [
              _Metric('Commandes', d.summary['orders']),
              _Metric('À traiter', d.summary['open_orders']),
              _Metric('Produits', d.summary['products']),
              _Metric('Boutiques', d.summary['shops']),
              _Metric('Zones', d.summary['zones']),
              _Metric('Contacts', d.summary['leads']),
            ]),
            const SizedBox(height: 22),
            Text('Commandes récentes', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            if (d.orders.isEmpty) const Text('Aucune commande à afficher.')
            else ...d.orders.take(30).map((o) => Card(child: ListTile(
              title: Text((o['order_ref'] ?? 'Commande #${o['id']}').toString()),
              subtitle: Text('${o['customer_name'] ?? 'Client'} · ${o['status'] ?? '—'}'),
              trailing: Text('${o['total'] ?? 0} DH',
                style: const TextStyle(color: GofatyTheme.green,
                  fontWeight: FontWeight.bold)),
            ))),
          ]));
      }),
  );
}

class _AdminData {
  const _AdminData(this.summary, this.orders);
  final Map<String, dynamic> summary;
  final List<Map<String, dynamic>> orders;
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value);
  final String label;
  final dynamic value;
  @override
  Widget build(BuildContext context) => SizedBox(width: 145,
    child: Card(child: Padding(padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text((value ?? 0).toString(), style: Theme.of(context).textTheme.headlineMedium?.copyWith(
          color: GofatyTheme.green, fontWeight: FontWeight.bold)),
        Text(label),
      ]))));
}
