/// Producto del almacén de la tienda de material informático.
class Product {
  final String codigo;
  final String nombre;
  final String categoria;
  final int stock;
  final double precioUnitario;
  final int stockMinimo;

  const Product({
    required this.codigo,
    required this.nombre,
    required this.categoria,
    required this.stock,
    required this.precioUnitario,
    required this.stockMinimo,
  });

  /// Lo considero stock bajo cuando hay menos unidades que el mínimo.
  bool get stockBajo => stock < stockMinimo;

  /// Valor del material almacenado de este producto (stock x precio).
  double get valorStock => stock * precioUnitario;
}
