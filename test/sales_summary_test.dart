import 'package:flutter_test/flutter_test.dart';
import 'package:informes_ut5/logic/sales_summary.dart';
import 'package:informes_ut5/models/sale.dart';

Sale venta(String categoria, int unidades, double precio, DateTime fecha) => Sale(
      id: 0,
      fecha: fecha,
      cliente: 'Cliente',
      producto: 'Producto',
      categoria: categoria,
      unidades: unidades,
      precioUnitario: precio,
    );

void main() {
  final enero = DateTime(2027, 1, 10);

  test('agrupa por categoría y ordena los grupos de mayor a menor importe', () {
    final ventas = [
      venta('Redes', 2, 10, enero), // 20
      venta('Portátiles', 1, 700, enero), // 700
      venta('Redes', 1, 5, enero), // 5 -> Redes 25
      venta('Periféricos', 3, 50, enero), // 150
    ];

    final resumen = SalesSummary.de(ventas);

    expect(resumen.numCategorias, 3);
    expect(resumen.grupos.map((g) => g.categoria).toList(),
        ['Portátiles', 'Periféricos', 'Redes']);
    final redes = resumen.grupos.last;
    expect(redes.lineas, 2);
    expect(redes.unidades, 3);
    expect(redes.importe, closeTo(25, 0.001));
  });

  test('calcula base imponible, IVA del 21 % y total', () {
    final ventas = [
      venta('Componentes', 2, 72.40, enero), // 144.80
      venta('Redes', 3, 4.75, enero), // 14.25
    ];

    final resumen = SalesSummary.de(ventas);

    expect(resumen.lineas, 2);
    expect(resumen.unidades, 5);
    expect(resumen.baseImponible, closeTo(159.05, 0.001));
    expect(resumen.iva, closeTo(33.40, 0.001)); // 159.05 * 0.21 = 33.4005
    expect(resumen.total, closeTo(192.45, 0.001));
  });

  test('el filtro de fechas incluye el último día entero', () {
    final ventas = [
      venta('Redes', 1, 1, DateTime(2027, 1, 1, 0, 0)), // primer minuto: entra
      venta('Redes', 1, 1, DateTime(2027, 1, 31, 18, 30)), // último día 18:30: entra
      venta('Redes', 1, 1, DateTime(2027, 1, 31, 23, 59)), // entra
      venta('Redes', 1, 1, DateTime(2027, 2, 1, 0, 0)), // día siguiente: fuera
      venta('Redes', 1, 1, DateTime(2026, 12, 31, 23, 59)), // día anterior: fuera
    ];

    // showDateRangePicker devuelve las fechas a las 00:00
    final filtradas = SalesSummary.filtrarPorPeriodo(
      ventas,
      desde: DateTime(2027, 1, 1),
      hasta: DateTime(2027, 1, 31),
    );

    expect(filtradas.length, 3);
    expect(filtradas.any((v) => v.fecha == DateTime(2027, 1, 31, 18, 30)), isTrue);
  });

  test('sin periodo devuelve todas las ventas', () {
    final ventas = [venta('Redes', 1, 1, enero), venta('Redes', 1, 1, DateTime(2026, 12, 2))];
    expect(SalesSummary.filtrarPorPeriodo(ventas).length, 2);
  });

  test('la escala del eje Y usa valores redondos', () {
    expect(SalesSummary.escalaEjeY(2300), [0, 500, 1000, 1500, 2000, 2500]);
    expect(SalesSummary.escalaEjeY(87), [0, 20, 40, 60, 80, 100]);
  });

  test('fromJson acepta números en texto y avisa si falta un campo', () {
    final v = Sale.fromJson({
      'id': '7',
      'fecha': '2027-01-31T18:30:00',
      'cliente': 'Bar El Puerto',
      'producto': 'Router',
      'categoria': 'Redes',
      'unidades': 2,
      'precioUnitario': '89,95',
    });
    expect(v.id, 7);
    expect(v.importe, closeTo(179.90, 0.001));

    expect(() => Sale.fromJson({'id': 1}), throwsFormatException);
  });
}
