import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;

/// Cargo las fuentes Roboto de los assets una sola vez.
/// Las fuentes que trae el PDF por defecto no sacan bien las tildes, la ñ ni el €.
class Fuentes {
  static pw.ThemeData? _tema;

  static Future<pw.ThemeData> tema() async {
    if (_tema != null) return _tema!;
    final normal = pw.Font.ttf(await rootBundle.load('assets/fonts/Roboto-Regular.ttf'));
    final negrita = pw.Font.ttf(await rootBundle.load('assets/fonts/Roboto-Bold.ttf'));
    _tema = pw.ThemeData.withFont(base: normal, bold: negrita);
    return _tema!;
  }
}
