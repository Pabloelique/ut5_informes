# Memoria · Actividad 1: informe de inventario

**Pablo Jiménez Jorquera · 2º DAM · Desarrollo de Interfaces**

## 1. Decisiones de diseño del informe

He organizado el informe en cinco partes, como pide el enunciado:

1. **Cabecera:** se repite en todas las páginas porque uso `MultiPage` con `header`. Lleva el título y la fecha y hora de generación.
2. **Línea del filtro:** dice qué categoría está elegida y si está activado «solo stock bajo». En la versión final va como subtítulo de la cabecera (ver actividad 2), así se ve en todas las páginas.
3. **Detalle:** una tabla con código, producto, categoría, stock, mínimo, precio y valor. La fila de títulos se repite si la tabla pasa de página.
4. **Resumen:** un cuadro al final con el número de productos, las unidades, los productos con stock bajo y el valor total.
5. **Pie:** con «Página X de Y» (`context.pageNumber` y `context.pagesCount`).

Si ningún producto cumple el filtro, en vez de la tabla sale un recuadro con el mensaje «Ningún producto cumple el filtro seleccionado.».

He puesto las fuentes Roboto porque con las que trae el paquete `pdf` por defecto no salían bien las tildes ni el símbolo €. El color verde es el mismo que el `seedColor` de la app, para que el PDF y la app tengan el mismo estilo.

Los filtros y los cálculos están separados del PDF, en `lib/logic/inventario.dart`. Así la pantalla puede usar los mismos datos para decir cuántos productos aparecen.

## 2. Cambios en el código del informe (requisito 5)

Empecé con la tabla del ejemplo de la documentación (`pw.TableHelper.fromTextArray`), que está en el commit del requisito 2. Con esa versión todo salía como texto plano, alineado a la izquierda y con los precios como `59.9`.

Los cambios que hice fueron estos:

| Cambio | Por qué |
|---|---|
| Paso de `fromTextArray` a un `pw.Table` hecho a mano con `pw.TableRow` | `fromTextArray` solo deja decorar filas pares/impares o celdas sueltas, y yo quería pintar la fila entera según si el producto tiene stock bajo. Con `TableRow` le pongo `decoration` a cada fila. |
| Filas con stock bajo en rojo claro (`#FDE2E1`) | Para ver de un vistazo qué hay que reponer. Elegí un rojo muy suave para que el texto negro se siga leyendo bien, y añadí una leyenda debajo de la tabla. |
| Columnas numéricas alineadas a la derecha | Para comparar cantidades e importes, porque las unidades y los decimales quedan uno encima del otro. |
| Formato de moneda con `NumberFormat.currency(locale: 'es_ES')` | Sale `1.234,50 €` en vez de `1234.5`. |
| `repeat: true` en la fila de títulos | Para que se repita al saltar de página, igual que hacía `headerCount: 1` en la versión base. |
| Cabecera de la tabla en verde con texto blanco y anchos de columna fijos para los números | Por estética y para que las columnas no bailen según el contenido. |

## 3. Pantalla y accesibilidad

- Los filtros van arriba (desplegable con «Todas» e interruptor «Solo stock bajo») y el `PdfPreview` debajo.
- Al `PdfPreview` le pongo una `key` que depende del filtro, así se regenera el PDF cada vez que cambia.
- Los botones de imprimir y compartir los trae `PdfPreview`. Con `pdfFileName` el archivo se guarda como `informe_inventario.pdf`.
- Accesibilidad: los dos controles tienen etiqueta visible. El `SwitchListTile` ocupa todo el ancho, así que el área de toque es grande. Además hay un texto con `Semantics(liveRegion: true)` que el lector de pantalla lee al cambiar el filtro («Aparecen 5 productos en el informe»).

## 4. Problemas encontrados

<!-- RELLENAR con lo que te haya pasado de verdad al ejecutarlo. Por ejemplo: si al principio las tildes salían mal antes de poner Roboto, si tuviste que añadir el entitlement de impresión en macOS, si el PDF no se regeneraba al cambiar el filtro hasta poner la key... -->

## 5. Capturas

<!-- Pon aquí tus capturas: la pantalla con un filtro aplicado y el PDF en la vista previa. -->
