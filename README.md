<div align="center">
  <img src="assets/images/sikka_logo.png" alt="Sikka Logo" width="120" />
  <h1>Sikka — سِكّة</h1>
  <p><strong>Corridor-Based Carpooling &amp; Fair Cost-Sharing Platform for Egypt</strong></p>
  <p>منصة ذكية لمشاركة الرحلات اليومية والسفر بين المحافظات في مصر بتسعير اقتصادي شفاف وتطابق ذكي على المحاور الرئيسية</p>
</div>

| Program | Framework | State Management | Backend | Maps &amp; Routing | Navigation |
| :---: | :---: | :---: | :---: | :---: | :---: |
| **DEPI** (`BNS5_SWD8_S1`) | **Flutter 3.x** (`Dart ^3.12.2`) | **BLoC / Cubit** | **Supabase** | **OpenStreetMap + OSRM** | **GoRouter** (`27 Routes`) |

---

## Overview

**Sikka (سِكّة)** is a mobile-first carpooling application built under the **Digital Egypt Pioneers Initiative (DEPI)** for Egyptian daily commuters and inter-governorate travelers. It connects **Passengers** traveling along overlapping urban arteries and highways with verified private vehicle owners (**Captains**) who are already making the same trip — *"sharing planned routes, not dispatching taxis."*

Unlike conventional on-demand ride-hailing or informal carpool groups, Sikka brings structure, predictability, and fairness through:
- **Corridor Snapping (`CorridorMatcher`):** Aligns arbitrary pickup/dropoff pins to **15 primary Egyptian highway stations** (Ring Road, Autostrad, Nile Corniche, 90th Street, Nasr City, Suez Road, etc.) with walking distance (`80 m/min`) and `800 m` threshold guidance to avoid side-street detours.
- **Real Street Routing (`RoadRoutingService`):** Fetches real driving geometry, distance, and duration from **OSRM** and Arabic reverse geocoding from **Nominatim**, backed by an on-device Haversine (`× 1.28`) offline fallback.
- **Transparent Seasonal Cost-Sharing (`SikkaPricingCalculator`):** Computes deterministic EGP per-seat fares from fuel, maintenance, AC season, a `+20%` captain incentive, 3-way passenger cost splitting, and a `10%` platform fee — with **zero surge pricing**.
- **Dual-Role Account & Real-Time Backend:** A single account powers both Passenger and Captain journeys across **8 feature modules**, **27 registered routes**, and a **Supabase** backend (Auth, PostgreSQL, Row-Level Security, RPC functions, and Realtime streams).

---

## Project Documentation & Deliverables (`docs/`)

The [`docs/`](docs/) directory holds the complete product, business, engineering, and visual defense package prepared for **Ministry of Communications and Information Technology (MCIT)** technical review:

| Artifact | Format | What It Contains &amp; Why It Matters |
| :--- | :---: | :--- |
| **[Sikka Project Documentation v1.1](docs/Sikka_Project_Documentation_v1.1.pdf)**<br/><sub>([Editable DOCX](docs/Sikka_Project_Documentation_v1.1.docx))</sub> | `PDF` / `DOCX` *(33 pages)* | **Authoritative Technical &amp; Business Specification.** Crucial for engineering auditors and reviewers: defines functional/non-functional requirements (`FR-01`–`FR-07`), business &amp; settlement model, end-to-end user journeys, 9 formal use cases (`UC-01`–`UC-09`), the 27-route screen catalogue, layered runtime architecture, the full physical PostgreSQL data dictionary (8 tables, 92 columns, 12 FKs, 24 RLS policies), test evidence, **8 mandatory pre-pilot release gates (`G-01`–`G-08`)**, a **6-phase execution plan (`P0`–`P5`)**, risk register, and stakeholder analysis. |
| **[Sikka Graduation Presentation](docs/Sikka_Graduation_Presentation.pptx)** | `PPTX` *(22 slides)* | **Graduation Defense Deck.** Summarizes the commuter problem in Egypt, the *"Not a Taxi"* carpooling value proposition, UI/UX showcase, corridor-matching &amp; pricing math, fintech/commission governance (`500 EGP` credit cap), QA testing overview, and post-MVP scaling roadmap. |
| **[Sikka Roadmap Infographic](docs/Sikka_Roadmap_Infographic.png)**<br/><sub>([Interactive HTML Source](docs/Sikka_Roadmap_Infographic.html))</sub> | `PNG` / `HTML` *(2560×1440)* | **Executive Single-View Architecture &amp; Roadmap.** Visualizes the left-to-right product &amp; business flow, layered Flutter/Supabase runtime architecture, `P0`–`P5` pilot timeline, `G-01`–`G-08` release gates, verified tech stack, and post-pilot roadmap in one high-resolution diagram. |
| **[Sikka Complete User Flow](docs/Sikka_Complete_User_Flow.mp4)** | `MP4` *(Video)* | **End-to-End Application Demo.** Demonstrates the live Passenger and Captain flows in action — onboarding, dual-role switching, map corridor selection, ride creation, the 10-second booking request countdown, active trip screen, wallet/settlement, and post-trip rating. |

<div align="center">
  <img src="docs/Sikka_Roadmap_Infographic.png" alt="Sikka Project Roadmap Infographic" width="100%" />
  <p><em>Executive Project Roadmap &amp; Architecture Overview (from <code>docs/Sikka_Roadmap_Infographic.png</code>)</em></p>
</div>

---

## Key Features

### Passenger Experience
- **Interactive Map & Egyptian Location Directory:** Choose pickup and dropoff points directly on OpenStreetMap (`flutter_map`), use device GPS (`geolocator`), or search Sikka's `EgyptianLocations` catalogue across Greater Cairo, Giza, Alexandria, Delta, Canal, and Upper Egypt.
- **Corridor Meeting Point Guidance:** Suggests the nearest primary arterial station separately from the exact user pin, displaying estimated walking distance and minutes.
- **Ride Discovery & Multi-Criteria Sorting:** Browse live scheduled and ongoing trips and filter/sort by **Best Match**, **Cheapest**, **Fastest**, or **Top Rated**.
- **10-Second Live Booking Handshake:** Submit 1–3 seat requests with Cash or Wallet selection and track real-time Captain responses via `RequestCubit` and Supabase Realtime.
- **Active Trip, Receipts & Ratings:** View trip progress on the map (`ActiveRideScreen`), review fare breakdowns (`RideReceiptScreen`), and rate Captains (`1`–`5` stars + feedback) via `RateScreen`.

### Captain Experience
- **Vehicle Onboarding & KYC Capture:** Multi-step onboarding (`VehicleDocumentsScreen`, `CaptainVerificationIntroScreen`) collecting vehicle details, custom **Egyptian License Plate** rendering (`EgyptianLicensePlate`), National ID (front/back), and Driver/Vehicle license images.
- **Publish Planned Trips:** Set route endpoints, departure time, offered seats, accepted payment methods (Cash/Wallet), and trip notes with automatic distance, ETA, and fare suggestions (`CreateRideScreen`).
- **Live Booking Queue:** Accept or decline incoming passenger requests within the response window (`RideRequestsScreen`), updating available seats via Supabase RPC.
- **Earnings, Commission & InstaPay Settlement:** Monitor cumulative earnings, track the `10%` platform commission due against a `500 EGP` credit limit, confirm cash collections, and initiate dues settlement via **InstaPay** (`CaptainEarningsScreen`).

### Localization & UX
- **Arabic RTL-First Interface:** Full right-to-left layout, Arabic numeral formatting (`arabic_numbers.dart`), custom light/dark `AppTheme` (`#4F46E5` Indigo, `#7C3AED` Violet, `#FACC15` Yellow), and Cairo typography.
- **Unified Dual-Role Switching:** Switch seamlessly between Passenger and Captain experiences from the Profile view (`RoleSwitcherBar`) using a single account.

---

## Sikka Economic Pricing Model

Sikka calculates transparent per-seat fares in [`lib/core/utils/sikka_pricing_calculator.dart`](lib/core/utils/sikka_pricing_calculator.dart):

| Parameter | Winter (بدون تكييف) | Summer (مع تكييف) |
| :--- | :---: | :---: |
| **92-Octane Fuel Price** | `22.25 EGP / L` | `22.25 EGP / L` |
| **Assumed Fuel Economy** | `12 km / L` | `12 km / L` (`+10%` AC load) |
| **Fuel Cost / km** | `1.854 EGP / km` | `2.040 EGP / km` |
| **Maintenance &amp; Depreciation** | `0.700 EGP / km` | `0.700 EGP / km` |
| **Total Car Cost / km** | `2.554 EGP / km` | `2.740 EGP / km` |
| **Captain Incentive** | `+20%` on vehicle cost | `+20%` on vehicle cost |
| **Default Cost-Sharing Pool** | `3` passengers | `3` passengers |
| **Platform Markup / Fee** | `+10%` (Captain share: `90%` of final fare) | `+10%` (Captain share: `90%` of final fare) |
| **Minimum Positive-Distance Fare** | `15 EGP / seat` | `15 EGP / seat` |

**Formula:**

$$\text{Pre-Fee Seat} = \frac{D \times \left(\left(\frac{22.25}{12}\right) \times S + 0.70\right) \times 1.20}{N}, \quad S \in \{1.00_{\text{winter}}, 1.10_{\text{summer}}\}$$

| Benchmark Distance | Season | Pre-Fee Seat | Final Rounded Seat |
| :---: | :---: | :---: | :---: |
| `100 km` | Winter | `102.17 EGP` | **`112 EGP`** |
| `100 km` | Summer | `109.58 EGP` | **`121 EGP`** |
| `123 km` | Winter | `125.67 EGP` | **`138 EGP`** |
| `123 km` | Summer | `134.79 EGP` | **`148 EGP`** |

---

## Architecture & Project Structure

Sikka follows a **feature-first layered architecture** with unidirectional data flow (`UI -> Cubit -> Repository -> Supabase / Services`):

```mermaid
flowchart LR
    UI["Presentation Layer<br/>(27 GoRouter Screens &amp; Widgets)"] --> Cubit["Logic Layer<br/>(BLoC / Cubits &amp; States)"]
    Cubit --> Repo["Data Layer<br/>(Repositories &amp; Models)"]
    Repo --> Supabase["Supabase Backend<br/>(Auth, PostgreSQL, RLS, Realtime)"]
    Cubit --> Services["Core Engine &amp; Geo Services<br/>(OSRM, Nominatim, CorridorMatcher, Pricing)"]
    Repo --> Local["Local Storage<br/>(AppPreferences / SharedPreferences)"]
```

```text
sikka/
├── assets/
│   ├── icons/                  # 38 SVG icons & logo assets
│   └── images/                 # App logo, avatars & banners
├── docs/                       # MCIT Technical Report (v1.1), Defense PPTX, Roadmap Infographic & Demo MP4
├── lib/
│   ├── app.dart                # Root MaterialApp.router (SikkaApp)
│   ├── main.dart               # AppPreferences & Supabase initialization
│   ├── core/
│   │   ├── config/             # SupabaseConfig & app constants
│   │   ├── router/             # GoRouter configuration (AppRoutes & AppRouter — 27 routes)
│   │   ├── services/           # RoadRoutingService (OSRM + Nominatim + Haversine fallback)
│   │   ├── storage/            # AppPreferences (onboarding, user session, fare season)
│   │   ├── theme/              # AppColors, AppSpacing, AppRadius, AppTheme
│   │   ├── utils/              # Pricing calculator, CorridorMatcher, EgyptianLocations, validators
│   │   └── widgets/            # CustomButton, CustomTextField, EgyptianLicensePlate, RouteSpineWidget
│   └── features/
│       ├── auth/               # Splash, onboarding, login, register, OTP, role & vehicle docs
│       ├── bookings/           # Seat booking requests, 10s countdown timer & confirmation
│       ├── captain/            # Captain dashboard, requests, earnings, verification & vehicle view
│       ├── notifications/      # User notification inbox & read/delete management
│       ├── profile/            # Profile, settings & Passenger/Captain role switcher
│       ├── ratings/            # Post-ride 5-star ratings & feedback
│       ├── rides/              # Passenger home, search, matching, ride details, create & active ride
│       └── wallet/             # Wallet balance, transactions, payment selection & receipts
├── supabase/
│   └── schema.sql              # Executable PostgreSQL DDL, RLS policies, triggers, RPCs & Realtime
└── test/                       # 34 unit, cubit, widget & integration test files
```

---

## Supabase Database Schema

The checked-in DDL in [`supabase/schema.sql`](supabase/schema.sql) defines **8 tables** (`92` columns, `12` foreign keys, `9` named indexes, `24` RLS policies, `3` `SECURITY DEFINER` functions, `1` auth trigger, and `2` Realtime publications):

| Table | Purpose |
| :--- | :--- |
| `profiles` | Passenger & captain identity, role, rating, status, and verification flags (auto-provisioned via `on_auth_user_created` trigger). |
| `captain_vehicles` | Vehicle model, license plate, color, seat capacity, AC/smoking preferences, document references, and review status. |
| `rides` | Published trips with origin/destination coordinates, departure timestamp, seat inventory, price, and status (`scheduled`, `ongoing`, `completed`, `cancelled`). |
| `ride_requests` | Passenger seat requests, payment method (`cash` / `wallet`), `expires_at` (`NOW() + 10s`), and booking status. |
| `captain_balances` | Platform commission dues (`outstanding_due`), `500 EGP` `credit_limit`, `total_earned`, and `is_suspended`. |
| `transactions` | Financial ledger for `ride_collection`, `platform_commission`, `settlement`, and `wallet_topup`. |
| `notifications` | User-scoped notification inbox with deep-link action routes and read state. |
| `ratings` | Trip reviews (`1.0` – `5.0`) and optional feedback linked to reviewer, reviewee, and ride. |

**Backend Automation & Realtime:**
- **Functions:** `handle_new_user()`, `decrement_available_seats(p_ride_id, p_count)`, and `record_captain_ride_commission(p_captain_id, p_fee, p_earned)`.
- **Realtime Replication:** Enabled on `public.rides` and `public.ride_requests`.

---

## MVP Status, Release Gates & Pilot Roadmap

As documented in [`docs/Sikka_Project_Documentation_v1.1.pdf`](docs/Sikka_Project_Documentation_v1.1.pdf), the current repository represents a **Graduation-Stage MVP** (`rev 62397b0` baseline). Before launching a live public pilot, the engineering roadmap defines **6 execution phases (`P0`–`P5`)** gated by **8 mandatory release checks (`G-01`–`G-08`)**:

- **Mandatory Pre-Pilot Gates (`G-01`–`G-08`):** Provider-backed OTP & password recovery, private KYC document storage & reviewer workflow, atomic server-side seat reservation under concurrency, strict corridor/time filtering, reconciled payment & fee rules, live trip milestones/support protocol, full multi-device RTL regression, and regulatory/insurance approval.
- **Post-Pilot Enhancements:** Background push notifications (FCM) & departure reminders, consent-based live GPS telemetry, automated document OCR assist, geometric route-overlap scoring with sub-segment pricing, verified workplace/university commuter cohorts, and payment-gateway integration.

---

## Tech Stack

| Category | Packages &amp; Services |
| :--- | :--- |
| **Framework &amp; Language** | Flutter, Dart `^3.12.2` |
| **State Management** | `flutter_bloc` (`^8.1.6`), `equatable` (`^2.0.5`) |
| **Navigation** | `go_router` (`^14.2.0`) |
| **Backend &amp; Auth** | `supabase_flutter` (`^2.5.6`) |
| **Maps &amp; Location** | `flutter_map` (`^8.3.2`), `latlong2` (`^0.10.1`), `geolocator` (`^13.0.1`), `google_maps_flutter` (`^2.9.0`) |
| **Routing &amp; Geocoding** | OSRM Driving API &amp; Nominatim via `http` (`^1.6.0`) |
| **UI, Icons &amp; Storage** | `flutter_svg`, `google_fonts`, `timeline_tile`, `sidebarx`, `image_picker`, `url_launcher`, `shared_preferences` |

---

## Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.12.2`)
- Android Studio / Xcode / VS Code
- A [Supabase](https://supabase.com/) project (optional — the app includes an offline/preview fallback if Supabase is unreachable)

### 1. Clone & Install Dependencies

```bash
git clone https://github.com/mosaeed11/sikka.git
cd sikka
flutter pub get
```

### 2. Configure Supabase

1. Open your Supabase Dashboard → **SQL Editor**.
2. Execute the complete DDL script in [`supabase/schema.sql`](supabase/schema.sql).
3. Configure `url` and `anonKey` in [`lib/core/config/supabase_config.dart`](lib/core/config/supabase_config.dart), or inject your key at runtime:

```bash
flutter run --dart-define=SUPABASE_ANON_KEY=your_supabase_anon_key
```

### 3. Run & Test

```bash
flutter run
flutter analyze
flutter test
```

The `test/` directory contains **34 test files** covering validators, pricing formulas, corridor routing, BLoC/Cubits, widget screens, and Supabase integration.

---

## Project Team (DEPI — `BNS5_SWD8_S1`)

| Name | Role |
| :--- | :--- |
| **Mohammed Saeed Fathi** | Team Leader &amp; Mobile Engineering |
| **Marwan Mohammed Hassan** | Mobile Engineering |
| **Habiba Shabaan Mahmoud** | Mobile Engineering |
| **Zainab Mahmoud Ebrahim** | Mobile Engineering |

> Prepared as a Graduation Project under the **Digital Egypt Pioneers Initiative (DEPI)** for technical review by the **Ministry of Communications and Information Technology (MCIT)**.

---

## License

This project is private (`publish_to: 'none'`). All rights reserved to the **Sikka** project team.
