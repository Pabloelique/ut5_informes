import 'package:intl/intl.dart';

// Formatos en español que uso en los informes y en las pantallas.
final NumberFormat formatoMoneda =
    NumberFormat.currency(locale: 'es_ES', symbol: '€', decimalDigits: 2);
final DateFormat formatoFechaHora = DateFormat('dd/MM/yyyy HH:mm', 'es_ES');
final DateFormat formatoFecha = DateFormat('dd/MM/yyyy', 'es_ES');
