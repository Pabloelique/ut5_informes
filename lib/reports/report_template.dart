import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../utils/formatos.dart';
import 'fuentes.dart';

/// Plantilla común de los informes. Aquí van las fuentes, los márgenes, la
/// cabecera y el pie, así no los repito en cada informe. Cada informe solo
/// tiene que decir su title, su subtitle y qué contenido lleva (buildContent).
abstract class ReportTemplate {
  static const colorPrincipal = PdfColor.fromInt(0xFF2E7D5B);
  static const colorSuave = PdfColor.fromInt(0xFFE3F1EA);
  static const margenes = pw.EdgeInsets.fromLTRB(36, 30, 36, 30);

  String get title;
  String get subtitle;
  List<pw.Widget> buildContent();

  Future<Uint8List> generar(PdfPageFormat formato) async {
    final tema = await Fuentes.tema();
    final generado = DateTime.now();
    final doc = pw.Document(title: title);

    doc.addPage(
      pw.MultiPage(
        pageFormat: formato,
        theme: tema,
        margin: margenes,
        header: (context) => _cabecera(generado),
        footer: (context) => _pie(context),
        build: (context) => buildContent(),
      ),
    );
    return doc.save();
  }

  pw.Widget _cabecera(DateTime generado) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 6),
      margin: const pw.EdgeInsets.only(bottom: 12),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: colorPrincipal, width: 1.5)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(title,
                    style: pw.TextStyle(
                        fontSize: 16, fontWeight: pw.FontWeight.bold, color: colorPrincipal)),
                pw.SizedBox(height: 2),
                pw.Text(subtitle, style: const pw.TextStyle(fontSize: 9)),
              ],
            ),
          ),
          pw.Text('Generado: ${formatoFechaHora.format(generado)}',
              style: const pw.TextStyle(fontSize: 9)),
        ],
      ),
    );
  }

  pw.Widget _pie(pw.Context context) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 8),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Tienda de material informático',
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
          pw.Text('Página ${context.pageNumber} de ${context.pagesCount}',
              style: const pw.TextStyle(fontSize: 9)),
        ],
      ),
    );
  }
}
