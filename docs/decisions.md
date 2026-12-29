# Decisions

## 2026-11-07: Project Foundation and Architectural Choices
- **Status:** agreed
- **Choice:** Build offline-first Flutter app with `WidgetsApp` and custom foundation design system (no Material/Cupertino APIs), BLoC state management, `kaisel` navigation, and `sqlite_async` encrypted storage.
- **Reason:** Guarantees absolute on-device data sovereignty and shields the app from future framework decoupling migration debt.
- **Alternative rejected:** Monolithic Material/Cupertino widgets, Riverpod, `go_router`, global `get_it`, and cloud backend.

## 2026-11-08: Onboarding Flow and Terminology ("Vault" and "Clinical Records" over "Journal")
- **Status:** agreed
- **Choice:** Adopt "Health Vault" (or "Vault") as the primary container for personal/family encrypted records and "Clinical Records" for chronological health events, retiring "Journal".
- **Reason:** "Journal" connotes casual diaries, failing to communicate medical rigor, clinical confidentiality, and sovereign custody.
- **Alternative rejected:** Retaining "Journal" / "Diary" terminology.

## 2026-11-08: Feature Module Isolation, Zero Cross-Feature Imports, and Presentation Callback Navigation
- **Status:** agreed
- **Choice:** Enforce strict feature module isolation (`lib/features/A` never imports `lib/features/B`), presentation screens express navigation solely via constructor callbacks, and core repositories expose broadcast streams.
- **Reason:** Eliminates feature coupling, enables isolated widget/accessibility testing without router mocking, and centralizes routing at `lib/app/router/`.
- **Alternative rejected:** Cross-feature imports and screens directly importing navigation routes.

## 2026-11-08: Interface-Driven Dependency Injection across Repositories and Services
- **Status:** agreed
- **Choice:** All constructors, screens, BLoCs, and service consumers accept abstract interfaces (`abstract interface class`), never concrete implementations.
- **Reason:** Decouples high-level policy from low-level storage details, enabling test isolation with mocks and fakes.
- **Alternative rejected:** Direct concrete class coupling and implementation injection.

## 2026-11-08: Dart 3.14 Primary Constructors, Dot-Shorthands, and Canonical Collection & Async Packages
- **Status:** agreed
- **Choice:** Adopt Dart primary constructors and dot-shorthands across domain entities, routes, and widgets; rely exclusively on canonical `collection` and `async` packages.
- **Reason:** Maximizes modern language idioms and avoids unnecessary third-party utility packages.
- **Alternative rejected:** Legacy verbose constructors and third-party utility dependencies (`more`, `data_structures`).

## 2026-11-08: Direct Dependency Simplification: Rely Solely on `sqlite_async`
- **Status:** agreed
- **Choice:** Remove direct `sqlite3` dependency from `pubspec.yaml`, relying entirely on `sqlite_async` which transitively manages SQLite native bindings.
- **Reason:** Eliminates redundant direct dependencies and avoids version skew between low-level bindings and connection pools.
- **Alternative rejected:** Declaring both `sqlite3` and `sqlite_async`.

## 2026-11-08: Adopt `path_manager` and Encapsulated Database Migrations
- **Status:** agreed
- **Choice:** Adopt `path_manager` for resolving local application support directory and encapsulate migration execution in `ArcaDatabaseMigrations.migrate(SqliteConnection db)`.
- **Reason:** Decouples platform directory lookups and guarantees migrations run deterministically inside database initialization.
- **Alternative rejected:** `path_provider`, exposing mutable migration lists.

## 2026-11-10: ArcaAppContainer Dependency Container and Asynchronous Bootstrap
Superseded by 2026-11-11: Extract ArcaContainer, Enum Lifecycle State, and Colocated Onboarding Persistence.

## 2026-11-10: Cleanup of Prototype Feature Modules, Repositories, and Routes
- **Status:** agreed
- **Choice:** Remove prototype feature modules (`journal`, `setup_wizard`, `model_downloader`, `vaults`), domain repositories, and routes to isolate `WelcomeScreen` and onboarding router.
- **Reason:** Eliminates unverified prototype code and establishes a clean baseline for incremental feature delivery.
- **Alternative rejected:** Carrying unverified prototype code forward.

## 2026-11-10: Migrate Onboarding Repository to `SharedPreferencesAsync`
- **Status:** agreed
- **Choice:** Migrate `SharedPrefsOnboardingRepository` to `SharedPreferencesAsync`, colocate implementation with contract, and mock in tests with `MockSharedPreferencesAsync`.
- **Reason:** Replaces legacy synchronous `SharedPreferences.getInstance()` with modern asynchronous platform API.
- **Alternative rejected:** Synchronous `SharedPreferences`, in-memory fake in production code.

## 2026-11-11: Extract ArcaContainer, Enum Lifecycle State, and Colocated Onboarding Persistence
Superseded by 2026-11-14: Migrate Composition Root to Wire & Circuit Dependency Injection.

## 2026-11-13: Compiled Dependency Graph System Architecture & Lifecycles
Superseded by 2026-11-14: Wire & Circuit Minimal v1 Dependency Injection Engine.

## 2026-11-14: Wire & Circuit Minimal v1 Dependency Injection Engine
Superseded by 2026-11-15: Extract DAG-Based Dependency Engine into circuitry Monorepo.

## 2026-11-14: Migrate Composition Root to Wire & Circuit Dependency Injection
Superseded by 2026-11-15: Flutter Bridge (CircuitProvider and CircuitState) for Wire & Circuit Dependency Injection.

## 2026-11-15: Combine Static Async Factory and DAG Wire for Database Initialization
- **Status:** agreed
- **Choice:** Decouple filesystem path resolution into `DatabaseConfig.wire`, and open database via immutable static async factory `DatabaseManager.open(config)` chained via `DatabaseService.wire`.
- **Reason:** Eliminates two-phase initialization and mutable database handles, enabling deterministic DAG-based connection pooling.
- **Alternative rejected:** Two-phase `initialize()` method, mutable `SqliteDatabase? _db`.

## 2026-11-15: Flutter Bridge (`CircuitProvider` and `CircuitState`) for Wire & Circuit Dependency Injection
- **Status:** agreed
- **Choice:** Connect Circuitry DAG engine to Flutter via sealed `CircuitState` hierarchy and `CircuitProvider` widget with unmount disposal and in-flight cancellation.
- **Reason:** Replaces `FutureBuilder` and `MultiRepositoryProvider` with idiomatic Dart 3 pattern matching and lifecycle-safe dependency provision.
- **Alternative rejected:** `FutureBuilder<Circuit>`, service locators, BuildContext extensions.

## 2026-11-15: Extract DAG-Based Dependency Engine into `circuitry` Monorepo
- **Status:** agreed
- **Choice:** Extract DAG dependency injection engine into dedicated standalone package `circuitry_flutter` and decommission in-tree `lib/core/di/`.
- **Reason:** Isolates dependency injection engine into reusable, independently tested packages and keeps Arca focused on clinical domain logic.
- **Alternative rejected:** Maintaining in-tree dependency injection engine inside `lib/core/di/`.

## 2026-12-01: Native OS Vision & ML Kit Packages over `ppocr` and `onnxruntime`
- **Status:** agreed
- **Choice:** Use in-repo Pigeon Native Interop plugins (`apple_vision_text_recognition`, `apple_vision_nltagger`, `apple_vision_nsdatadetector` on iOS; `mlkit_text_recognition`, `mlkit_entity_extraction` on Android) behind a `DocumentIntelligenceService` seam for on-device OCR and entity extraction.
- **Reason:** Eliminates bundled `ppocr` / `onnxruntime` model weights and native C++ runtime overhead while leveraging hardware-accelerated OS frameworks with zero cloud transmission.
- **Alternative rejected:** Bundling `ppocr` and `onnxruntime` inference runtimes in the application binary.

## 2026-12-02: System-Adaptive Soft-Modern Design System (`arca_ui` v2)
- **Status:** agreed
- **Choice:** Replace the pitch-black `0px` boxy Swiss/Neo-brutalist system and rigid 3-part Header/Content/Footer chrome with a system-adaptive (light & dark) soft-modern clinical design system: humanist sans (`Plus Jakarta Sans` + tabular numerals), tonal slate/paper surfaces, `8–12 px` cards/inputs/actions with pill badges, and scrollable content with compact collapsing headers and inline actions.
- **Reason:** Reduces vertical chrome overhead so content has room to breathe, avoids boxy composition, and balances modern appeal with high-legibility, low-step UX for all ages.
- **Alternative rejected:** Keeping pure-black `0px`-radius Neo-brutalist surfaces and fixed Header/Body/Footer scaffolds.

## 2026-12-29: Entry-Handle `KeyValueStorage` with Lazy Per-Key Broadcast Channels
- **Status:** agreed
- **Choice:** Replace `StorageKey<T>` + `KeyValueStore` / `SharedPrefsStore` with `KeyValueStorage` returning typed `KeyValueStorageEntry<T>` handles (`read`/`watch`/`write`/`remove`), lazy instance-scoped per-key `StreamController<T?>.broadcast()` channels, codec-backed `entry<T>`/`listEntry<T>` that emit `T` directly, `KeyValueStorageEntryTransformer.convert<T>` for caller-side projections, and `InMemoryKeyValueStorage` for tests/ephemeral caches.
- **Reason:** Eliminates runtime type dispatch and redundant per-listener decoding on codec entries, avoids allocating controllers for read/write-only keys, prevents cross-instance/test leakage by keeping channels instance-scoped, and keeps `SharedPreferencesStorage` isolated from domain/UI tests.
- **Alternative rejected:** Single static channel map (leaks state between instances and tests), per-type channel fields for every custom type, and eager controller allocation on entry construction.
