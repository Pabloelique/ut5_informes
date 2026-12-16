import 'package:flutter/material.dart';

import '../data/sales_repository.dart';
import 'inventario_screen.dart';
import 'ventas_screen.dart';

/// Menú desde el que se entra a los dos informes.
class MenuInformesScreen extends StatelessWidget {
  final SalesRepository repositorioVentas;

  const MenuInformesScreen({super.key, required this.repositorioVentas});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Informes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Elige un informe para verlo, imprimirlo o exportarlo en PDF.',
              style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          _OpcionInforme(
            icono: Icons.inventory_2_outlined,
            titulo: 'Inventario',
            descripcion: 'Productos del almacén con filtros y stock bajo',
            destino: (_) => const InventarioScreen(),
          ),
          _OpcionInforme(
            icono: Icons.bar_chart,
            titulo: 'Ventas por categoría',
            descripcion: 'Ventas agrupadas con gráfico y totales con IVA',
            destino: (_) => VentasScreen(repositorio: repositorioVentas),
          ),
        ],
      ),
    );
  }
}

class _OpcionInforme extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String descripcion;
  final WidgetBuilder destino;

  const _OpcionInforme({
    required this.icono,
    required this.titulo,
    required this.descripcion,
    required this.destino,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        // el icono es decorativo, el lector de pantalla ya lee el título
        leading: ExcludeSemantics(child: Icon(icono, size: 32)),
        title: Text(titulo),
        subtitle: Text(descripcion),
        trailing: const Icon(Icons.chevron_right),
        minVerticalPadding: 12,
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: destino)),
      ),
    );
  }
}
