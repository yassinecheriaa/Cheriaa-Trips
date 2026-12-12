# Cheriaa Trips

A Flutter app to explore the world's countries, check live destination info (weather and exchange rates) and plan your own trips.

Polytech INTL 2026/2027 · Licence Informatique 3 · Atelier Flutter — Yassine Cheriaa

## Screenshots

| Explore | Detail | My Trips |
|---|---|---|
| ![Explore](screenshots/explore.png) | ![Detail](screenshots/detail.png) | ![My Trips](screenshots/my_trips.png) |

<!-- Take the screenshots on your device / emulator and put them in a screenshots/ folder. -->

## Features

- **Explore**: grid of ~250 countries (flag, name, capital), search as you type (name or capital), filter by region, sort by name or population, pull to refresh.
- **Detail**: capital, region, population, area, currency, coordinates, **current weather** (Open-Meteo) and a **currency converter** (Frankfurter).
- **My Trips**: favorite countries and planned trips (destination, dates, notes). Edit a trip by tapping it, delete it by swiping (with Undo).
- Favorites, trips and the theme survive an app restart (`shared_preferences`).
- Clear error messages with a **Retry** button: no internet, API down, invalid API key, quota reached, empty result, unsupported currency (e.g. TND).

### Bonus
- Dark / light mode (button in the Explore app bar, remembered between launches)
- Hero animation on the flag (Explore → Detail)
- Cache of the last country list (24 h) — saves the 1,000 requests/month quota
- Unit tests on the models and services (`MockClient`, no real API call) + one widget test

## Personal twist

> **TODO**: describe the twist chosen with the teacher (what it does, which screen, which API).

## APIs used

| API | Used for | Key |
|---|---|---|
| [REST Countries v5](https://restcountries.com) | Country list (paginated: `offset=0, 100, 200`) | Yes (Bearer header) |
| [Open-Meteo](https://open-meteo.com) | Current weather from the country's `lat/lng` | No |
| [Frankfurter](https://frankfurter.dev) | Exchange rate from EUR/USD/GBP to the country's currency | No |
| flags.restcountries.com | Fallback flag images | No |

Only the needed fields are requested:
`response_fields=names.common,codes.alpha_2,flag.url_png,capitals,region,population,currencies,coordinates,area.kilometers`

## How to run

1. Install Flutter (stable) and create a free account on restcountries.com to get an API key.
2. Clone and install the packages:
   ```bash
   git clone <your-repo-url>
   cd travel_explorer
   flutter pub get
   ```
3. Run with your key (it is **never** written in the code or committed):
   ```bash
   flutter run --dart-define=RC_API_KEY=your_key
   ```
   On Chrome: `flutter run -d chrome --dart-define=RC_API_KEY=your_key` and add `localhost` to your key's allowed origins on the restcountries.com API Keys page.
4. Tests:
   ```bash
   flutter test
   ```

Without a key, the app does not call the API and shows a "No API key" message.

## Project structure

```
lib/
├── main.dart              # MultiProvider (services + state) + MaterialApp
├── config.dart            # API URLs, key from --dart-define
├── models/                # Country, Weather, Trip (fromJson / toJson)
├── services/              # ALL the HTTP code + shared_preferences
├── providers/             # Countries (list, search, filter, sort), Favorites, Trips, Theme
├── screens/               # Home (tabs), Explore, Detail, My Trips, Trip form
├── widgets/               # CountryCard, CountryFlag, ErrorView, WeatherCard, CurrencyConverter, RegionFilterBar
└── utils/format.dart      # number and date formatting
```

## AI usage

See [AI_LOG.md](AI_LOG.md).
