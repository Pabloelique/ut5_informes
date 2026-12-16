import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'data/asset_sales_repository.dart';
import 'screens/menu_informes_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Cargo los datos de fechas en español antes de usar DateFormat con 'es_ES'
  await initializeDateFormatting('es_ES');
  Intl.defaultLocale = 'es_ES';
  runApp(const InformesApp());
}

class InformesApp extends StatelessWidget {
  const InformesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Informes UT5',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D5B)),
      ),
      // Delegados para que el selector de fechas y los textos salgan en español
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('es', 'ES')],
      locale: const Locale('es', 'ES'),
      // Aquí es donde cambiaría AssetSalesRepository por el de la API real
      home: MenuInformesScreen(repositorioVentas: AssetSalesRepository()),
    );
  }
}
