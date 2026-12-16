import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informes_ut5/data/sales_repository.dart';
import 'package:informes_ut5/models/sale.dart';
import 'package:informes_ut5/screens/menu_informes_screen.dart';

// Repositorio falso para no depender del JSON en la prueba
class RepositorioFalso implements SalesRepository {
  @override
  Future<List<Sale>> obtenerVentas() async => [];
}

void main() {
  testWidgets('el menú muestra los dos informes', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: MenuInformesScreen(repositorioVentas: RepositorioFalso()),
    ));

    expect(find.text('Inventario'), findsOneWidget);
    expect(find.text('Ventas por categoría'), findsOneWidget);
  });
}
