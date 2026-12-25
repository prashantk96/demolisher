# Demolition Empire (Flutter + Flame + Forge2D)

An offline-first mobile demolition & construction simulator built with **Flutter 3.50**, **Flame 1.38**, **Flame Forge2D 0.20 (Box2D v3)**, **GetX**, **Hive**, **Flame Audio**, **Google Mobile Ads (test IDs)**, **in_app_purchase**, and **Firebase Analytics/Crashlytics** wrappers.

> **Disclaimer:** All structural mechanics, material resistances, and demolition behaviours are fictional gameplay approximations, not real-world engineering simulations.

## Architecture

```
lib/
├── core/                 # Theme tokens, physics/economy constants, logger
├── configuration/        # AdMob test unit IDs, IAP SKU catalog
├── models/               # Materials, 12 machines, 6 worlds, missions, progress, achievements
├── storage/              # Hive offline-first persistence (+ memory fallback for tests)
├── repositories/         # ProgressRepository & deterministic 108-mission catalog
├── services/             # AudioService, HapticService, RecyclingService
├── analytics/            # Firebase Analytics & Crashlytics graceful wrapper
├── monetisation/         # AdService (test IDs) & IapService (backend verify hook)
├── controllers/          # GetX EmpireController (outside Flame's physics loop)
├── game/
│   ├── physics/          # Collision filters & GroundComponent slab/walls
│   ├── buildings/        # StructuralComponent (4 damage stages) & ProceduralBuildingGenerator
│   ├── destruction/      # DebrisManager & pooled DebrisPiece bodies
│   ├── machinery/        # Excavator (4 attachments), Wrecking Crane, Bulldozer, Loader, Dump Truck
│   ├── environments/     # Parallax IndustrialBackdrop (day/evening/night)
│   ├── particles/        # Adaptive DemolitionParticleSystem (dust, chips, sparks, exhaust, rain)
│   ├── controls/         # Simultaneous multitouch TouchControlsOverlay
│   └── demolition_empire_game.dart
└── screens/              # Splash, Main Menu, Career/Worlds, Garage, Recycling, Store, Settings, Gameplay
```

## Setup & Running

```bash
cd demolition_empire
flutter pub get
flutter analyze
flutter test
flutter run --device-id=<android-or-ios-device>
```

## Automated Android APK Builds (GitHub Actions)

Every push to any branch triggers [`.github/workflows/build-apk.yml`](.github/workflows/build-apk.yml), which:
1. Sets up Java 21 (Temurin) and Flutter 3.50.0 with Gradle & pub caching.
2. Runs `flutter pub get`, `flutter analyze --no-fatal-infos`, and `flutter test`.
3. Builds `flutter build apk --release` (currently signed with the default debug keystore so it runs without secrets).
4. Uploads `demolition-empire-<sha>.apk` as the **`demolition-empire-apk`** workflow artifact (retained for 30 days) under the repository's **Actions** tab.
5. If you push a version tag (e.g. `git tag v1.0.0 && git push origin v1.0.0`), the APK is also attached automatically to a GitHub Release.

> For Google Play production signing, configure a release keystore in `android/app/build.gradle.kts` using GitHub Actions Secrets rather than the default debug signing key.

## Verified & Implemented vs. Pending / Placeholders

### Implemented & Verified
- Landscape orientation lock (`SystemChrome`, `AndroidManifest.xml`, `Info.plist`).
- Real **Flame Forge2D (Box2D v3)** world with gravity, static ground/walls, collision filters, and `contactEvents.hit` impact damage.
- Playable **Hydraulic Excavator** with caterpillar tracks, hydraulic pistons, headlights, exhaust, and 4 attachments (`Bucket`, `Breaker`, `Grapple`, `Crusher`).
- Additional playable machines in the arena: **Wrecking Ball Crane** (`DistanceJoint` swinging ball), **Bulldozer**, **Wheel Loader**, and **Dump Truck**.
- Deterministic **ProceduralBuildingGenerator** with `WeldJoint` connections, sleeping initial state, 4 progressive crack/rebar damage stages, and pooled tumbling debris.
- **108 deterministic missions** across **6 worlds** (`Residential Suburb` → `Disaster Cleanup`) plus **Sandbox** mode.
- **GetX** economy & **Hive** local persistence: cash, tokens, recycled material inventory, recycling facility upgrades, 12-machine dealership, 10 upgrade categories, daily login reward, and achievements.
- Full industrial UI screens (Splash, Menu, Career/Worlds, Garage, Recycling, Challenges/Achievements, Store, Settings, Gameplay HUD, Pause, Results).
- **All-3D Offline WebGL Gameplay Engine** (`assets/game3d/demolition_empire_3d.html`) loaded via `webview_flutter` as the default `GameplayScreen` experience — 6 distinct worlds (`suburb` through `disaster` with Night Ops floodlights, wet storm puddles & rain), 3×3 PCF shadow mapping, **256×256 procedural PBR textures with derivative-free bump mapping & contact AO**, **AAA multi-part geometry** (beveled blocks, steel I-beam columns, open lattice trusses, cylindrical steel TNT drums, mullion curtain glass, exposed rebar, fractured boulder rubble), **articulated heavy machinery** (hydraulic excavator that slews/recoils & puffs exhaust, truss tower crane with stays & wrecking ball, bulldozer, 6-wheel rubble-loaded dump truck, lattice floodlight towers), **5 animated 3D demolition crew characters** (hard hats with headlamps, high-vis reflective vests, props, flinch & victory-cheer reactions), world-themed props (shipping containers, jersey barriers, cones, pallets, drums, generator, cable reel, silos, trees/pines/boulders), 6 camera presets (`Hero`, `Street`, `Excavator`, `Crew`, `Aerial`, `Side`), chain combo streaks, bullet-time slow-mo, procedural Web Audio SFX, 7 demolition/build tools, and bidirectional `EmpireBridge` sync (with a `3D`/`2D` HUD toggle back to the classic Flame Forge2D arena).
- **Blender 4.0 Cycles Assets**: Hero render on `MainMenuScreen` and articulated excavator preview sprite on `GarageScreen` (`assets/renders/`, `assets/images/blender/`).
- Unit & widget tests passing via `flutter test`, static analysis via `flutter analyze`, and headless 3D physics + GLSL uniform/attribute checks.

### Placeholders / Pending Platform Integrations
- **Audio & Pre-rendered Sprites**: Visuals are procedurally rendered on `Canvas`. `AudioService` gracefully mutes missing optional `.wav` files listed in `ASSETS_MANIFEST.md`.
- **Additional 7 Fleet Vehicles** (`miniExcavator`, `heavyExcavator`, `skidSteer`, `mobileCrusher`, `highReachExcavator`, `recyclingMachine`, `heavyTransportTruck`): Defined in catalog/garage as economic progression items (`isPlayableInArena: false`), awaiting dedicated arena rigs.
- **Firebase**: Requires your own `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist`. Without them, `AnalyticsService` safely no-ops.
- **AdMob**: Configured with Google's **official test App/Unit IDs**. Replace before production release.
- **In-App Purchases**: `_verifyReceiptWithBackend()` intentionally returns `false` until wired to a server-side receipt verifier so unverified purchases never grant rewards.
- **Device Builds**: Tested via `flutter analyze` and `flutter test` on Linux; physical Android/iOS GPU performance profiling and store signing must be executed on target mobile devices/Xcode.
