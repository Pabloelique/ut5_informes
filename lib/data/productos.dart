import '../models/product.dart';

// Lista en memoria con los productos del almacén (12 productos, 3 categorías).
// Algunos los he dejado por debajo del mínimo a propósito para probar el filtro.
const List<Product> productos = [
  Product(codigo: 'PER-001', nombre: 'Teclado mecánico TKL', categoria: 'Periféricos', stock: 14, precioUnitario: 59.90, stockMinimo: 5),
  Product(codigo: 'PER-002', nombre: 'Ratón inalámbrico', categoria: 'Periféricos', stock: 3, precioUnitario: 24.50, stockMinimo: 8),
  Product(codigo: 'PER-003', nombre: 'Monitor 27" QHD', categoria: 'Periféricos', stock: 6, precioUnitario: 279.00, stockMinimo: 4),
  Product(codigo: 'PER-004', nombre: 'Webcam Full HD', categoria: 'Periféricos', stock: 2, precioUnitario: 45.99, stockMinimo: 5),
  Product(codigo: 'COM-001', nombre: 'Tarjeta gráfica RTX 4060', categoria: 'Componentes', stock: 4, precioUnitario: 319.00, stockMinimo: 3),
  Product(codigo: 'COM-002', nombre: 'SSD NVMe 1 TB', categoria: 'Componentes', stock: 25, precioUnitario: 72.40, stockMinimo: 10),
  Product(codigo: 'COM-003', nombre: 'Memoria RAM DDR5 32 GB', categoria: 'Componentes', stock: 7, precioUnitario: 104.90, stockMinimo: 8),
  Product(codigo: 'COM-004', nombre: 'Fuente 750 W 80+ Gold', categoria: 'Componentes', stock: 9, precioUnitario: 96.00, stockMinimo: 4),
  Product(codigo: 'RED-001', nombre: 'Router Wi-Fi 6', categoria: 'Redes', stock: 11, precioUnitario: 89.95, stockMinimo: 5),
  Product(codigo: 'RED-002', nombre: 'Switch 8 puertos gigabit', categoria: 'Redes', stock: 1, precioUnitario: 34.20, stockMinimo: 4),
  Product(codigo: 'RED-003', nombre: 'Cable de red Cat6 (3 m)', categoria: 'Redes', stock: 60, precioUnitario: 4.75, stockMinimo: 20),
  Product(codigo: 'RED-004', nombre: 'Punto de acceso PoE', categoria: 'Redes', stock: 5, precioUnitario: 119.00, stockMinimo: 2),
];

/// Las categorías sin repetir, para el desplegable del filtro.
List<String> categoriasDe(List<Product> lista) {
  final categorias = lista.map((p) => p.categoria).toSet().toList();
  categorias.sort();
  return categorias;
}
