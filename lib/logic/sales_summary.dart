import 'dart:math' as math;

import '../models/sale.dart';

// Todo esto es Dart puro (no importa nada de Flutter ni del pdf) para poder
// probarlo con flutter test sin tener que generar el PDF.

/// Ventas de una categoría con su subtotal.
class GrupoCategoria {
  final String categoria;
  final List<Sale> ventas;

  GrupoCategoria(this.categoria, this.ventas);

  int get lineas => ventas.length;
  int get unidades => ventas.fold(0, (suma, v) => suma + v.unidades);
  double get importe => ventas.fold(0.0, (suma, v) => suma + v.importe);
}

class SalesSummary {
  static const double tipoIva = 0.21;

  /// Grupos ordenados de mayor a menor importe.
  final List<GrupoCategoria> grupos;

  SalesSummary._(this.grupos);

  factory SalesSummary.de(List<Sale> ventas) {
    final porCategoria = <String, List<Sale>>{};
    for (final v in ventas) {
      porCategoria.putIfAbsent(v.categoria, () => []).add(v);
    }
    final grupos = porCategoria.entries.map((e) {
      // dentro de cada grupo las pongo por fecha
      final lista = [...e.value]..sort((a, b) => a.fecha.compareTo(b.fecha));
      return GrupoCategoria(e.key, lista);
    }).toList()
      ..sort((a, b) => b.importe.compareTo(a.importe));
    return SalesSummary._(grupos);
  }

  int get numCategorias => grupos.length;
  int get lineas => grupos.fold(0, (s, g) => s + g.lineas);
  int get unidades => grupos.fold(0, (s, g) => s + g.unidades);
  double get baseImponible => _redondear(grupos.fold(0.0, (s, g) => s + g.importe));
  double get iva => _redondear(baseImponible * tipoIva);
  double get total => _redondear(baseImponible + iva);

  // Redondeo a céntimos para que no salgan cosas como 0.30000000000000004
  static double _redondear(double valor) => (valor * 100).roundToDouble() / 100;

  /// Filtro por periodo. Es inclusivo: el día "hasta" entra entero, por eso
  /// comparo con el principio del día siguiente (si no, una venta del último
  /// día a las 18:30 se quedaba fuera porque la fecha del picker es a las 00:00).
  static List<Sale> filtrarPorPeriodo(List<Sale> ventas, {DateTime? desde, DateTime? hasta}) {
    final inicio = desde == null ? null : DateTime(desde.year, desde.month, desde.day);
    final finExclusivo = hasta == null ? null : DateTime(hasta.year, hasta.month, hasta.day + 1);
    return ventas.where((v) {
      if (inicio != null && v.fecha.isBefore(inicio)) return false;
      if (finExclusivo != null && !v.fecha.isBefore(finExclusivo)) return false;
      return true;
    }).toList();
  }

  /// Valores redondos para el eje Y del gráfico (0, 500, 1000...).
  /// Busco un paso de 1, 2 o 5 por una potencia de 10 para unas 5 divisiones.
  static List<double> escalaEjeY(double maximo, {int divisiones = 5}) {
    if (maximo <= 0) return [0, 1];
    final pasoBruto = maximo / divisiones;
    final potencia = math.pow(10, (math.log(pasoBruto) / math.ln10).floor()).toDouble();
    var paso = potencia;
    for (final m in [1, 2, 5, 10]) {
      paso = m * potencia;
      if (paso >= pasoBruto) break;
    }
    final valores = <double>[];
    for (var v = 0.0; v < maximo + paso; v += paso) {
      valores.add(v);
      if (v >= maximo) break;
    }
    return valores;
  }
}
