# Recetas — lista de pantallas (spec)

### Arranque
| ID | Pantalla | Qué muestra y hace | Estados |
|---|---|---|---|
| S01 | Bienvenida | Primer uso: qué responde la app, "Empezar" (primera receta) o "Ver con ejemplo" (datos de muestra). | — |
| S02 | Ajustes | Moneda, tasa USD, estado de permisos de avisos y alarmas, gastos extra por defecto. | — |
| S03 | Tasa del dólar | Hoja: tasa + fecha, lista de tasas anteriores. | — |
| S04 | Permiso de avisos | Explicación antes de que Android pida avisos y alarmas exactas: "Para que el temporizador suene aunque cierres la app". | concedido, denegado |

### Inicio
| S10 | Inicio | Semana/mes. Ganancia real (grande, con signo), Bolsillo, "En la calle", "Por cobrar". Temporizador activo (uno en v1; varios en v1.1). Avisos (frescura, cobros). Acciones: Hornear, Vender, Llevar, Compré. | primera vez, ganancia, pérdida, temporizador, con avisos |
| S11 | Avisos y consejos | Frescura, cobros, saltos de precio, consejos ("Llevá 15 a Cafetería La Esquina", "Subí el panqué a 180"). | vacío, lista |
| S12 | Reportes | Chips de período. Ganancia real vs Bolsillo explicado. Por producto, tanda, lugar. | — |
| S13 | Calculadora de precio | Versión → costo c/u; margen % o precio objetivo ↔ ganancia por unidad y por tanda. | — |

### Tandas
| S20 | Tandas | "En el horno", "Falta revisar", "Terminadas". Chips por producto. | vacío, mixto |
| S21 | ¿Qué vas a hornear? | Grilla de productos con foto → versiones con calificación y costo c/u, + "La última vez faltó: azúcar". | — |
| S22 | Ingredientes | Cantidades escaladas; precio por ingrediente de la última compra, editable; costo de tanda en vivo. | normal, teclado abierto |
| S23 | Horneado y gastos | Unidades esperadas (stepper), etapas y tiempos de la última tanda, chips de gastos extra. "Meter al horno" arranca el temporizador. | — |
| S24 | Temporizador | Cuenta grande, etapa, "Polvorones · v3 · Tanda 12", +5 min, "Ya está". | corriendo, terminado ("¡Listo! Revisá cómo salió") |
| S25 | Control de calidad | Buenas/defectuosas. Caras 1–5. Gustó (textura, sabor, dorado, tamaño) y Faltó (azúcar, horno, tiempo, sal). "La próxima vez probar…". Nota de voz. Foto. | vacío, lleno, grabando |
| S26 | Guardar como versión nueva | Copia con el cambio resaltado, nombre sugerido ("v4 · más azúcar"). | — |
| S29 | Cambios y percances | Desde S24/S25: más/menos ingrediente, quemadas/rotas, más horno, otro precio, salieron más. Cada uno muestra ↑/↓ en el costo c/u; abajo costo receta → costo real y ganancia. | sin cambios, percances, salió mejor |
| S27 | Detalle de tanda | Foto, costo, c/u, unidades (casa, lugares, vendidas, perdidas), resumen de calidad + voz, ventas y entregas, ganancia. | — |

### Ventas
| S30 | Ventas | Totales hoy/semana; ventas y pérdidas; Vender, Llevar, Pérdida; entrada a Lugares. | vacío, lista |
| S31 | Vender | Chips de producto con disponibles, stepper, precio "por unidad"/"total", efectivo/transferencia. Tanda automática (la más vieja), cambiable. | normal, teclado, sobreventa, guardado con Deshacer |
| S32 | Venta mixta | Varios productos, un total; se reparte por precios (editable). | — |
| S33 | Detalle de venta | Editar o borrar con deshacer. | — |
| S34 | Pérdida | Producto y tanda, unidades, motivo, dónde (casa o lugar). | — |

### Lugares (dentro de Ventas)
| S60 | Lugares | Tarjetas: nombre, unidades, por cobrar, días desde visita, demanda %, insignias. | vacío, lista |
| S61 | Nuevo/editar lugar | Nombre, teléfono, cuándo paga, precio por producto. | — |
| S62 | Detalle de lugar | Unidades por producto con edad; ingresos, ganancia, demanda; historial; "La próxima llevá 15". Llevar, Cuadrar, Traer de vuelta. | normal, unidades viejas |
| S63 | Llevar a un lugar | Lugar → productos disponibles → unidades → precio. Actualiza "En la calle". | — |
| S64 | Cuadre | Por producto: vendidas / perdidas / quedan (auto). Plata esperada vs recibida ("te dieron 200 menos"). Sugerencia "volver a llevar". | — |
| S65 | Traer de vuelta | Unidades a casa o como pérdida. | — |

### Recetas
| S40 | Recetas | Tarjetas: foto, mejor versión, último c/u, precio. | vacío, lista |
| S41 | Producto | Versiones con calificación, c/u, tandas; editar; "Comparar". | — |
| S42 | Detalle de versión | Ingredientes, rendimiento, etapas, c/u a precios de hoy, historial de calidad, "Hornear esta". | — |
| S43 | Editor de versión | Filas de ingrediente, rendimiento, etapas. | normal, teclado |
| S44 | Comparar versiones | 2–3 lado a lado: c/u, calificación, % defectuosas, velocidad de venta, notas. | — |
| S46 | Receta lista · costo y precio | Al guardar receta: costo c/u y por tanda (con desglose), precio sugerido por margen (40/60/100%), editable por unidad o por tanda, ganancia en vivo; aviso si queda bajo costo. | sugerido, editando, bajo costo |
| S45 | Nuevo/editar producto | Nombre, foto, unidad, días que dura, precio. | — |

### Insumos
| S50 | Insumos | Nombre, último precio, flecha de tendencia. | vacío, lista |
| S51 | Detalle de insumo | Gráfico de precio, compras, conversiones. | — |
| S52 | Nuevo/editar insumo | Nombre, unidad de compra, conversiones (1 lb = 3,5 tazas). | — |
| S53 | Compré | Insumo, cantidad, unidad, total → precio por unidad y cambio ("subió 10%"). | normal, teclado, guardado |
| S54 | Lista de compras (v1.1) | Desde tandas planeadas: qué comprar y costo estimado. | — |

### Notificaciones
| N1 | "Polvorones v3 están listos" + "Revisar" | → S25 |
| N2 | "Hace 3 días llevaste 20 a Cafetería La Esquina" | → S64 |
| N3 | "8 panqués en Bodega de Marta tienen 4 días" | → S62 |


### Almacén (dentro de Insumos)
| ID | Screen | What it shows and does | States |
|---|---|---|---|
| S50 | Insumos · Almacén | Switch Almacén/Precios. Stock per insumo with bar + minimum mark, "alcanza para N tandas", low items on top with banner → S54. | normal, some low |
| S51 | Detalle de insumo (almacén) | Stock jar, what it's enough for, "Avisame con menos de", movements (compras, tandas, conteos) → S55. | — |
| S54 | Para comprar (now v1) | Items under minimum with suggested amount and estimated cost; check off → S53 in series; share. | — |
| S55 | Contar lo que hay | Real amount vs app amount; if missing: reason (se echó a perder = pérdida, otro uso, error). | matches, missing |
| N4 | "Queda poca harina y azúcar" grouped, after a batch drops items under minimum | S54 |
