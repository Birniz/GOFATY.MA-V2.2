import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/gofaty_theme.dart';

class StoreHomeScreen extends StatelessWidget {
  const StoreHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text(
            'gofaty',
            style: TextStyle(
              color: GofatyTheme.green,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
          actions: const [
            IconButton(
              onPressed: null,
              icon: Icon(Icons.shopping_basket_outlined),
              tooltip: 'Panier',
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: GofatyTheme.green,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Le marché, simplement.',
                      style: TextStyle(color: Colors.white, fontSize: 23,
                          fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text('Vos essentiels du quotidien, livrés chez vous.',
                      style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Bienvenue sur Gofaty',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('API : ${AppConfig.apiBaseUrl}',
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 16),
            const Text(
              'Base Flutter créée. Les écrans catalogue, recherche, panier, '
              'commande COD et compte client seront intégrés par phases.',
            ),
          ],
        ),
      );
}
