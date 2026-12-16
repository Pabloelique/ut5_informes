/// Línea de venta, tal como la devolvería la API (de momento sale de ventas.json).
class Sale {
  final int id;
  final DateTime fecha;
  final String cliente;
  final String producto;
  final String categoria;
  final int unidades;
  final double precioUnitario;

  const Sale({
    required this.id,
    required this.fecha,
    required this.cliente,
    required this.producto,
    required this.categoria,
    required this.unidades,
    required this.precioUnitario,
  });

  double get importe => unidades * precioUnitario;

  /// Lo hago "robusto": acepta números como int, double o String y si falta
  /// un campo obligatorio lanza FormatException diciendo cuál, en vez de petar
  /// con un error raro de tipos.
  factory Sale.fromJson(Map<String, dynamic> json) {
    T obligatorio<T>(String campo) {
      final valor = json[campo];
      if (valor == null) {
        throw FormatException('Falta el campo "$campo" en una venta');
      }
      return valor as T;
    }

    num numero(String campo) {
      final valor = obligatorio<Object>(campo);
      if (valor is num) return valor;
      final convertido = num.tryParse(valor.toString().replaceAll(',', '.'));
      if (convertido == null) {
        throw FormatException('El campo "$campo" no es un número: $valor');
      }
      return convertido;
    }

    final fecha = DateTime.tryParse(obligatorio<Object>('fecha').toString());
    if (fecha == null) {
      throw FormatException('Fecha no válida en la venta ${json['id']}');
    }

    return Sale(
      id: numero('id').toInt(),
      fecha: fecha,
      cliente: obligatorio<Object>('cliente').toString().trim(),
      producto: obligatorio<Object>('producto').toString().trim(),
      categoria: obligatorio<Object>('categoria').toString().trim(),
      unidades: numero('unidades').toInt(),
      precioUnitario: numero('precioUnitario').toDouble(),
    );
  }
}
