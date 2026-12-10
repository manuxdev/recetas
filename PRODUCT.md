# Product

<!-- impeccable:product-schema 1 -->

## Platform

android, ios

## Stack

Flutter, Stacked (MVVM). No backend for now: a local SQLite database on the phone is the only store and survives restarts; photos and voice notes are files in app storage. Repositories hide the database, so a sync backend can be added later without touching view models. No cloud backup yet: losing the phone loses the data. Batch timers and reminders ring through OS-scheduled local notifications (flutter_local_notifications `zonedSchedule`), which need POST_NOTIFICATIONS on Android 13+ and the user-granted SCHEDULE_EXACT_ALARM on Android 14+; a timer stores its end timestamp, never a running countdown. Design tokens become ThemeData plus a ThemeExtension; components become shared widgets in ui/components/.

## Users

One person: the developer's father, a non-technical home baker who sells loose units (polvorones, panqué, pan) at home and through several selling points (a shop, a cafeteria, a neighbor who resells). He uses an Android phone in his kitchen, often with flour on his hands, and on his rounds to the selling points. The app may later open to other home bakers (v2).

## Product Purpose

For every batch, tell him what it cost, what each unit costs, how it came out, and what he really earned when he sold it, at home or at each selling point. Today he sold everything for 2,500 CUP and cannot tell whether he made or lost money; the app answers that in one screen. Success: after two weeks of real batches and sales he can state his profit per batch and per selling point without help.

## Positioning

A costing tool shaped around how a home baker actually works: each batch freezes the prices it was made with, recipe experiments become variants without extra work, each batch runs on a timer and closes with a quick quality check so the next attempt starts from what went wrong last time, sales accept a lump sum ("lo vendí todo por 2,500"), units left at a selling point stay tracked until they are sold, lost or brought back, and losses (broken, eaten, given away) are kept apart so they never hide the real unit cost. Two money views, Ganancia real and Bolsillo, explain why his pocket can be negative while he is not losing money.

## Operating Context

Buy ingredients at the market (prices move between purchases), bake batches with oven stages and timers, then sell loose units for cash or transfer: directly at home, or by leaving units at selling points and settling later (count what sold, collect the money, take back or top up). Sometimes he only knows the total received. Buys in pounds, liters and bottles; measures in cups, spoons, grams and eggs. CUP is the base currency; USD is a secondary figure from a dated rate he enters.

## Capabilities and Constraints

MVP: ingredients and purchases with price history, products (with how many days they keep) and variants, batches with frozen prices and a photo, batch timer with an end-of-batch quality check (good vs defective units, rating, what worked, what was missing, next change, optional voice note), quick and mixed sales, selling points with deliveries, settlements and returns, collection reminders ("hace 3 días llevaste 20 a X"), freshness alerts for units sitting at a selling point past their days, losses, home dashboard (including units out at selling points and money pending), pricing calculator, reports per batch and per selling point, rule-based tips (including how many units to take to each point). Next (v1.1): shopping list built from planned batches, several timers running at once. Not in v1: pantry stock, cloud sync and backup, invoices, AI advice. Selling points are the only customers in v1: their consignment balances (units out, money pending) are tracked; individual customers and personal credit wait. Screen IDs in DESIGN_PROMPT.md (S01–S65, N1–N3) are the shared vocabulary between product, design and code; the design is redone from scratch from that prompt. Open: app name, gas or electric oven, whether he sells packs, whether each selling point gets its own price.

## Brand Commitments

Spanish UI copy in plain words, tú form, no accounting jargon ("Gasté", "Me entró", "Gané", never "costo de ventas"). Profit reads green, loss reads red, always with a sign. The user judged a first, generic blue-and-gray rendition as having no personality; the design must feel like it belongs to a home bakery business.

## Evidence on Hand

Real prices from the spec: flour 500–600 CUP/lb, oil 2,500–3,000 CUP/L, sale of 25 polvorones for 2,500 CUP, rate about 980 CUP/USD. Recipe quantities are illustrative until he enters his own. No logo, photos or brand assets exist yet.

## Product Principles

- Answer "did I make money?" at a glance, before anything else.
- Simple and visual: one question per screen, chips, steppers and photos instead of typing; pre-fill everything and every number uses the keypad.
- Nothing is lost: everything is saved on the phone, drafts autosave and deletes can be undone.
- Plain words over accounting terms.
- Comparing attempts (variants, batches) and selling points is one tap away.
- Every batch ends with a quality check, and its notes greet the next batch of that variant.

## Accessibility & Inclusion

Standard Android baseline, with no design choices driven by the user's age: 48 dp touch targets (Material default), AA contrast, layouts that respect the system font size, meaning never carried by color alone.
