import 'package:flutter/material.dart';

import '../../core/theme/gofaty_theme.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Gofaty Admin'),
          backgroundColor: GofatyTheme.deepGreen,
          foregroundColor: Colors.white,
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: const [
            Text('Espace opérations',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Accès réservé au personnel autorisé.'),
            SizedBox(height: 20),
            Text(
              'Base Flutter créée. Authentification sécurisée, rôles, '
              'tableau de bord, commandes et opérations seront intégrés '
              'après validation du contrat API mobile.',
            ),
          ],
        ),
      );
}
