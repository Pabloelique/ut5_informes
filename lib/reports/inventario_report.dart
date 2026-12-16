import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../logic/inventario.dart';
import '../models/product.dart';
import '../utils/formatos.dart';
import 'fuentes.dart';

/// Informe de inventario (actividad 1).
class InventarioReport {
  final List<Product> productos; // ya vienen filtrados desde la pantalla
  final String? categoria;
  final bool soloStockBajo;

  InventarioReport({
    required this.productos,
    this.categoria,
    this.soloStockBajo = false,
  });

  Future<Uint8List> generar(PdfPageFormat formato) async {
    final tema = await Fuentes.tema();
    final generado = DateTime.now();
    final doc = pw.Document(title: 'Informe de inventario');

    // MultiPage reparte el contenido en varias páginas y repite header y footer
    doc.addPage(
      pw.MultiPage(
        pageFormat: formato,
        theme: tema,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => _cabecera(generado),
        footer: (context) => _pie(context),
        build: (context) => [
          pw.Text(textoFiltro(categoria, soloStockBajo)),
          pw.SizedBox(height: 10),
          // Si no hay productos pongo un mensaje en vez de una tabla vacía
          if (productos.isEmpty)
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(border: pw.Border.all()),
              child: pw.Text('Ningún producto cumple el filtro seleccionado.'),
            )
          else
            _tabla(),
          pw.SizedBox(height: 16),
          _resumen(ResumenInventario.de(productos)),
        ],
      ),
    );
    return doc.save();
  }

  pw.Widget _cabecera(DateTime generado) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 6),
      margin: const pw.EdgeInsets.only(bottom: 10),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(width: 1)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Informe de inventario',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.Text('Generado: ${formatoFechaHora.format(generado)}'),
        ],
      ),
    );
  }

  pw.Widget _pie(pw.Context context) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      margin: const pw.EdgeInsets.only(top: 8),
      child: pw.Text('Página ${context.pageNumber} de ${context.pagesCount}',
          style: const pw.TextStyle(fontSize: 9)),
    );
  }

  // Versión base de la tabla, sacada tal cual del ejemplo de la documentación
  // del paquete pdf (TableHelper.fromTextArray). headerCount: 1 hace que la
  // fila de títulos se repita si la tabla salta de página.
  pw.Widget _tabla() {
    return pw.TableHelper.fromTextArray(
      headerCount: 1,
      headers: ['Código', 'Producto', 'Categoría', 'Stock', 'Mínimo', 'Precio', 'Valor'],
      data: productos
          .map((p) => [
                p.codigo,
                p.nombre,
                p.categoria,
                p.stock.toString(),
                p.stockMinimo.toString(),
                p.precioUnitario.toString(),
                p.valorStock.toStringAsFixed(2),
              ])
          .toList(),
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
      decoration: pw.BoxDecoration(border: pw.Border.all()),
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
