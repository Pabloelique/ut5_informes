import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../logic/inventario.dart';
import '../models/product.dart';
import '../utils/formatos.dart';
import 'report_template.dart';

/// Informe de inventario (actividad 1), ahora hecho sobre la plantilla.
class InventarioReport extends ReportTemplate {
  final List<Product> productos; // ya vienen filtrados desde la pantalla
  final String? categoria;
  final bool soloStockBajo;

  InventarioReport({
    required this.productos,
    this.categoria,
    this.soloStockBajo = false,
  });

  @override
  String get title => 'Informe de inventario';

  // La línea del filtro la paso al subtítulo de la cabecera
  @override
  String get subtitle => textoFiltro(categoria, soloStockBajo);

  @override
  List<pw.Widget> buildContent() {
    return [
      // Si no hay productos pongo un mensaje en vez de una tabla vacía
      if (productos.isEmpty)
        pw.Container(
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(border: pw.Border.all()),
          child: pw.Text('Ningún producto cumple el filtro seleccionado.'),
        )
      else ...[
        _tabla(),
        pw.SizedBox(height: 4),
        pw.Text('En rojo claro: productos por debajo de su stock mínimo.',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
      ],
      pw.SizedBox(height: 16),
      _resumen(ResumenInventario.de(productos)),
    ];
  }

  // Esta es la tabla modificada. La versión base era un
  // TableHelper.fromTextArray con todo como texto, alineado a la izquierda y
  // sin colores (está en el historial de git). Lo he cambiado a pw.Table para
  // poder pintar cada fila según si el producto tiene stock bajo, porque con
  // fromTextArray solo podía decorar filas pares/impares o celdas sueltas.
  static const _colorCabecera = ReportTemplate.colorPrincipal;
  static const _rojoClaro = PdfColor.fromInt(0xFFFDE2E1);
  static const _columnasNumericas = {3, 4, 5, 6};

  pw.Widget _tabla() {
    const titulos = ['Código', 'Producto', 'Categoría', 'Stock', 'Mín.', 'Precio', 'Valor'];

    pw.Widget celda(String texto, int columna, {bool cabecera = false}) {
      return pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        // los números a la derecha para que se puedan comparar de un vistazo
        alignment: _columnasNumericas.contains(columna)
            ? pw.Alignment.centerRight
            : pw.Alignment.centerLeft,
        child: pw.Text(
          texto,
          style: cabecera
              ? pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 9)
              : const pw.TextStyle(fontSize: 9),
        ),
      );
    }

    final filas = <pw.TableRow>[
      // repeat: true -> se repite arriba si la tabla pasa a otra página
      pw.TableRow(
        repeat: true,
        decoration: const pw.BoxDecoration(color: _colorCabecera),
        children: [
          for (var i = 0; i < titulos.length; i++) celda(titulos[i], i, cabecera: true),
        ],
      ),
    ];

    for (final p in productos) {
      final valores = [
        p.codigo,
        p.nombre,
        p.categoria,
        '${p.stock}',
        '${p.stockMinimo}',
        formatoMoneda.format(p.precioUnitario),
        formatoMoneda.format(p.valorStock),
      ];
      filas.add(pw.TableRow(
        decoration: p.stockBajo ? const pw.BoxDecoration(color: _rojoClaro) : null,
        children: [for (var i = 0; i < valores.length; i++) celda(valores[i], i)],
      ));
    }

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
      columnWidths: const {
        0: pw.FixedColumnWidth(52),
        1: pw.FlexColumnWidth(3),
        2: pw.FlexColumnWidth(2),
        3: pw.FixedColumnWidth(36),
        4: pw.FixedColumnWidth(30),
        5: pw.FixedColumnWidth(58),
        6: pw.FixedColumnWidth(64),
      },
      children: filas,
    );
  }

  pw.Widget _resumen(ResumenInventario r) {
    pw.Widget fila(String texto, String valor) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [pw.Text(texto), pw.Text(valor, style: pw.TextStyle(fontWeight: pw.FontWeight.bold))],
        );

    return pw.Container(
      width: 260,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: ReportTemplate.colorSuave,
        border: pw.Border.all(color: ReportTemplate.colorPrincipal),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Resumen', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
          pw.SizedBox(height: 6),
          fila('Número de productos', '${r.numProductos}'),
          fila('Unidades totales', '${r.unidades}'),
          fila('Productos con stock bajo', '${r.numStockBajo}'),
          fila('Valor total del inventario', formatoMoneda.format(r.valorTotal)),
        ],
      ),
    );
  }
}
