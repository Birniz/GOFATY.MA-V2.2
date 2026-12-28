import 'package:flutter/widgets.dart';
import 'package:gofaty_mobile/app/gofaty_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GofatyApp(appKind: GofatyAppKind.storefront));
}
