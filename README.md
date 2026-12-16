# UT5 · Informes PDF con Flutter

**Desarrollo de Interfaces (0488) · 2º DAM · Pablo Jiménez Jorquera**

App Flutter con un módulo de informes en PDF que se pueden ver dentro de la app, imprimir, compartir y guardar. Uso de ejemplo una tienda de material informático.

- **Actividad 1:** informe de inventario con filtros (categoría y solo stock bajo), valor del stock y totales.
- **Actividad 2:** informe de ventas agrupado por categoría, con filtro por periodo, gráfico de barras y totales con IVA. Los dos informes usan la misma plantilla (`ReportTemplate`).

## Cómo ejecutarlo

En el repo solo están `lib/`, `test/`, `assets/` y el `pubspec.yaml`. Las carpetas de cada plataforma (android, web, windows...) se generan con Flutter:

```bash
flutter create --project-name informes_ut5 .
flutter pub get
flutter test
flutter run
```

> En macOS, para que funcione el botón de imprimir hay que añadir `com.apple.security.print` como `true` en `macos/Runner/DebugProfile.entitlements` y en `Release.entitlements`.

## Estructura

```
lib/
├── main.dart                         # localización en español y menú inicial
├── models/        product.dart, sale.dart
├── data/          productos.dart (lista en memoria)
│                  sales_repository.dart (abstracta)
│                  asset_sales_repository.dart (lee assets/data/ventas.json)
├── logic/         inventario.dart (filtros y resumen del inventario)
│                  sales_summary.dart (agrupación, totales, IVA, filtro de fechas) -> Dart puro
├── reports/       report_template.dart (plantilla común)
│                  inventario_report.dart, ventas_report.dart, fuentes.dart
├── screens/       menu_informes_screen.dart, inventario_screen.dart, ventas_screen.dart
└── utils/         formatos.dart (moneda y fechas en es_ES)
assets/
├── fonts/         Roboto-Regular.ttf, Roboto-Bold.ttf (tildes, ñ y €)
└── data/          ventas.json
test/              sales_summary_test.dart, widget_test.dart
docs/              memorias de las dos actividades
entrega/           PDFs generados con la app
```

## Datos de prueba

- **Inventario:** 12 productos de 3 categorías (Periféricos, Componentes y Redes). Hay 4 por debajo de su stock mínimo.
- **Ventas:** 35 líneas de diciembre de 2026 a febrero de 2027, en 4 categorías. He metido a propósito una venta el 31/01/2027 a las 18:30 y otra el 01/01/2027 a las 00:00 para comprobar que el filtro de enero las incluye.

## Commits

Hay al menos un commit por requisito. La versión base de la tabla (`TableHelper.fromTextArray`) está en el commit del requisito 2 de la actividad 1, y la modificación en el del requisito 5. La etiqueta `act1-inventario` marca el final de la actividad 1 y `ut5-informes` la entrega final.
