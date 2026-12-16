import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../data/sales_repository.dart';
import '../models/sale.dart';
import '../reports/ventas_report.dart';

/// Pantalla del informe de ventas. Recibe el repositorio desde fuera, así que
/// no sabe si los datos vienen del JSON o de una API.
class VentasScreen extends StatefulWidget {
  final SalesRepository repositorio;

  const VentasScreen({super.key, required this.repositorio});

  @override
  State<VentasScreen> createState() => _VentasScreenState();
}

class _VentasScreenState extends State<VentasScreen> {
  late Future<List<Sale>> _ventas;

  @override
  void initState() {
    super.initState();
    _ventas = widget.repositorio.obtenerVentas();
  }

  void _reintentar() {
    setState(() => _ventas = widget.repositorio.obtenerVentas());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Informe de ventas')),
      body: FutureBuilder<List<Sale>>(
        future: _ventas,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return Center(
              child: Semantics(
                label: 'Cargando las ventas',
                child: const CircularProgressIndicator(),
              ),
            );
          }
          if (snapshot.hasError) {
            return _Error(mensaje: '${snapshot.error}', onReintentar: _reintentar);
          }
          final ventas = snapshot.data!;
          return Column(
            children: [
              Semantics(
                liveRegion: true,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('${ventas.length} ventas en el informe'),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: PdfPreview(
                  build: (formato) => VentasReport(ventas: ventas).generar(formato),
                  pdfFileName: 'informe_ventas.pdf',
                  canChangeOrientation: false,
                  canDebug: false,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Error extends StatelessWidget {
  final String mensaje;
  final VoidCallback onReintentar;

  const _Error({required this.mensaje, required this.onReintentar});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 12),
            // liveRegion para que el lector de pantalla avise del error
            Semantics(
              liveRegion: true,
              child: Text('No se han podido cargar las ventas.\n$mensaje',
                  textAlign: TextAlign.center),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onReintentar,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
