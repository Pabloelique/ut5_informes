import '../models/product.dart';

/// Aplica los dos filtros del informe. Si categoria es null son "Todas".
List<Product> filtrarProductos(
  List<Product> lista, {
  String? categoria,
  bool soloStockBajo = false,
}) {
  return lista.where((p) {
    final cumpleCategoria = categoria == null || p.categoria == categoria;
    final cumpleStock = !soloStockBajo || p.stockBajo;
    return cumpleCategoria && cumpleStock;
  }).toList();
}

/// Texto con el filtro aplicado, para ponerlo en el PDF.
String textoFiltro(String? categoria, bool soloStockBajo) {
  final cat = categoria ?? 'Todas';
  final stock = soloStockBajo ? 'sí' : 'no';
  return 'Filtro aplicado: categoría $cat · solo stock bajo: $stock';
}
