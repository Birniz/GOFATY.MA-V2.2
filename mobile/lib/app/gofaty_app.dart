import 'package:flutter/material.dart';

import '../core/config/app_config.dart';
import '../core/theme/gofaty_theme.dart';
import '../features/admin/admin_home_screen.dart';
import '../features/storefront/store_home_screen.dart';

enum GofatyAppKind { storefront, admin }

class GofatyApp extends StatelessWidget {
  const GofatyApp({required this.appKind, super.key});

  final GofatyAppKind appKind;

  @override
  Widget build(BuildContext context) {
    final isAdmin = appKind == GofatyAppKind.admin;
    return MaterialApp(
      title: isAdmin ? 'Gofaty Admin' : 'Gofaty',
      debugShowCheckedModeBanner: false,
      theme: GofatyTheme.light(),
      home: isAdmin ? const AdminHomeScreen() : const StoreHomeScreen(),
      builder: (context, child) => Directionality(
        textDirection: AppConfig.isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
