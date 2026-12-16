import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../data/sales_repository.dart';
import '../logic/sales_summary.dart';
import '../models/sale.dart';
import '../reports/ventas_report.dart';
import '../utils/formatos.dart';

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
  DateTimeRange? _periodo; // null = todas las ventas

  @override
  void initState() {
    super.initState();
    _ventas = widget.repositorio.obtenerVentas();
  }

  void _reintentar() {
    setState(() => _ventas = widget.repositorio.obtenerVentas());
  }

  Future<void> _elegirPeriodo(List<Sale> ventas) async {
    // Limito el calendario a las fechas que hay en los datos
    final fechas = ventas.map((v) => v.fecha).toList()..sort();
    final primera = fechas.isEmpty ? DateTime(2026) : fechas.first;
    final ultima = fechas.isEmpty ? DateTime(2027, 12, 31) : fechas.last;

    final elegido = await showDateRangePicker(
      context: context,
      firstDate: DateTime(primera.year, primera.month, 1),
      lastDate: DateTime(ultima.year, ultima.month + 1, 0),
      initialDateRange: _periodo,
      locale: const Locale('es', 'ES'),
      helpText: 'Periodo del informe',
      saveText: 'Aplicar',
    );
    if (elegido != null) setState(() => _periodo = elegido);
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
          final todas = snapshot.data!;
          final ventas = SalesSummary.filtrarPorPeriodo(
            todas,
            desde: _periodo?.start,
            hasta: _periodo?.end,
          );
          final textoPeriodo = _periodo == null
              ? 'Todas las ventas'
              : 'Del ${formatoFecha.format(_periodo!.start)} al ${formatoFecha.format(_periodo!.end)}';

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () => _elegirPeriodo(todas),
                      icon: const Icon(Icons.date_range),
                      label: const Text('Elegir periodo'),
                    ),
                    OutlinedButton.icon(
                      // desactivado si no hay filtro puesto
                      onPressed: _periodo == null ? null : () => setState(() => _periodo = null),
                      icon: const Icon(Icons.filter_alt_off),
                      label: const Text('Quitar filtro'),
                    ),
                  ],
                ),
              ),
              Semantics(
                liveRegion: true,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('$textoPeriodo · ${ventas.length} ventas en el informe'),
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: PdfPreview(
                  key: ValueKey(_periodo),
                  build: (formato) => VentasReport(
                    ventas: ventas,
                    desde: _periodo?.start,
                    hasta: _periodo?.end,
                  ).generar(formato),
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
