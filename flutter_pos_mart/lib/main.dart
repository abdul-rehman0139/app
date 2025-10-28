import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'routes.dart';
import 'src/db/app_database.dart';
import 'src/services/auth_service.dart';
import 'src/services/printer_service.dart';
import 'src/services/barcode_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDatabase.instance.init();
  runApp(const POSMartApp());
}

class POSMartApp extends StatelessWidget {
  const POSMartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: AppDatabase.instance),
        ChangeNotifierProvider<AuthService>(
          create: (_) => AuthService(db: AppDatabase.instance),
        ),
        Provider<PrinterService>(create: (_) => PrinterService()),
        Provider<BarcodeService>(create: (_) => BarcodeService()),
      ],
      child: MaterialApp(
        title: 'POS Mart',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        initialRoute: AppRoutes.login,
        routes: AppRoutes.routes,
      ),
    );
  }
}
