# AI_LOG

One entry per significant use of AI. Be honest: what was wrong or not adapted, and what I changed.

---

## Entry 1 — First draft of the whole project structure

**Date:** 
**Tool:** Claude

**What I asked**
I gave the project brief (PDF) and asked for a first version of the app: models, services, providers, screens and widgets.

**What the AI produced**
- A folder structure `models/ services/ providers/ screens/ widgets/`
- `CountryService` (REST Countries v5, pagination with `data.meta.more`), `WeatherService`, `CurrencyService`, `StorageService`
- `CountriesProvider`, `FavoritesProvider`, `TripsProvider`, `ThemeProvider`
- Explore, Detail, My Trips and Trip form screens, unit tests

**What was wrong / missing, and what I changed**
<!-- Fill this in with what YOU actually found when running and testing. Examples of things to check: -->
- The AI could not run Flutter, so the code had never been compiled: ...
- Field names compared with the real JSON I saw in my browser: ...
- `flutter create .` generated a default `test/widget_test.dart` → ...
- Deprecated parameters / warnings shown by `flutter analyze`: ...
- ...

---

## Entry 2 — 

**What I asked**

**What the AI produced**

**What was wrong / missing, and what I changed**
