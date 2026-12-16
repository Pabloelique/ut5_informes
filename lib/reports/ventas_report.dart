import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../logic/sales_summary.dart';
import '../models/sale.dart';
import '../utils/formatos.dart';
import 'report_template.dart';

/// Informe de ventas agrupado por categoría (actividad 2).
class VentasReport extends ReportTemplate {
  final List<Sale> ventas; // ya filtradas por periodo
  final DateTime? desde;
  final DateTime? hasta;

  VentasReport({required this.ventas, this.desde, this.hasta});

  @override
  String get title => 'Informe de ventas por categoría';

  @override
  String get subtitle => (desde == null || hasta == null)
      ? 'Periodo: todas las ventas'
      : 'Periodo: del ${formatoFecha.format(desde!)} al ${formatoFecha.format(hasta!)}';

  @override
  List<pw.Widget> buildContent() {
    if (ventas.isEmpty) {
      return [
        pw.Container(
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(border: pw.Border.all()),
          child: pw.Text('No hay ventas en el periodo seleccionado.'),
        ),
      ];
    }

    final resumen = SalesSummary.de(ventas);
    return [
      _grafico(resumen),
      pw.SizedBox(height: 18),
      for (final grupo in resumen.grupos) ..._grupo(grupo),
      pw.SizedBox(height: 8),
      _totales(resumen),
    ];
  }

  // ---------- gráfico ----------

  pw.Widget _grafico(SalesSummary r) {
    var categorias = r.grupos.map((g) => g.categoria).toList();
    // Si solo hay una categoría el eje X tendría un único valor y el gráfico
    // falla (no hay rango), así que le pongo un hueco vacío a cada lado.
    final desplazamiento = categorias.length == 1 ? 1 : 0;
    if (desplazamiento == 1) categorias = ['', categorias.first, ''];
    final maximo = r.grupos.map((g) => g.importe).reduce((a, b) => a > b ? a : b);
    // valores redondos para el eje Y (0, 500, 1.000...) en vez de los importes exactos
    final escala = SalesSummary.escalaEjeY(maximo);

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Importe por categoría (sin IVA)',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
        pw.SizedBox(height: 8),
        pw.SizedBox(
          height: 190,
          child: pw.Chart(
            grid: pw.CartesianGrid(
              xAxis: pw.FixedAxis.fromStrings(
                categorias,
                marginStart: 40,
                marginEnd: 40,
                ticks: true,
                textStyle: const pw.TextStyle(fontSize: 8.5),
              ),
              yAxis: pw.FixedAxis(
                escala,
                divisions: true,
                format: (v) => formatoMoneda.format(v).replaceAll(',00', ''),
                textStyle: const pw.TextStyle(fontSize: 8),
              ),
            ),
            datasets: [
              pw.BarDataSet(
                color: ReportTemplate.colorPrincipal,
                width: 34,
                data: [
                  for (var i = 0; i < r.grupos.length; i++)
                    pw.PointChartValue((i + desplazamiento).toDouble(), r.grupos[i].importe),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------- grupos ----------

  static const _columnasNumericas = {3, 4, 5};
  static const _estiloCelda = pw.TextStyle(fontSize: 8.5);

  List<pw.Widget> _grupo(GrupoCategoria grupo) {
    return [
      // cabecera del grupo
      pw.Container(
        alignment: pw.Alignment.centerLeft, // con alignment ocupa todo el ancho
        padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        color: ReportTemplate.colorPrincipal,
        child: pw.Text(grupo.categoria,
            style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold)),
      ),
      _tablaDetalle(grupo),
      // subtotal del grupo
      pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        color: ReportTemplate.colorSuave,
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('Subtotal ${grupo.categoria}: ${grupo.lineas} líneas · ${grupo.unidades} unidades',
                style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
            pw.Text(formatoMoneda.format(grupo.importe),
                style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
          ],
        ),
      ),
      pw.SizedBox(height: 14),
    ];
  }

  pw.Widget _tablaDetalle(GrupoCategoria grupo) {
    const titulos = ['Fecha', 'Cliente', 'Producto', 'Uds.', 'Precio', 'Importe'];

    pw.Widget celda(String texto, int columna, {bool cabecera = false}) => pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 2.5),
          alignment: _columnasNumericas.contains(columna)
              ? pw.Alignment.centerRight
              : pw.Alignment.centerLeft,
          child: pw.Text(texto,
              style: cabecera
                  ? pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold)
                  : _estiloCelda),
        );

    return pw.Table(
      border: const pw.TableBorder(
        horizontalInside: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
        bottom: pw.BorderSide(color: PdfColors.grey400, width: 0.5),
      ),
      columnWidths: const {
        0: pw.FixedColumnWidth(54),
        1: pw.FlexColumnWidth(2.2),
        2: pw.FlexColumnWidth(2.6),
        3: pw.FixedColumnWidth(30),
        4: pw.FixedColumnWidth(56),
        5: pw.FixedColumnWidth(62),
      },
      children: [
        pw.TableRow(
          repeat: true,
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [for (var i = 0; i < titulos.length; i++) celda(titulos[i], i, cabecera: true)],
        ),
        for (final v in grupo.ventas)
          pw.TableRow(children: [
            celda(formatoFecha.format(v.fecha), 0),
            celda(v.cliente, 1),
            celda(v.producto, 2),
            celda('${v.unidades}', 3),
            celda(formatoMoneda.format(v.precioUnitario), 4),
            celda(formatoMoneda.format(v.importe), 5),
          ]),
      ],
    );
  }

  // ---------- totales ----------

  pw.Widget _totales(SalesSummary r) {
    pw.Widget fila(String texto, String valor, {bool destacado = false}) {
      final estilo = pw.TextStyle(
        fontWeight: destacado ? pw.FontWeight.bold : pw.FontWeight.normal,
        fontSize: destacado ? 11 : 10,
      );
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [pw.Text(texto, style: estilo), pw.Text(valor, style: estilo)],
        ),
      );
    }

    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Container(
        width: 250,
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          color: ReportTemplate.colorSuave,
          border: pw.Border.all(color: ReportTemplate.colorPrincipal),
        ),
        child: pw.Column(children: [
          fila('Categorías', '${r.numCategorias}'),
          fila('Líneas de venta', '${r.lineas}'),
          fila('Unidades', '${r.unidades}'),
          pw.Divider(color: ReportTemplate.colorPrincipal, height: 8),
          fila('Base imponible', formatoMoneda.format(r.baseImponible)),
          fila('IVA (21 %)', formatoMoneda.format(r.iva)),
          fila('Total', formatoMoneda.format(r.total), destacado: true),
        ]),
      ),
    );
  }
}
