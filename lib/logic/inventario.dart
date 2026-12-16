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

/// Datos del cuadro de resumen del informe de inventario.
class ResumenInventario {
  final int numProductos;
  final int unidades;
  final int numStockBajo;
  final double valorTotal;

  ResumenInventario._(this.numProductos, this.unidades, this.numStockBajo, this.valorTotal);

  factory ResumenInventario.de(List<Product> lista) {
    var unidades = 0;
    var bajos = 0;
    var valor = 0.0;
    for (final p in lista) {
      unidades += p.stock;
      if (p.stockBajo) bajos++;
      valor += p.valorStock;
    }
    return ResumenInventario._(lista.length, unidades, bajos, valor);
  }
}
