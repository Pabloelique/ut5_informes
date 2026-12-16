import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../data/productos.dart';
import '../logic/inventario.dart';
import '../reports/inventario_report.dart';

/// Pantalla del informe de inventario: filtros arriba y el PDF debajo.
class InventarioScreen extends StatefulWidget {
  const InventarioScreen({super.key});

  @override
  State<InventarioScreen> createState() => _InventarioScreenState();
}

class _InventarioScreenState extends State<InventarioScreen> {
  String? _categoria; // null = Todas
  bool _soloStockBajo = false;

  @override
  Widget build(BuildContext context) {
    final filtrados = filtrarProductos(
      productos,
      categoria: _categoria,
      soloStockBajo: _soloStockBajo,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Informe de inventario')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: DropdownButtonFormField<String?>(
              value: _categoria,
              decoration: const InputDecoration(
                labelText: 'Categoría',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text('Todas')),
                for (final c in categoriasDe(productos))
                  DropdownMenuItem<String?>(value: c, child: Text(c)),
              ],
              onChanged: (valor) => setState(() => _categoria = valor),
            ),
          ),
          // SwitchListTile ya ocupa todo el ancho, así que el área de toque es grande
          SwitchListTile(
            title: const Text('Solo stock bajo'),
            value: _soloStockBajo,
            onChanged: (valor) => setState(() => _soloStockBajo = valor),
          ),
          // liveRegion hace que el lector de pantalla lo lea cuando cambia
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  filtrados.length == 1
                      ? 'Aparece 1 producto en el informe'
                      : 'Aparecen ${filtrados.length} productos en el informe',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
          ),
          const Divider(),
          Expanded(
            child: PdfPreview(
              // Con la key cambiando según el filtro me aseguro de que se regenera
              key: ValueKey('$_categoria-$_soloStockBajo'),
              build: (formato) => InventarioReport(
                productos: filtrados,
                categoria: _categoria,
                soloStockBajo: _soloStockBajo,
              ).generar(formato),
              pdfFileName: 'informe_inventario.pdf',
              canChangeOrientation: false,
              canDebug: false,
            ),
          ),
        ],
      ),
    );
  }
}
