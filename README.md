<div align="center">
  <img src="assets/images/sikka_logo.png" alt="Sikka Logo" width="120" />
  <h1>Sikka — سِكّة</h1>
  <p><strong>Smart Corridor Carpooling &amp; Ride-Sharing Platform for Egypt</strong></p>
  <p>منصة ذكية لمشاركة الرحلات اليومية والسفر بين المحافظات في مصر بتسعير اقتصادي شفاف وتطابق ذكي على المحاور الرئيسية</p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Dart-%5E3.12.2-0175C2?logo=dart&logoColor=white" alt="Dart" />
    <img src="https://img.shields.io/badge/State%20Management-BLoC%20%2F%20Cubit-7C3AED" alt="BLoC / Cubit" />
    <img src="https://img.shields.io/badge/Backend-Supabase-3ECF8E?logo=supabase&logoColor=white" alt="Supabase" />
    <img src="https://img.shields.io/badge/Maps-OpenStreetMap%20%2B%20OSRM-4F46E5" alt="OpenStreetMap + OSRM" />
    <img src="https://img.shields.io/badge/Navigation-GoRouter-0EA5E9" alt="GoRouter" />
  </p>
</div>

---

## 📖 Overview

**Sikka (سِكّة)** is a Flutter mobile application designed for carpooling and ride-sharing across Egypt. It connects passengers traveling along major urban arteries and inter-governorate highways with verified car owners (**Captains**) heading in the same direction.

Instead of arbitrary ride-hailing surges or uncoordinated detours into side streets, Sikka combines:
- **Real street routing** via OpenStreetMap (**OSRM**) and **Nominatim** geocoding (with graceful offline fallback).
- **Primary corridor snapping** (`CorridorMatcher`) that aligns pickup/dropoff pins with major Egyptian highway stations (Ring Road, Autostrad, Nile Corniche, 90th Street, Suez Road, etc.).
- **A transparent seasonal cost-sharing formula** (`SikkaPricingCalculator`) that calculates fair per-seat fares from fuel, maintenance, AC season, driver incentive, and a fixed `10%` platform fee.
- **Real-time booking & commission tracking** backed by **Supabase** (Auth, PostgreSQL, Row-Level Security, RPCs, and Realtime streams).

---

## ✨ Key Features

### 🧍 Passenger Experience
- **Interactive Map & Location Search:** Select pickup and dropoff points on OpenStreetMap (`flutter_map`), use GPS (`geolocator`), or search across Sikka's `EgyptianLocations` directory covering Cairo, Giza, and governorates across Egypt.
- **Corridor Station Matching:** Automatically snaps off-highway pins to the nearest primary arterial station with walking distance and time guidance.
- **Smart Ride Discovery & Filtering:** Browse live scheduled/ongoing captain rides and sort by **Cheapest**, **Fastest**, **Top Rated**, or **Best Match**.
- **10-Second Live Booking Countdown:** Real-time booking requests with an automatic 10-second expiration timer (`RequestCubit`) synced via Supabase Realtime.
- **Active Ride Tracking & Receipts:** Track active trips on the map (`ActiveRideScreen`), review fare receipts (`RideReceiptScreen`), and rate captains post-trip (`RateScreen`).
- **Wallet & Payment Options:** Support for **Cash** and **In-App Wallet** payments with transaction history.

### 🚘 Captain Experience
- **Verification & Vehicle Onboarding:** Dedicated flow for uploading National ID, Driver's License, and Vehicle License documents (`VehicleDocumentsScreen`, `CaptainVerificationIntroScreen`) plus custom **Egyptian License Plate** rendering (`EgyptianLicensePlate`).
- **Publish Scheduled Rides:** Create rides with real road distance/ETA calculation, available seats, payment preferences (cash/wallet), and trip notes (`CreateRideScreen`).
- **Live Request Handling:** Accept or decline incoming passenger booking requests in real time (`RideRequestsScreen`), with automatic seat decrement via Supabase RPC.
- **Earnings, Commission & InstaPay Settlement:** Track total earnings, `10%` platform commission dues against a `500 EGP` credit limit, cash collection confirmations, and dues settlement via **InstaPay** (`CaptainEarningsScreen`).

### 🎨 UI/UX & Localization
- **Arabic RTL-First Design:** Native right-to-left experience with localized Arabic formatting (`arabic_numbers.dart`), custom `AppTheme` (light & dark themes), and Cairo typography.
- **Dual-Role Account Switching:** Switch seamlessly between Passenger and Captain views directly from the profile (`RoleSwitcherBar`).

---

## 💰 Sikka Economic Pricing Model

Sikka computes seat fares deterministically in `lib/core/utils/sikka_pricing_calculator.dart` using real vehicle operating costs:

| Parameter | Winter (بدون تكييف) | Summer (مع تكييف) |
| :--- | :---: | :---: |
| **Fuel Price (92 Octane)** | `22.25 EGP / L` | `22.25 EGP / L` |
| **Fuel Consumption** | `12 km / L` | `12 km / L` (+10% AC load) |
| **Fuel Cost / km** | `1.854 EGP / km` | `2.040 EGP / km` |
| **Maintenance & Depreciation** | `0.700 EGP / km` | `0.700 EGP / km` |
| **Total Vehicle Cost / km** | `2.554 EGP / km` | `2.740 EGP / km` |
| **Captain Incentive** | `+20%` on vehicle cost | `+20%` on vehicle cost |
| **Cost Sharing Pool** | Divided by `3` passengers | Divided by `3` passengers |
| **Platform Commission** | `+10%` (Captain keeps `90%`) | `+10%` (Captain keeps `90%`) |
| **Minimum Seat Fare** | `15 EGP` | `15 EGP` |

> **Example (`100 km` trip split across `3` passengers):** ~`112 EGP` / seat in Winter and ~`121 EGP` / seat in Summer.

---

## 🏗️ Architecture

Sikka follows a **feature-first Clean/Layered architecture** powered by **BLoC / Cubit** for predictable state management:

```mermaid
flowchart LR
    UI["Presentation Layer<br/>(Screens &amp; Widgets)"] --> Cubit["Logic Layer<br/>(BLoC / Cubits &amp; States)"]
    Cubit --> Repo["Data Layer<br/>(Repositories &amp; Models)"]
    Repo --> Supabase["Supabase Backend<br/>(Auth, Postgres, RLS, Realtime)"]
    Cubit --> Services["Core Services &amp; Utils<br/>(OSRM Routing, Corridor Matcher, Pricing)"]
    Repo --> Local["Local Persistence<br/>(SharedPreferences)"]
```

### Project Structure

```text
sikka/
├── assets/
│   ├── icons/                  # SVG app & navigation icons
│   └── images/                 # App logo, avatars & banners
├── lib/
│   ├── app.dart                # Root MaterialApp.router (SikkaApp)
│   ├── main.dart               # AppPreferences & Supabase initialization
│   ├── core/
│   │   ├── config/             # SupabaseConfig & app constants
│   │   ├── router/             # GoRouter configuration (AppRoutes & AppRouter)
│   │   ├── services/           # RoadRoutingService (OSRM + Nominatim + fallback)
│   │   ├── storage/            # AppPreferences (SharedPreferences wrapper)
│   │   ├── theme/              # AppColors, AppSpacing, AppRadius, AppTheme
│   │   ├── utils/              # Pricing calculator, CorridorMatcher, EgyptianLocations, validators
│   │   └── widgets/            # Reusable buttons, text fields, license plate, route spine
│   └── features/
│       ├── auth/               # Splash, onboarding, login, register, OTP, role & vehicle docs
│       ├── bookings/           # Ride booking requests, 10s timer & confirmation
│       ├── captain/            # Captain home, requests, earnings, verification & vehicle management
│       ├── notifications/      # Real-time user notifications
│       ├── profile/            # Profile, settings & Passenger/Captain role switcher
│       ├── ratings/            # Post-ride ratings & reviews
│       ├── rides/              # Passenger home, search, matching, ride details, create & active ride
│       └── wallet/             # Passenger wallet, payment methods, receipts & settlements
├── supabase/
│   └── schema.sql              # Full PostgreSQL schema, RLS policies, triggers, RPCs & Realtime
└── test/                       # 34 unit, cubit, widget & integration test files
```

---

## 🗄️ Supabase Backend Schema

The production database schema in [`supabase/schema.sql`](supabase/schema.sql) provisions:

| Table | Purpose |
| :--- | :--- |
| `profiles` | Passenger & captain profiles, roles, ratings, and verification status (auto-created on signup via `handle_new_user` trigger). |
| `captain_vehicles` | Vehicle details, seat capacity, AC/smoking preferences, document URLs, and approval status. |
| `rides` | Published captain trips with coordinates, departure time, available seats, seat price, and status (`scheduled`, `ongoing`, `completed`, `cancelled`). |
| `ride_requests` | Passenger seat requests with payment method, 10-second `expires_at`, and booking status. |
| `captain_balances` | Outstanding `10%` commissions, `500 EGP` credit limit, total earnings, and suspension flag. |
| `transactions` | Financial ledger for ride collections, platform commissions, wallet top-ups, and InstaPay settlements. |
| `notifications` | Per-user alerts with deep-link action routes and read state. |
| `ratings` | Trip reviews and scores (`1.0` – `5.0`) between passengers and captains. |

Additional backend features configured in `schema.sql`:
- **Row-Level Security (RLS)** policies across every table.
- **RPC Functions:** `decrement_available_seats` and `record_captain_ride_commission`.
- **Supabase Realtime:** Enabled on `public.rides` and `public.ride_requests`.

---

## 🛠️ Tech Stack

| Category | Packages & Services |
| :--- | :--- |
| **Framework & Language** | Flutter, Dart `^3.12.2` |
| **State Management** | `flutter_bloc`, `equatable` |
| **Navigation** | `go_router` |
| **Backend & Auth** | `supabase_flutter` |
| **Maps & Geolocation** | `flutter_map` (OpenStreetMap), `latlong2`, `geolocator`, `google_maps_flutter` |
| **Routing & Geocoding** | OSRM Driving API & Nominatim via `http` (with offline fallback) |
| **UI & Media** | `flutter_svg`, `google_fonts`, `timeline_tile`, `sidebarx`, `image_picker`, `url_launcher` |
| **Local Storage** | `shared_preferences` |

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (with Dart `^3.12.2`)
- Android Studio / Xcode / VS Code
- A [Supabase](https://supabase.com/) project (optional for local offline preview mode)

### 1. Clone & Install Dependencies

```bash
git clone https://github.com/mosaeed11/sikka.git
cd sikka
flutter pub get
```

### 2. Configure Supabase

1. Open your Supabase Dashboard → **SQL Editor**.
2. Run the full script from [`supabase/schema.sql`](supabase/schema.sql).
3. Update `url` and `anonKey` in `lib/core/config/supabase_config.dart`, or pass your key at runtime:

```bash
flutter run --dart-define=SUPABASE_ANON_KEY=your_supabase_anon_key
```

> **Note:** `SupabaseConfig` also falls back gracefully to offline/preview mode if Supabase is unreachable.

### 3. Run the Application

```bash
flutter run
```

### 4. Run Tests & Static Analysis

The repository includes **34 test suites** under `test/` covering pricing formulas, corridor routing, validators, Cubits, screens, and Supabase integration:

```bash
flutter analyze
flutter test
```

---

## 📄 License

This project is private (`publish_to: 'none'`). All rights reserved to the **Sikka** development team.
