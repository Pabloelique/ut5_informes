import '../models/sale.dart';

/// De dónde salen las ventas. La pantalla solo conoce esta clase abstracta,
/// así que para pasar a la API real solo hay que hacer otra implementación
/// (por ejemplo HttpSalesRepository) y pasársela a la pantalla.
abstract class SalesRepository {
  Future<List<Sale>> obtenerVentas();
}
