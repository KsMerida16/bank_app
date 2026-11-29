# Graph Report - bank_app  (2026-11-29)

## Corpus Check
- 299 files · ~50,349 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 59 file(s) not represented in the graph (top: (none) 10, .xcconfig 8, .xml 7)

## Summary
- 2240 nodes · 3360 edges · 122 communities (106 shown, 16 thin omitted)
- Extraction: 98% EXTRACTED · 2% INFERRED · 0% AMBIGUOUS · INFERRED: 75 edges (avg confidence: 0.87)
- Token cost: 358,583 input · 0 output

## Community Hubs (Navigation)
- Localization Strings (all)
- Spanish Localization
- English Localization
- Dashboard Screen
- CI Workflow
- Transfers Data Layer
- Dashboard State & User Repo
- Notifications State
- Pubspec Dependencies
- iOS Runner & Plugins
- Account Summary Widgets
- App Logger
- GoRouter Navigation
- Movements Data Layer
- Catalogs Data Layer
- Login & Dashboard Views
- Users Data Layer
- Transfer Function Test Fakes
- Domain Use Cases
- Agent Guide & Conventions
- Language Model (Freezed)
- Home Dashboard Page
- Linux Runner Native
- App Theme & Color Utils
- Sign-In Screen
- Firebase Emulators & Errors
- Firestore Accounts Source
- Account Model (Freezed)
- Auth Repository & DI
- Catalog Entity (Freezed)
- Movement Model (Freezed)
- Card Model (Freezed)
- Auth Model (Freezed)
- Push Notification Service
- Cards Carousel Widget
- Catalog Model (Freezed)
- User Model (Freezed)
- Auth Password Model (Freezed)
- Movement Entity (Freezed)
- Transfer Rules Tests
- Accounts Repository & Mappers
- User Entity (Freezed)
- Win32 Window
- Account Entity (Freezed)
- Language State (Freezed)
- Transfer Cloud Function
- Light Color Palette
- Transfer View & Notifier
- Transfer Money Math Tests
- Windows Flutter Window
- Typed Failures
- AppColors Theme Extension
- BankCard Entity (Freezed)
- Firestore Data Model (screenshots)
- Firebase Auth Data Source
- Dark Color Palette
- Sprint 4 Documentation
- Firestore Collection Constants
- Transfers Spec & Plan
- Notification Item Widget
- Language Repository
- Environment Config
- Cards Data Layer
- Auth Test Mocks
- Home Screen UI (screenshots)
- Firestore Cards & CVV (screenshot)
- Windows Runner Entry
- Sign-In State
- Receive Sheet Widget
- Transaction Tile Widget
- Linux CMake Build
- Notifications Tests
- Windows Plugin Registration
- API Constants & Dev Entry
- Sign-Out Notifier
- Language Local Storage
- Language Notifier
- Architecture & DI Docs
- Theme Controller
- AppNotification Entity
- Asset Paths
- Seed Tool Package
- Web Manifest
- Notifications Spec
- Firestore Seed Script
- Win32 DPI Helpers
- Rubric Evidence Map
- Sign-Out State
- Lint Rules
- Paginated Movements Spec
- Colors Scope
- API Interceptor
- Legacy Core Colors
- Local Storage
- Sign-In Notifier
- App Constants
- Authentication Spec
- Dio API Client
- Dashboard Page Routes
- TransferRequest Entity
- Localization Delegate
- Python Function Deps
- Logo & Background Assets
- Language Catalog
- MCP Config
- Win32 Point
- Win32 Size
- Android MainActivity
- Social Login Icons
- User Avatars
- Web Host Page
- iOS Launch README

## God Nodes (most connected - your core abstractions)
1. `Win32Window` - 21 edges
2. `AGENTS.md - Guia para agentes` - 21 edges
3. `dependencies` - 19 edges
4. `freezed` - 16 edges
5. `README BankPick` - 14 edges
6. `Plan Transferencias` - 13 edges
7. `with` - 12 edges
8. `_code_of()` - 12 edges
9. `Arquitectura` - 12 edges
10. `_validate()` - 10 edges

## Surprising Connections (you probably didn't know these)
- `Regla 1 Clean Architecture por feature` --semantically_similar_to--> `Regla de dependencias presentation -> domain <- data`  [INFERRED] [semantically similar]
  specs/constitution.md → AGENTS.md
- `Regla 4 Errores tipados` --references--> `mapToFailure()`  [INFERRED]
  specs/constitution.md → AGENTS.md
- `Paginacion con cursor (startAfter, hasMore)` --semantically_similar_to--> `Pagineo de datos`  [INFERRED] [semantically similar]
  specs/002-movimientos-paginados/spec.md → doc/sprint4/Sprint4-Documentation.md
- `ValidationFailure` --conceptually_related_to--> `Jerarquia sellada Failure (AuthFailure, NetworkFailure, PermissionFailure, NotFoundFailure, ServerFailure, UnknownFailure)`  [INFERRED]
  specs/005-transferencias/tasks.md → docs/ARCHITECTURE.md
- `APPLY_STANDARD_SETTINGS (Linux)` --semantically_similar_to--> `APPLY_STANDARD_SETTINGS (Windows)`  [INFERRED] [semantically similar]
  linux/CMakeLists.txt → windows/CMakeLists.txt

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **SDD spec/plan/tasks artifact triad** — specs_template_spec, specs_template_plan, specs_template_tasks, agents_spec_driven_development, specs_constitution [EXTRACTED 1.00]
- **Flujo de transferencia app -> Cloud Function** — specs_005_transferencias_plan_transfernotifier, specs_005_transferencias_plan_transfer_domain, specs_005_transferencias_plan_transfersrepositoryimpl, specs_005_transferencias_plan_transfersfunctionsdatasource, specs_005_transferencias_plan_transfer_funds, specs_005_transferencias_plan_transfer_rules, specs_005_transferencias_spec_atomic_transaction [INFERRED 0.85]
- **Manejo de errores tipados** — agents_failure, docs_architecture_failure_hierarchy, agents_maptofailure, specs_005_transferencias_tasks_validationfailure, specs_constitution_errores_tipados [INFERRED 0.95]
- **Windows desktop CMake build pipeline** — windows_cmakelists, windows_flutter_cmakelists, windows_runner_cmakelists, windows_flutter_cmakelists_flutter_assemble, windows_flutter_cmakelists_flutter_wrapper_app [EXTRACTED 1.00]
- **Linux desktop CMake build pipeline** — linux_cmakelists, linux_flutter_cmakelists, linux_runner_cmakelists, linux_flutter_cmakelists_flutter_assemble [EXTRACTED 1.00]
- **Session lifecycle: Sign In -> Home -> Logout** — doc_sprint4_img_login_login_screen, doc_sprint4_img_accounts_accounts_screen, doc_sprint4_img_logout_logout_dialog [INFERRED 0.75]
- **Home dashboard layout shared by account and card views** — doc_sprint4_img_accounts_quick_actions, doc_sprint4_img_accounts_transactions_list, doc_sprint4_img_accounts_bottom_navigation, doc_sprint4_img_accounts_account_carousel_card, doc_sprint4_img_cards_bank_card_widget [INFERRED 0.85]
- **Firestore Bank Data Model** — doc_sprint4_img_firebase_accounts_accounts_collection, doc_sprint4_img_firebase_accounts_cards_collection, doc_sprint4_img_firebase_accounts_movs_collection, doc_sprint4_img_firebase_accounts_users_collection, doc_sprint4_img_firebase_accounts_catalogs_collection [EXTRACTED 1.00]
- **Home Screen Backed by Firestore Data** — doc_sprint4_img_movs_home_screen, doc_sprint4_img_movs_card_carousel, doc_sprint4_img_movs_transactions_list, doc_sprint4_img_firebase_accounts_cards_collection, doc_sprint4_img_firebase_accounts_movs_collection [INFERRED 0.85]
- **BankPick Firestore data model keyed by user_id** — doc_sprint4_img_firebase_users_users_collection, doc_sprint4_img_firebase_cards_cards_collection, doc_sprint4_img_firebase_movs_movs_collection, doc_sprint4_img_firebase_movs_accounts_collection [INFERRED 0.85]
- **BankPick logo theme variants** — assets_logo_bankpick_logo, assets_logo_dark_dark_logo, assets_logo_light_light_logo [INFERRED 0.95]
- **Social login provider icons** — assets_apple_apple_login_icon, assets_facebook_facebook_login_icon, assets_google_google_login_icon [INFERRED 0.75]

## Communities (122 total, 16 thin omitted)

### Community 0 - "Localization Strings (all)"
Cohesion: 0.02
Nodes (97): accountNumber, ach, amount, back, backTooltip, biometric, biometricDisabled, biometricEnable (+89 more)

### Community 1 - "Spanish Localization"
Cohesion: 0.02
Nodes (89): accountNumber, ach, amount, back, backTooltip, biometric, biometricDisabled, biometricEnable (+81 more)

### Community 2 - "English Localization"
Cohesion: 0.02
Nodes (89): accountNumber, ach, amount, back, backTooltip, biometric, biometricDisabled, biometricEnable (+81 more)

### Community 3 - "Dashboard Screen"
Cohesion: 0.06
Nodes (42): _Account, amountColor, amountText, bg, _blend, _BottomNavMock, c, _CardChip (+34 more)

### Community 4 - "CI Workflow"
Cohesion: 0.05
Nodes (44): if, name, needs, runs-on, steps, timeout-minutes, concurrency, cancel-in-progress (+36 more)

### Community 5 - "Transfers Data Layer"
Cohesion: 0.06
Nodes (28): TransfersFunctionsDataSource, dataSource, transfer, TransfersRepositoryImpl, transferFundsUseCaseProvider, transfersRepositoryProvider, newBalance, reference (+20 more)

### Community 6 - "Dashboard State & User Repo"
Cohesion: 0.07
Nodes (37): _, _accounts, _cards, DashboardStatePatterns, hashCode, hasMoreMovements, identical, isLoadingMoreMovements (+29 more)

### Community 7 - "Notifications State"
Cohesion: 0.06
Nodes (30): addNotification, build, clearNotifications, markAllAsRead, markAsRead, NotificationsNotifier, notificationsNotifierProvider, removeNotification (+22 more)

### Community 8 - "Pubspec Dependencies"
Cohesion: 0.05
Nodes (41): dependencies, cloud_firestore, cloud_functions, cupertino_icons, dio, firebase_auth, firebase_core, firebase_messaging (+33 more)

### Community 9 - "iOS Runner & Plugins"
Cohesion: 0.06
Nodes (19): cloud_firestore, cloud_functions, Cocoa, firebase_auth, firebase_core, firebase_messaging, Flutter, flutter_local_notifications (+11 more)

### Community 10 - "Account Summary Widgets"
Cohesion: 0.06
Nodes (27): account, AccountSummaryCard, build, c, _formatAccountNumber, userName, build, c (+19 more)

### Community 11 - "App Logger"
Cohesion: 0.06
Nodes (21): AppLogger, debug, error, info, _log, warning, goRouterProvider, android (+13 more)

### Community 12 - "GoRouter Navigation"
Cohesion: 0.06
Nodes (26): changePassword, changePasswordLocation, contact, contactLocation, dashboard, dashboardLocation, history, historyLocation (+18 more)

### Community 13 - "Movements Data Layer"
Cohesion: 0.08
Nodes (20): FirebaseMovementsDataSource, getMovements, getMovementsByPage, _movementsDataSource, MovementsRepositoryImpl, getMovsByPageUseCaseProvider, movementsRepositoryProvider, getMovements (+12 more)

### Community 14 - "Catalogs Data Layer"
Cohesion: 0.07
Nodes (21): FirebaseCatalogsDataSource, CatalogsRepositoryImpl, _firebaseCatalogsDataSource, getCatalogsByTable, CatalogRepository, getCatalogsByTable, _catalogRepository, execute (+13 more)

### Community 15 - "Login & Dashboard Views"
Cohesion: 0.07
Nodes (17): build, LoginPage, createState, _iconForCategory, _resolveDashboardUserId, userGender, userImage, userName (+9 more)

### Community 16 - "Users Data Layer"
Cohesion: 0.08
Nodes (20): FirestoreUsersDataSource, toEntity, UserModelMapper, _firestoreUsersDataSource, getUser, _firebaseAuthenticationDataSource, _firestoreUsersDataSource, getAccessToken (+12 more)

### Community 17 - "Transfer Function Test Fakes"
Cohesion: 0.08
Nodes (7): FakeCollection, FakeDb, FakeQuery, FakeRef, FakeSnap, FakeTransaction, store()

### Community 18 - "Domain Use Cases"
Cohesion: 0.08
Nodes (25): GetAccountsUseCase, GetCardsUseCase, GetUserUseCase, GetMovsByPageUseCase, _getAccountsUseCase, _getCardsUseCase, _getMovementsUseCase, _getUserUseCase (+17 more)

### Community 19 - "Agent Guide & Conventions"
Cohesion: 0.10
Nodes (18): AGENTS.md - Guia para agentes, Cloud Functions en Python (functions/), Conventional Commits, firestore.rules, go_router, l10n ARB (en/es), MCP (Firebase MCP, GitHub MCP), Riverpod (+10 more)

### Community 20 - "Language Model (Freezed)"
Cohesion: 0.10
Nodes (26): _, class, code, hashCode, identical, LanguageModelPatterns, name, null (+18 more)

### Community 21 - "Home Dashboard Page"
Cohesion: 0.09
Nodes (20): _goToNotifications, signInRiverpodProvider, build, HeaderWidget, initState, dashboardNotifierProvider, build, build (+12 more)

### Community 22 - "Linux Runner Native"
Cohesion: 0.09
Nodes (14): fl_register_plugins(), main(), first_frame_cb(), my_application_activate(), my_application_class_init(), my_application_dispose(), my_application_init(), my_application_local_command_line() (+6 more)

### Community 23 - "App Theme & Color Utils"
Cohesion: 0.07
Nodes (19): AppTheme, lightTheme, blendColors, bg, build, fg, icon, onTap (+11 more)

### Community 24 - "Sign-In Screen"
Cohesion: 0.09
Nodes (18): BodyWidget, _BodyWidgetState, c, createState, CtxColors, deactivate, didChangeDependencies, didUpdateWidget (+10 more)

### Community 25 - "Firebase Emulators & Errors"
Cohesion: 0.09
Nodes (15): connectToEmulators, _emulatorHost, useEmulator, _authMessage, error, mapToFailure, prefix, _firebaseAuth (+7 more)

### Community 26 - "Firestore Accounts Source"
Cohesion: 0.11
Nodes (15): addAccount, FirebaseAccountsDataSource, _firestore, getAccountsByUserId, addCard, _firestore, getCardsByUserId, _firestore (+7 more)

### Community 27 - "Account Model (Freezed)"
Cohesion: 0.14
Nodes (19): _, AccountModelPatterns, class, hashCode, identical, null, operator, orElse (+11 more)

### Community 28 - "Auth Repository & DI"
Cohesion: 0.11
Nodes (17): AuthenticationRepositoryImpl, authenticationRepositoryProvider, firebaseAuthenticationDataSourceProvider, signedInUseCaseProvider, signInUseCaseProvider, signOutUseCaseProvider, AuthenticationRepository, _authenticationRepository (+9 more)

### Community 29 - "Catalog Entity (Freezed)"
Cohesion: 0.15
Nodes (18): CatalogPatterns, class, hashCode, identical, null, operator, orElse, _self (+10 more)

### Community 30 - "Movement Model (Freezed)"
Cohesion: 0.16
Nodes (19): _, class, hashCode, identical, MovementModelPatterns, null, operator, orElse (+11 more)

### Community 31 - "Card Model (Freezed)"
Cohesion: 0.17
Nodes (18): _, CardModelPatterns, class, hashCode, identical, null, operator, orElse (+10 more)

### Community 32 - "Auth Model (Freezed)"
Cohesion: 0.17
Nodes (18): _, AuthModelPatterns, class, hashCode, id, identical, null, operator (+10 more)

### Community 33 - "Push Notification Service"
Cohesion: 0.10
Nodes (16): channelId, channelName, _container, _createAppNotification, _firebaseMessaging, _foregroundMessageHandler, _getNotificationType, _handleNotificationTap (+8 more)

### Community 34 - "Cards Carousel Widget"
Cohesion: 0.11
Nodes (16): account, accounts, build, c, card, cards, CardsCarousel, _CardsCarouselState (+8 more)

### Community 35 - "Catalog Model (Freezed)"
Cohesion: 0.18
Nodes (17): _, CatalogModelPatterns, class, hashCode, identical, null, operator, orElse (+9 more)

### Community 36 - "User Model (Freezed)"
Cohesion: 0.18
Nodes (17): _, class, hashCode, identical, null, operator, orElse, _self (+9 more)

### Community 37 - "Auth Password Model (Freezed)"
Cohesion: 0.18
Nodes (17): _, class, hashCode, identical, null, operator, orElse, _self (+9 more)

### Community 38 - "Movement Entity (Freezed)"
Cohesion: 0.18
Nodes (18): _, class, date, hashCode, identical, MovementPatterns, null, operator (+10 more)

### Community 39 - "Transfer Rules Tests"
Cohesion: 0.22
Nodes (16): _code_of(), test_clean_note_normaliza_y_limita(), test_cuenta_destino_inexistente(), test_cuenta_origen_inexistente(), test_monedas_distintas(), test_no_se_puede_transferir_desde_cuenta_ajena(), test_origen_y_destino_iguales(), test_parse_amount_acepta_numeros_y_texto() (+8 more)

### Community 40 - "Accounts Repository & Mappers"
Cohesion: 0.13
Nodes (9): toEntity, AccountsRepositoryImpl, _firebaseAccountsDataSource, getAccountsByUserId, AccountsRepository, getAccountsByUserId, _accountsRepository, execute (+1 more)

### Community 41 - "User Entity (Freezed)"
Cohesion: 0.19
Nodes (17): class, email, hashCode, identical, null, operator, orElse, _self (+9 more)

### Community 42 - "Win32 Window"
Cohesion: 0.16
Nodes (6): EnableNonClientDpiScaling, Scale(), Win32Window::Win32Window(), WindowClassRegistrar, class_registered_, instance_

### Community 43 - "Account Entity (Freezed)"
Cohesion: 0.21
Nodes (15): _, AccountPatterns, accountUserId, class, hashCode, identical, null, operator (+7 more)

### Community 44 - "Language State (Freezed)"
Cohesion: 0.21
Nodes (15): _, class, hashCode, identical, LanguageStatePatterns, locale, null, operator (+7 more)

### Community 45 - "Transfer Cloud Function"
Cohesion: 0.14
Nodes (5): _execute_transfer(), _required_text(), transfer_funds(), clean_note(), TransferError

### Community 46 - "Light Color Palette"
Cohesion: 0.11
Nodes (16): background, divider, error, fieldBorder, fieldFill, icon, onPrimary, overlay (+8 more)

### Community 47 - "Transfer View & Notifier"
Cohesion: 0.12
Nodes (16): HomeDashboardPage, transferNotifierProvider, _accountController, _accounts, _amountController, _box, createState, dispose (+8 more)

### Community 48 - "Transfer Money Math Tests"
Cohesion: 0.20
Nodes (10): run(), test_apply_transfer_mueve_el_dinero_sin_errores_de_punto_flotante(), test_build_movements_formato_de_la_app(), test_la_descripcion_no_expone_el_numero_completo(), test_los_timestamps_son_unicos_aunque_las_cuentas_sean_del_mismo_usuario(), apply_transfer(), _balance(), build_movements() (+2 more)

### Community 49 - "Windows Flutter Window"
Cohesion: 0.12
Nodes (4): FlutterWindow, flutter_controller_, FlutterWindow::FlutterWindow(), project_

### Community 50 - "Typed Failures"
Cohesion: 0.19
Nodes (14): AuthFailure, cause, code, Failure, message, NetworkFailure, NotFoundFailure, PermissionFailure (+6 more)

### Community 51 - "AppColors Theme Extension"
Cohesion: 0.11
Nodes (17): AppColors, background, divider, error, fieldBorder, fieldFill, icon, onPrimary (+9 more)

### Community 52 - "BankCard Entity (Freezed)"
Cohesion: 0.23
Nodes (15): _, BankCardPatterns, cardUserId, class, hashCode, identical, null, operator (+7 more)

### Community 53 - "Firestore Data Model (screenshots)"
Cohesion: 0.15
Nodes (17): Account Document Fields (balance, currency, name, number, type, user_id), accounts Collection, cards Collection, catalogs Collection, Cloud Firestore Database (bankpick), movs Collection, users Collection, Email/Password Sign-in Provider (+9 more)

### Community 54 - "Firebase Auth Data Source"
Cohesion: 0.14
Nodes (11): FirebaseAuthenticationDataSource, MockAuthenticationRepository, MockAuthDataSource, auth, credentials, dataSource, main, MockFirebaseAuth (+3 more)

### Community 55 - "Dark Color Palette"
Cohesion: 0.12
Nodes (16): background, divider, error, fieldBorder, fieldFill, icon, onPrimary, overlay (+8 more)

### Community 56 - "Sprint 4 Documentation"
Cohesion: 0.17
Nodes (16): Sprint 4 Documentation, Coleccion accounts, Coleccion cards, David Guerra, Firebase Authentication (email/password), Keilly Figeroa, Coleccion movs, Pagineo de datos (+8 more)

### Community 57 - "Firestore Collection Constants"
Cohesion: 0.12
Nodes (14): accounts, accountsKey, AppFirebaseCollections, AppFirebaseKeys, AppFirebasePaginationConstants, cards, cardsKey, catalogs (+6 more)

### Community 58 - "Transfers Spec & Plan"
Cohesion: 0.20
Nodes (14): Firebase emulators (USE_EMULATOR), Plan Transferencias, TransferRequest / TransferReceipt / TransfersRepository / TransferFundsUseCase, transfer_funds (callable function), transfer_rules.py (parse_amount, clean_note, validate_transfer, apply_transfer, build_movements), TransferNotifier + TransferPage, TransfersFunctionsDataSource, TransfersRepositoryImpl (+6 more)

### Community 59 - "Notification Item Widget"
Cohesion: 0.13
Nodes (12): build, _formatDate, _getIcon, notification, NotificationItem, onTap, build, displayName (+4 more)

### Community 60 - "Language Repository"
Cohesion: 0.16
Nodes (10): LanguageRepositoryImpl, changeLanguage, getCurrentLanguage, LanguageRepository, call, ChangeLanguageUseCase, repository, call (+2 more)

### Community 61 - "Environment Config"
Cohesion: 0.14
Nodes (8): apiBaseUrl, apiKey, Env, Environment, initialize, _instance, load, _values

### Community 62 - "Cards Data Layer"
Cohesion: 0.18
Nodes (8): FirebaseCardsDataSource, CardsRepositoryImpl, _firebaseCardsDataSource, getCardsByUserId, CardsRepository, getCardsByUserId, _cardsRepository, execute

### Community 63 - "Auth Test Mocks"
Cohesion: 0.18
Nodes (6): main, Mock, main, Mock, notifier, repository

### Community 64 - "Home Screen UI (screenshots)"
Cohesion: 0.22
Nodes (13): Account Card in Carousel (Cuenta Monetary $200.00, 1000 000001), Accounts Home Screen (Monetary Account Card), Bottom Navigation Bar (Home, My Cards, Statistics, Settings), Quick Actions Row (Sent, Receive, Loan, Refresh), Transactions List (Apple, Spotify, Services), Bank Card Widget (number, holder, expiry, CVV, Mastercard), Cards Home Screen (Bank Card Carousel), BankPick Brand (+5 more)

### Community 65 - "Firestore Cards & CVV (screenshot)"
Cohesion: 0.21
Nodes (13): card_cvv field (plain-text CVV), cards collection, Cloud Firestore (default) database - bankpick project, Firebase Console: Firestore cards collection, Firebase Cloud Messaging notification campaigns, BankPick: Registro exitoso notification, Firebase Console: Cloud Messaging campaigns, BankPick: Mensaje de validacion (Validaciones segment) (+5 more)

### Community 66 - "Windows Runner Entry"
Cohesion: 0.19
Nodes (4): wWinMain(), CreateAndAttachConsole(), GetCommandLineArguments(), Utf8FromUtf16()

### Community 67 - "Sign-In State"
Cohesion: 0.22
Nodes (12): errorMessage, logged, SignInCheckingCacheState, SignInErrorState, SignInInitialState, SignInLoadingState, SignInState, SignInSuccessState (+4 more)

### Community 68 - "Receive Sheet Widget"
Cohesion: 0.15
Nodes (9): account, _AccountRow, build, c, holderName, showReceiveSheet, t, buildTheme (+1 more)

### Community 69 - "Transaction Tile Widget"
Cohesion: 0.15
Nodes (11): amountColor, amountText, build, c, child, CircleBrand, DividerLine, leading (+3 more)

### Community 70 - "Linux CMake Build"
Cohesion: 0.21
Nodes (12): Linux project CMakeLists (bank_app, GTK), APPLY_STANDARD_SETTINGS (Linux), Linux Flutter build rules CMakeLists, flutter_assemble target (Linux), Linux runner CMakeLists (executable), Windows project CMakeLists (bank_app), APPLY_STANDARD_SETTINGS (Windows), Windows Flutter build rules CMakeLists (+4 more)

### Community 71 - "Notifications Tests"
Cohesion: 0.15
Nodes (7): main, _wrap, container, main, _n, notifier, state

### Community 72 - "Windows Plugin Registration"
Cohesion: 0.19
Nodes (5): RegisterPlugins(), Win32Window, child_content_, quit_on_close_, window_handle_

### Community 73 - "API Constants & Dev Entry"
Cohesion: 0.18
Nodes (6): ApiConsts, base, login, users, main, main

### Community 74 - "Sign-Out Notifier"
Cohesion: 0.17
Nodes (7): SignInNotifier, DashboardNotifier, signOut, SignOutNotifier, signOutRiverpodProvider, _signOutUseCase, TransferNotifier

### Community 75 - "Language Local Storage"
Cohesion: 0.18
Nodes (8): getLanguage, _keyCode, _keyName, LanguageLocalDatasource, saveLanguage, changeLanguage, datasource, getCurrentLanguage

### Community 76 - "Language Notifier"
Cohesion: 0.18
Nodes (7): changeLanguage, LanguageNotifier, _loadLanguage, changeLanguageUseCaseProvider, getLanguageUseCaseProvider, languageDatasourceProvider, languageRepositoryProvider

### Community 77 - "Architecture & DI Docs"
Cohesion: 0.24
Nodes (9): Failure, mapToFailure(), Arquitectura, lib/core (codigo compartido), core/di/core_providers.dart (composition root), Jerarquia sellada Failure (AuthFailure, NetworkFailure, PermissionFailure, NotFoundFailure, ServerFailure, UnknownFailure), lib/features (auth, dashboard, notifications, settings, history, transfers), Deuda tecnica conocida (+1 more)

### Community 78 - "Theme Controller"
Cohesion: 0.18
Nodes (5): _mode, setMode, ThemeController, setThemeMode, themeModeNotifier

### Community 80 - "AppNotification Entity"
Cohesion: 0.18
Nodes (9): AppNotification, copyWith, id, isRead, message, NotificationType, receivedAt, title (+1 more)

### Community 81 - "Asset Paths"
Cohesion: 0.18
Nodes (10): appleIcon, Assets, avatarHe, avatarShe, facebookIcon, googleIcon, loginBackground, logo (+2 more)

### Community 82 - "Seed Tool Package"
Cohesion: 0.20
Nodes (10): firebase-admin, dependencies, firebase-admin@^13.0.0, description, name, private, scripts, dry-run (+2 more)

### Community 83 - "Web Manifest"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 84 - "Notifications Spec"
Cohesion: 0.27
Nodes (10): AppLogger, Firebase Cloud Messaging (FCM), Plan Notificaciones, NotificationsNotifier, NotificationsPage + NotificationItem, NotificationsService, Spec 003 Notificaciones push (HU 4.3), Token FCM (+2 more)

### Community 85 - "Firestore Seed Script"
Cohesion: 0.33
Nodes (8): buildDocsForUser(), CATALOGS, CATEGORIES, DEMO_USERS, main(), pad(), printSummary(), rng()

### Community 87 - "Rubric Evidence Map"
Cohesion: 0.22
Nodes (9): Mapa de evidencias vs rubrica, Competencia Arquitectura Mobile, Competencia DevOps y CI/CD, Competencia Integracion Backend, Competencia Manejo de Estado, Competencia Performance, Competencia Seguridad y Autenticacion, Competencia Testing y Calidad (+1 more)

### Community 88 - "Sign-Out State"
Cohesion: 0.33
Nodes (8): errorMessage, isSignedOut, message, SignOutErrorState, SignOutInitialState, SignOutLoadingState, SignOutState, SignOutSuccessState

### Community 89 - "Lint Rules"
Cohesion: 0.25
Nodes (7): include, linter, rules, always_use_package_imports, avoid_print, prefer_const_constructors, sort_constructors_first

### Community 90 - "Paginated Movements Spec"
Cohesion: 0.46
Nodes (7): DashboardNotifier, FirebaseMovementsDataSource, GetMovsByPageUseCase, MovementsRepository, MovementsRepositoryImpl, Plan Movimientos, AppFirebasePaginationConstants.defaultLimit

### Community 91 - "Colors Scope"
Cohesion: 0.25
Nodes (5): AppColorsScope, c, colors, of, updateShouldNotify

### Community 92 - "API Interceptor"
Cohesion: 0.25
Nodes (4): ApiInterceptor, onError, onRequest, onResponse

### Community 93 - "Legacy Core Colors"
Cohesion: 0.25
Nodes (6): AppColors, background, card, primary, textPrimary, textSecondary

### Community 94 - "Local Storage"
Cohesion: 0.25
Nodes (4): init, _instance, LocalStorage, prefs

### Community 95 - "Sign-In Notifier"
Cohesion: 0.25
Nodes (6): checkIfLogged, _isSignedInUseCase, login, loginWithFacebook, _signInUseCase, signOut

### Community 96 - "App Constants"
Cohesion: 0.29
Nodes (4): Consts, defaultAccountBalance, overDraftLimitPercentage, sessionTokenKey

### Community 97 - "Authentication Spec"
Cohesion: 0.48
Nodes (7): Plan Autenticacion, AuthenticationRepository, AuthenticationRepositoryImpl, FirebaseAuthenticationDataSource, goRouterProvider, SignInNotifier, SignInUseCase / SignedInUseCase / SignOutUseCase

### Community 100 - "Dio API Client"
Cohesion: 0.33
Nodes (3): ApiClient, dio, post

### Community 102 - "TransferRequest Entity"
Cohesion: 0.33
Nodes (5): amount, fromAccountNumber, note, toAccountNumber, TransferRequest

### Community 103 - "Localization Delegate"
Cohesion: 0.33
Nodes (5): AppLocalizations, _AppLocalizationsDelegate, AppLocalizationsEn, AppLocalizationsEs, of

### Community 104 - "Python Function Deps"
Cohesion: 0.40
Nodes (5): requirements.txt (Cloud Functions deps), requirements-dev.txt (Python dev deps), pytest>=8.0, firebase-admin>=6.5.0, firebase_functions>=0.4.0

### Community 105 - "Logo & Background Assets"
Cohesion: 0.67
Nodes (4): Vintage Paper Collage Background, BankPick Logo (main), BankPick Logo (dark theme, white wordmark), BankPick Logo (light theme, dark wordmark)

### Community 106 - "Language Catalog"
Cohesion: 0.50
Nodes (3): _, LanguageCatalog, languages

### Community 107 - "MCP Config"
Cohesion: 0.50
Nodes (3): npx, firebase, github

### Community 108 - "Win32 Point"
Cohesion: 0.50
Nodes (3): Point, x, y

### Community 109 - "Win32 Size"
Cohesion: 0.50
Nodes (3): Size, height, width

### Community 111 - "Social Login Icons"
Cohesion: 0.67
Nodes (3): Apple Sign-In Icon, Facebook Sign-In Icon, Google Sign-In Icon

## Ambiguous Edges - Review These
- `Transactions List` → `catalogs Collection`  [AMBIGUOUS]
  doc/sprint4/img/Movs.jpg · relation: shares_data_with
- `BankPick Logo (main)` → `Vintage Paper Collage Background`  [AMBIGUOUS]
  assets/background.png · relation: conceptually_related_to

## Knowledge Gaps
- **896 isolated node(s):** `npx`, `_firestore`, `getAccountsByUserId`, `addAccount`, `_firestore` (+891 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 1182 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **16 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `AppNotification` connect `AppNotification Entity` to `Notification Item Widget`?**
  _High betweenness centrality (0.101) - this node is a cross-community bridge._
- **What connects `npx`, `_firestore`, `getAccountsByUserId` to the rest of the system?**
  _896 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Localization Strings (all)` be split into smaller, more focused modules?**
  _Cohesion score 0.019801980198019802 - nodes in this community are weakly interconnected._
- **Why does `Arquitectura` connect `Architecture & DI Docs` to `Paginated Movements Spec`, `Agent Guide & Conventions`, `GoRouter Navigation`, `Rubric Evidence Map`?**
  _High betweenness centrality (0.054) - this node is a cross-community bridge._
- **Should `Spanish Localization` be split into smaller, more focused modules?**
  _Cohesion score 0.02197802197802198 - nodes in this community are weakly interconnected._

### Low-confidence Hints
_AMBIGUOUS edges — the extractor was unsure. Verify before acting on these._

- **What is the exact relationship between `Transactions List` and `catalogs Collection`?**
  _Edge tagged AMBIGUOUS (relation: shares_data_with) - confidence is low._
- **What is the exact relationship between `BankPick Logo (main)` and `Vintage Paper Collage Background`?**
  _Edge tagged AMBIGUOUS (relation: conceptually_related_to) - confidence is low._