import "package:firebase_core/firebase_core.dart";
import "package:flutter/material.dart";
import "package:intl/date_symbol_data_local.dart";

import "app/app.dart";
import "app/theme/app_theme_controller.dart";
import "firebase_options.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await initializeDateFormatting("pt_BR", null);

  await AppThemeController.instance.load();

  runApp(const SmartcartApp());
}
