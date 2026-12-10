# Design prompt: Recetas (Android app, full screen set)

Paste everything below this line into the design tool.

---

Design, from scratch, every screen of **Recetas**, an Android app (Flutter, Material 3 base) for a home baker who makes and sells loose units of polvorones, panqué and pan. All UI copy is in **Spanish**, informal "tú" form, plain words, no accounting jargon ("Gasté", "Me entró", "Gané"; never "costo de ventas").

## 1. What the app must answer

For every batch: what it cost, what each unit costs, how it came out, and what he really earned when he sold it, at home or at each selling point. The home screen answers "¿Gané plata?" at a glance before anything else.

## 2. Design rules

- Frames: 360 × 800 dp, Android. Bottom navigation with 5 tabs: **Inicio, Tandas, Ventas, Recetas, Insumos**.
- Simple and visual: one question per screen, big tap targets, chips, steppers (− / +) and photos instead of typing. Pre-fill everything from the last time. Every number opens a numeric keypad.
- Nothing is lost: drafts autosave, deletes show "Deshacer". Data lives on the phone only: no login, no account, no sync, no "sin conexión" states.
- Money: CUP is the main currency, with no decimals and thousands grouped ("2.500 CUP"). USD is a small secondary figure ("≈ 2,55 USD") from a dated rate he enters. Profit is green and loss is red, always with a sign (+ / −) and an icon, never color alone.
- Personality: it must feel like a home bakery business (warm, crafted, product photos matter). Avoid a generic blue-and-gray look. Contrast AA; respect the system font size; 48 dp touch targets.
- Design a small design system first (color, type, spacing, shapes), then reusable components, then screens built only from those components.

## 3. Domain (what each word means)

| Term (UI) | Meaning |
|---|---|
| Insumo | Ingredient he buys (harina, aceite, azúcar, huevos). Bought in lb, L, botella, unidad; used in recipes in taza, cuchara, g, huevo. |
| Compra | One purchase of an insumo: amount and total paid → price per unit. Builds the price history. |
| Producto | What he sells (Polvorones, Panqué, Pan): photo, unit name, default price, **how many days it keeps**. |
| Versión | A recipe version of a product (v1, v2 "menos azúcar"): ingredients and quantities, yield, oven stages and times. |
| Tanda | One batch of a version. Freezes ingredient prices at that moment. Has extra costs (gas/electricidad, empaque), a timer, a quality check and a photo. |
| Control de calidad | End-of-batch check: good vs defective units, rating 1–5, what worked, what was missing, what to change next time, optional voice note and photo. |
| Venta | A sale: units of a product (from a batch), priced per unit or as one total ("lo vendí todo por 2.500"), cash or transfer. At home or at a selling point. |
| Pérdida | Units lost: se rompió, nos lo comimos, regalado, se puso viejo. Kept apart so they never hide the real unit cost. |
| Lugar | A selling point (cafetería, bodega, a neighbor) where he leaves units and settles later. |
| Entrega | "Llevé N de la tanda X al lugar Y a precio P". |
| Cuadre | A settlement at a lugar: how many sold, lost and left; money collected. |
| Devolución | Units brought back home from a lugar. |

Calculations the screens show:

- Costo de la tanda = Σ (ingredient amount × frozen price) + extra costs.
- Costo por unidad = costo de la tanda ÷ unidades buenas (made − defective).
- Ganancia real = ingresos − (vendidas × costo por unidad) − (perdidas × costo por unidad).
- Bolsillo = plata que entró − plata que gasté en compras (cash view; it can be negative while Ganancia real is positive, and the app explains why).
- Per lugar: quedan = llevadas − vendidas − perdidas − devueltas; por cobrar = vendidas × precio − cobrado; demanda = vendidas ÷ llevadas (%); volver a llevar = average sold per visit − quedan.

## 4. Screens

Design each screen with its listed states. Name every frame "ID · Spanish title" (e.g., "S25 · Control de calidad").

### General
| ID | Screen | What it shows and does | States |
|---|---|---|---|
| S01 | Bienvenida | First run: what the app answers, "Empezar" (add first recipe) or "Ver con ejemplo" (loads sample data). | — |
| S02 | Ajustes | Currency, USD rate, notification and alarm permission status, default extra costs. | — |
| S03 | Tasa del dólar | Sheet: rate + date, list of previous rates. | — |
| S04 | Permiso de avisos | Explainer before Android asks for notifications and exact alarms: "Para que el temporizador suene aunque cierres la app". | granted, denied |

### Inicio
| ID | Screen | What it shows and does | States |
|---|---|---|---|
| S10 | Inicio | Week/month switch. Ganancia real (big, signed), Bolsillo, "En la calle" (units at lugares), "Por cobrar". The running timer (one at a time in v1; several at once in v1.1). Alert cards (frescura, cobros). Quick actions: Hornear, Vender, Llevar, Compré. | first time (empty), profit, loss, timer running, with alerts |
| S11 | Avisos y consejos | Freshness alerts, collection reminders, price jumps, rule-based tips ("Llevá 15 a Cafetería La Esquina", "Subí el panqué a 180"). | empty, list |
| S12 | Reportes | Period chips (semana, mes, elegir). Ganancia real vs Bolsillo with a plain explanation. By product, by batch, by lugar. | — |
| S13 | Calculadora de precio | Pick a version → unit cost; enter margin % or target price ↔ profit per unit and per batch. | — |

### Tandas
| ID | Screen | What it shows and does | States |
|---|---|---|---|
| S20 | Tandas | Sections: "En el horno" (the batch with the live timer; several at once in v1.1), "Falta revisar" (QC pending), "Terminadas". Filter chips by product. | empty, mixed |
| S21 | ¿Qué vas a hornear? | Product grid with photos → its versions with rating and unit cost, plus "La última vez faltó: azúcar". | — |
| S22 | Ingredientes | Quantities scaled from the version; price per ingredient pre-filled from the last purchase, editable; running batch cost. | normal, keypad open |
| S23 | Horneado y gastos | Units expected (stepper), oven stages and times pre-filled from the last batch, extra cost chips. Button "Meter al horno" starts the timer. | — |
| S24 | Temporizador | Big countdown, stage name, "Polvorones · v3 · Tanda 12", +5 min, "Ya está". | running, finished ("¡Listo! Revisá cómo salió") |
| S25 | Control de calidad | Steppers: buenas / defectuosas. Rating 1–5 with faces. Chips "Gustó" (textura, sabor, dorado, tamaño) and "Faltó" (azúcar, horno, tiempo, sal). "La próxima vez probar…". Voice note. Photo. | empty, filled, recording voice |
| S26 | Guardar como versión nueva | Copy of the version with the change highlighted, name pre-filled ("v4 · más azúcar"). | — |
| S27 | Detalle de tanda | Photo, cost, unit cost, units breakdown (en casa, en lugares, vendidas, perdidas), QC summary + play voice note, sales and deliveries list, profit so far. | — |

### Ventas (home sales)
| ID | Screen | What it shows and does | States |
|---|---|---|---|
| S30 | Ventas | Today/week totals; list of sales and losses; actions Vender, Llevar a un lugar, Pérdida; entry to Lugares. | empty, list |
| S31 | Vender | Product chips with units available, units stepper, price mode "por unidad" / "total", efectivo / transferencia. Batch auto-picked (oldest first), changeable. | normal, keypad open, overselling warning, saved with "Deshacer" |
| S32 | Venta mixta | Several products, one total amount; the app splits it by default prices (editable). | — |
| S33 | Detalle de venta | Edit or delete with undo. | — |
| S34 | Pérdida | Product and batch, units, reason chips, where (casa or a lugar). | — |

### Lugares (inside the Ventas tab)
| ID | Screen | What it shows and does | States |
|---|---|---|---|
| S60 | Lugares | Cards: name, units there, por cobrar, days since last visit, demand %, badges (cobrar, viejo). | empty, list |
| S61 | Nuevo / editar lugar | Name, phone (optional), when it pays (al cuadrar / al entregar), price per product (defaults to the home price). | — |
| S62 | Detalle de lugar | Units there by product with their age in days; income, profit, demand; settlement history; suggestion "La próxima llevá 15". Actions: Llevar, Cuadrar, Traer de vuelta. | normal, old units alert |
| S63 | Llevar a un lugar | Choose lugar → products with units available at home → units → price. Confirmation updates "En la calle". | — |
| S64 | Cuadre | Per product: vendidas / se perdieron / quedan (steppers; quedan auto-calculated). Money: expected vs received ("te dieron 200 menos"). Ends with "volver a llevar" suggestion. | — |
| S65 | Traer de vuelta | Units back home, or mark them as loss. | — |

### Recetas
| ID | Screen | What it shows and does | States |
|---|---|---|---|
| S40 | Recetas | Product cards: photo, best version, last unit cost, price. | empty, list |
| S41 | Producto | Versions with rating, unit cost, batch count; edit product; "Comparar". | — |
| S42 | Detalle de versión | Ingredients and quantities, yield, oven stages, unit cost at today's prices, QC history (notes, photos, voice), "Hornear esta". | — |
| S43 | Editor de versión | Ingredient rows with amount + recipe unit, yield, oven stages and times. | normal, keypad open |
| S44 | Comparar versiones | 2–3 versions side by side: unit cost, rating, % defective, how fast it sells, notes. | — |
| S45 | Nuevo / editar producto | Name, photo, unit name (unidad, rebanada, pan), days it keeps, default price. | — |

### Insumos
| ID | Screen | What it shows and does | States |
|---|---|---|---|
| S50 | Insumos | List: name, last price per buy unit, trend arrow vs previous purchase. | empty, list |
| S51 | Detalle de insumo | Price history chart, purchases list, unit conversions. | — |
| S52 | Nuevo / editar insumo | Name, buy unit (lb, L, botella, unidad), conversions to recipe units (1 lb = 3,5 tazas). | — |
| S53 | Compré | Insumo, amount, unit, total paid → price per unit and change vs last ("subió 10%"). | normal, keypad open, saved |
| S54 | Lista de compras (v1.1) | Built from planned batches: what to buy and estimated cost. | — |

### System notifications
| ID | Notification | Tap goes to |
|---|---|---|
| N1 | "Polvorones v3 están listos" + action "Revisar" | S25 |
| N2 | "Hace 3 días llevaste 20 a Cafetería La Esquina" | S64 |
| N3 | "8 panqués en Bodega de Marta tienen 4 días" | S62 |

### Shared components
Bottom navigation; numeric keypad sheet; stepper; chip groups (single and multi); signed money figure; product photo tile; timer card; alert card; undo snackbar; confirm sheet; empty state; voice note recorder and player; photo picker.

## 5. Flows

1. **Primer uso:** S01 → S52 (first insumo) → S53 (first purchase) → S45 (first product) → S43 (first version) → S21 (first batch).
2. **Hornear con temporizador y control de calidad:** S10 "Hornear" → S21 (sees "La última vez faltó…") → S22 → S23 → S04 (first time only) → S24 → N1 rings even with the app closed → S25 → if "probar un cambio": S26 → S27.
3. **Venta rápida en casa:** S10 "Vender" → S31 → saved with "Deshacer". Several products at once: S32.
4. **Llevar a un lugar:** S30 → S60 → S62 → S63 → "En la calle" goes up on S10.
5. **Cuadrar un lugar:** N2 or S62 → S64 → money collected → if units are old: S65 → suggestion → S63 to top up.
6. **Pérdida:** S30 or S27 or S62 → S34.
7. **Compré en el mercado:** S10 "Compré" → S53 → price history updates (S51); a price jump shows a tip in S11.
8. **Elegir la mejor versión y poner precio:** S40 → S41 → S44 → S13.
9. **¿Gané?:** S10 → S12 (by product, batch, lugar).

## 6. Sample data (use it so screens look real)

- Products: Polvorones (25 per batch, 100 CUP each), Panqué (12 per batch, 150 CUP, keeps 4 days), Pan (20 per batch, 60 CUP).
- Insumos: harina 550 CUP/lb, aceite 2.800 CUP/L, azúcar, huevos. Rate: 980 CUP/USD.
- A real sale: 25 polvorones sold together for 2.500 CUP.
- Lugares: Cafetería La Esquina, Bodega de Marta, Vecina Ana.
- Batch example: Polvorones v3, Tanda 12, 25 made, 2 defective, rated 4, "Faltó: azúcar".

## 7. Priority order

1. Design system and shared components.
2. S10, S21–S25, S31, S63, S64, S53 (the daily loop).
3. Everything else, then N1–N3.
