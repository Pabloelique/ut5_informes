import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/sale.dart';
import 'sales_repository.dart';

/// Lee las ventas de assets/data/ventas.json, que simula la respuesta de la API.
class AssetSalesRepository implements SalesRepository {
  final AssetBundle bundle;
  final String ruta;

  AssetSalesRepository({AssetBundle? bundle, this.ruta = 'assets/data/ventas.json'})
      : bundle = bundle ?? rootBundle;

  @override
  Future<List<Sale>> obtenerVentas() async {
    final texto = await bundle.loadString(ruta);
    final datos = jsonDecode(texto);
    if (datos is! List) {
      throw const FormatException('ventas.json tiene que ser una lista de ventas');
    }
    return datos.map((e) => Sale.fromJson(e as Map<String, dynamic>)).toList();
  }
}
