# Memoria · Actividad 2: informe de ventas agrupado

**Pablo Jiménez Jorquera · 2º DAM · Desarrollo de Interfaces**

## 1. Estructura del informe

- **Cabecera** (de la plantilla): título, periodo filtrado («Periodo: del 01/01/2027 al 31/01/2027» o «todas las ventas») y fecha de generación.
- **Gráfico de barras** con el importe sin IVA de cada categoría.
- **Un bloque por categoría**, ordenados de mayor a menor importe. Cada bloque tiene:
  - una barra verde con el nombre de la categoría;
  - la tabla de detalle con fecha, cliente, producto, unidades, precio e importe (los títulos se repiten si cambia de página);
  - la línea de subtotal con las líneas, las unidades y el importe.
- **Cuadro de totales:** categorías, líneas, unidades, base imponible, IVA (21 %) y total.
- **Pie** con «Página X de Y».

El gráfico va arriba porque es lo primero que quiere ver la dirección. Para el eje Y calculo valores redondos (`SalesSummary.escalaEjeY`), que van de 1, 2 o 5 por una potencia de 10. Si el máximo es 2.300 € sale 0, 500, 1.000... 2.500 €, en vez de números raros.

## 2. Cómo funciona la plantilla

`ReportTemplate` es una clase abstracta con el método `generar(PdfPageFormat)`. Ese método hace siempre lo mismo: carga las fuentes Roboto, crea el `MultiPage` con los márgenes y pone la cabecera y el pie. Lo único que cambia en cada informe son tres cosas abstractas:

```dart
String get title;
String get subtitle;
List<pw.Widget> buildContent();
```

`InventarioReport` y `VentasReport` heredan de la plantilla y solo implementan esas tres. Para el inventario, el subtítulo es la línea del filtro. Al refactorizarlo quité de `InventarioReport` su propio `generar`, `_cabecera` y `_pie`, que ahora están en la plantilla. Así, si quiero cambiar el pie o los márgenes, lo cambio en un solo sitio y se cambia en los dos informes.

## 3. Cómo cambiaría a una API real

La pantalla de ventas no sabe de dónde vienen los datos: recibe un `SalesRepository` (clase abstracta con `obtenerVentas()`). Ahora mismo le paso `AssetSalesRepository`, que lee `assets/data/ventas.json`.

Para usar la API haría lo siguiente:
1. Añadir el paquete `http`.
2. Crear `HttpSalesRepository implements SalesRepository`. En `obtenerVentas()` haría un `GET` a la URL, comprobaría el `statusCode` y haría `jsonDecode` del body y `Sale.fromJson` de cada elemento, igual que con el JSON.
3. Cambiar en `main.dart` `AssetSalesRepository()` por `HttpSalesRepository(...)`.

No habría que tocar ni el informe ni la pantalla, porque `fromJson` ya está preparado para la misma estructura que el JSON. Además es robusto: acepta números aunque vengan como texto («89,95») y, si falta un campo, lanza una `FormatException` diciendo cuál. Ese error lo muestra la pantalla con el botón de reintentar.

## 4. Lógica y pruebas

Los cálculos están en `SalesSummary` (`lib/logic/sales_summary.dart`), que es Dart puro y no importa nada de Flutter ni de pdf. Así los pruebo con `flutter test` sin generar el PDF:

1. Agrupación por categoría y orden de mayor a menor importe, con los subtotales de un grupo.
2. Base imponible, IVA del 21 % y total (redondeando a céntimos).
3. Filtro de fechas en el límite: una venta del 31/01 a las 18:30 entra y una del 01/02 a las 00:00 no.
4. Sin periodo devuelve todas las ventas.
5. Escala del eje Y con valores redondos.
6. `fromJson` con números en texto y con un campo que falta.

Para el filtro inclusivo comparo con el principio del día siguiente al último día elegido. `showDateRangePicker` devuelve la fecha final a las 00:00, así que si comparaba directamente con esa fecha se quedaban fuera las ventas de ese día.

## 5. Decisiones de accesibilidad

- Los botones «Elegir periodo» y «Quitar filtro» tienen icono y texto. «Quitar filtro» sale desactivado cuando no hay filtro.
- Debajo hay un texto con `liveRegion` que dice el periodo y cuántas ventas entran. El lector de pantalla lo anuncia al cambiar.
- Mientras carga, el indicador de progreso tiene la etiqueta «Cargando las ventas».
- Si falla la carga sale un mensaje (también con `liveRegion`) y un botón para reintentar, en vez de que la pantalla se quede en blanco.
- En el menú, los iconos son decorativos (`ExcludeSemantics`) y el lector lee el título y la descripción de cada informe. Cada opción es un `ListTile` dentro de una `Card`, así que el área de toque es grande.
- El selector de fechas sale en español gracias a `flutter_localizations`.

## 6. Problemas encontrados

<!-- RELLENAR con lo que te haya pasado de verdad. -->

## 7. Capturas

<!-- Pon aquí tus capturas: pantalla con un periodo elegido, resultado de flutter test y PDF en la vista previa. -->
