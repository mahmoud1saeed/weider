# Weider Codebase Audit (Read-Only)

**Scope:** `pubspec.yaml`, `lib/main.dart`, DI/routing, `lib/core/`, `lib/features/`, `assets/`, and `test/` (168 Dart files, ~9,717 LOC).  
**Status:** Zero code modified.

---

## 1. Current Stack & Structure

### Actual Stack
| Concern | Current Implementation | Notes |
|---|---|---|
| **State Management** | `flutter_bloc` (`Cubit`) + `bloc` | `UserCubit`, `UserFormCubit`, `UserImageCubit`, `LocaleCubit`, `ImportFileCubit`, `ExportFileCubit` |
| **DI** | `get_it` (`sl` in `lib/core/dependency_injection/di.dart`) | Centralized `initDI()`, registers `Hive.box<UserModel>`, `DioGeneric`, services, datasources, repos, usecases, cubits |
| **Routing** | `MaterialApp.onGenerateRoute` (`lib/core/routes.dart`) | Imperative `Navigator 1.0` (`ScreensName`); `go_router` is not used |
| **Local Storage** | `hive_flutter` + `shared_preferences` + local file storage (`ImageManager`) | `UserModel` & `SubscriptionModel` Hive adapters; `SharedPrefManager` for migration flag |
| **Remote / Sync** | `cloud_firestore` + `firebase_auth` + `google_sign_in` + `dio` (Cloudinary) | Auth flow (`WelcomeScreen`) is currently bypassed in `lib/main.dart` (`initialRoute: ScreensName.home`) |
| **Backup / Sharing** | `csv` + `archive` + `file_picker` + `share_plus` + `share_handler` | ZIP (`users.csv` + `images/`) export/import and incoming ZIP share receiver |
| **Notifications & L10n** | `flutter_local_notifications` + `timezone`, `flutter_localizations` + `intl` (`lib/l10n/*.arb`) | Arabic/English supported |

### Feature & Clean Architecture Boundary Violations
- **Presentation importing `data/` models & `core/services/` directly:**
  - `lib/features/user/presentation/controllers/user_cubit/user_cubit.dart` and `user_form_cubit.dart` import `UserModel`, `SubscriptionModel`, and `UserFormDto` directly instead of domain entities.
  - 15+ screens/widgets import `UserModel` / `UserFormDto` directly (e.g., `put_user_screen.dart`, `users_list_screen.dart`, `user_info_screen.dart`, `details_list.dart`, `user_card.dart`, `renew_membership_dialog.dart`).
  - `lib/features/Authentication/presentation/view/welcome_screen.dart` calls `FirebaseAuthenticationService.signInWithGoogle()` directly from the widget.
- **Domain importing `data/` models & Flutter/platform plugins:**
  - `lib/features/user/domain/repo_interface/user_repo_interface.dart`, `lib/features/user/domain/usecases/store_user_use_case.dart`, `lib/features/user/domain/services/income_calculator.dart`, `lib/features/sharing_file/domain/repos/file_repo_interface.dart`, and `export_file_use_case.dart` all import `UserModel` from `data/models/`.
  - `lib/features/user/domain/services/phone_call_service.dart` and `whatsapp_chat_service.dart` import `package:url_launcher/url_launcher.dart`.
  - `lib/features/user/domain/services/notifications/local_notification_adapter.dart` lives in `domain/` while importing `flutter_local_notifications`, `lib/main.dart` (`navigatorKey`), and `lib/core/routes.dart`.
  - `lib/features/user/domain/usecases/store_user_use_case.dart` hardcodes Arabic notification copy directly in the use case.
- **Inconsistent feature structure:**
  - `lib/features/me/` (`me_screen.dart`, `my_animated_name.dart`) has no `presentation/domain/data` split.
  - Stray files at feature root: `lib/features/colors.dart` (`MyColorPage`) and `lib/features/test.dart` (commented out).
  - `lib/features/user/data/models/user_model/user_json.json` sits inside `lib/`.

---

## 2. Lightness (Bloat)

### Unused / Misplaced Dependencies in `pubspec.yaml`
- **Completely unreferenced in `lib/` (9 packages):**
  - `device_preview`, `flutter_image_compress`, `network_info_plus`, `qr_flutter`, `shelf`, `shelf_router`, `shelf_static`, `cloudinary_flutter`, `cloudinary_url_gen`, `cloudinary_api`, `connectivity_plus` *(11 packages total — none imported in `lib/`)*.
- **Build/CLI tools under `dependencies:` instead of `dev_dependencies:`:**
  - `flutter_launcher_icons`, `flutter_native_splash`.
- **Direct `bloc` dependency:** Only imported once in `user_form_cubit.dart` (`flutter_bloc` already re-exports `Cubit`).

### Unreferenced / Dead Code & Commented-Out Files
- **Dead / unreferenced Dart files (16+):**
  - `lib/features/test.dart` (all commented out), `lib/features/colors.dart` (`MyColorPage`, unused).
  - `lib/features/user/domain/entities/user_entity.dart` and `lib/features/user/domain/usecases/get_all_users_usecase.dart` (all commented out).
  - `lib/features/user/presentation/widgets/renew_dialog.dart` (commented-out duplicate of `renew_fom_widget/renew_membership_dialog.dart`).
  - `lib/features/Authentication/data/` (`app_user_auth_data_source.dart`, `app_user_credential.dart`, `login_request_dto.dart`, `login_response_dto.dart`) and `domain/entities/app_user.dart` (unused).
  - `lib/core/utils/select_and_save_image.dart` (duplicated by `lib/core/services/image_picker_service.dart`).
  - `lib/core/services/notification_prepared.dart`, `lib/core/helpers/parse_field.dart`, `lib/core/apis_helper/api_result.dart`, `lib/core/extension/text_extension.dart`, `lib/core/theme/theme_extensions/text_theme_extension.dart`, `lib/core/utils/widgets/rounded_container.dart`, `lib/features/user/domain/services/notifications/notification_payload.dart`.
- **Commented-out blocks** in `lib/main.dart`, `home_screen.dart`, `user_repo_impl.dart`, `user_state.dart`, `custom_text_input_field.dart`, `zip_service.dart`, `file_data_source.dart`, `device_info.dart`.

### Heavy & Unreferenced Assets (`assets/`)
- `assets/images/wing.png` (**1,293,441 bytes / ~1.29 MB**) — only referenced in a commented-out line in `home_screen.dart`.
- `assets/images/weider.png` (**566,195 bytes / ~566 KB**) — only used in unreachable `welcome_screen.dart`.
- `assets/images/unkown_person.png` (1,863 bytes) — duplicate of `assets/images/png/unkown_person.png`; unreferenced (`AssetsOnString.png` resolves to `assets/images/png/`).
- `assets/images/svgs/coach.svg` (4,000 bytes) — defined in `AppVectorImages.coach`, never used.
- `assets/i18n/ar.json` & `assets/i18n/en.json` — unreferenced (app uses `lib/l10n/*.arb`).
- `assets/fonts/Cairo-*.ttf` (8 font files, **~753 KB total**) — `fontFamily: 'Cairo'` is commented out in `lib/core/theme/app_theme.dart` and unused in `TextStyles`.

---

## 3. Speed (Performance)

- **Blocking startup sequence in `lib/main.dart`:**
  - `init()` awaits `HiveManager.init()`, `ImageManager.init()`, `MigrationService.migrate()`, `dotenv.load()`, `notificationService.requestPermission()`, `notificationService.init()`, `Firebase.initializeApp()`, and `FirebaseAuthenticationService.init()` sequentially before `runApp()`.
  - `tz.initializeTimeZones()` runs synchronously *after* `init()` (even though `notificationService.init()` already ran).
  - Non-critical startup work (Firebase/GoogleSignIn init, notification permission prompt) delays first frame.
- **Broad rebuilds & redundant recomputation in `UserCubit` UI:**
  - `HomeScreenBody` (`lib/features/user/presentation/widgets/display_users_widgets/display_users_body.dart`) uses `BlocConsumer<UserCubit, UserState>` without `buildWhen`, wrapping `SummarySection` and `AttentionRequiredSection`.
  - `DataListView` (`data_list_view.dart`) uses `BlocBuilder<UserCubit, UserState>` without `buildWhen`, rebuilding the entire member list on `filteredUsers`, `putUser`, or `deleteUser` loading/reset actions.
  - `UserState` getters (`activeUsers`, `inActiveUsers`, `totalMonthPrice` in `user_state.dart`) filter, sort, and calculate `IncomeCalculator.monthlyIncome` on every getter call. `HomeScreenBody.build` invokes `state.activeUsers` twice, `state.inActiveUsers` once, and `state.totalMonthPrice` once per rebuild.
  - `AttentionRequiredSection` (`attention_required_section.dart`) iterates `activeUsers` three separate times with `.where(...)` inside `build()`.
  - `UsersListScreen` (`users_list_screen.dart`) calls `setInitValue(currentChoice, state)` directly inside `build()`, mutating `usersList` and copying lists on every rebuild.
- **Theme rebuilt & `UserCubit` scoped inside `MaterialApp.builder` (`lib/main.dart`):**
  - `LightTheme(context: context).themeData` and `DarkTheme(context: context).themeData` are constructed inside `BlocBuilder<LocaleCubit, Locale>`, and `UserCubit` is provided inside `MaterialApp.builder` rather than the root `MultiBlocProvider`.
- **Uncached/unbounded `FileImage` decoding:**
  - `ImageWithStatus` (`image_with_status.dart`) and `MemberCard` (`member_card.dart`) use `FileImage(ImageManager.getImageFile(...))` without `ResizeImage` or `cacheWidth`/`cacheHeight` (unlike `ImageReview` which sets `600x600`).
- **Missing `const` constructors:** Widely omitted across padding, icons, `Gap`, `SliverGap`, `BoxDecoration`, and widget leaves.

---

## 4. Reliability & Safety

### Critical Runtime Bugs & Data-Safety Risks
1. **Cloudinary exception throws a Dart `Record` instead of `CloudinaryException`:**
   - `lib/core/services/cloudinary_service.dart:41-46` has `throw (CloudinaryException(...),);` (extra parentheses + trailing comma), throwing a `(CloudinaryException,)` record. `toAppException()` falls through to `AppErrorCode.unknown` / `ErrorSource.unknown`.
2. **Background sync can overwrite local Cloudinary URL/publicId on Firestore failure:**
   - `UserDataSourceWithFirestore.storeUser` (`user_remote_data_source.dart:33-41`) saves `imagePath`/`imagePublicId` locally then writes to Firestore. When Firestore fails (currently *always*, because `FirebaseAuth.currentUser == null` in `_ensureAuthenticated`), `UserRepoImpl._syncUser` (`user_repo_impl.dart:69-71`) stores the *original* `user` (`isUserUploaded: false, isImageUploaded: true`) back to Hive with the same `updatedAt`, overwriting the saved `imagePath`/`imagePublicId`.
3. **Unawaited image save race condition:**
   - `ImagePickerService.call` (`lib/core/services/image_picker_service.dart:21`) calls `ImageManager.save(image: picked, imageName: imageName)` without `await`, returning `imageName` before the file exists on disk.
4. **Null crash when saving a new user without entering price:**
   - `DetailsList` (`details_list.dart:281-287`) price `validator` always returns `null`, `UserFormDto.price` defaults to `null`, and `PutUserScreen.saveUser` (`put_user_screen.dart:113`) force-unwraps `collectedUser.price!`.
5. **CSV export/import corruption & crash risks:**
   - `UserToCsvRow` (`user_to_csv_row.dart:10,15`) builds CSV with raw string interpolation instead of `csv` encoder. Commas/newlines in `name` or `note` corrupt columns; `null` fields serialize as literal `"null"`.
   - `UsersFromCSV.readUsers` (`users_from_csv.dart:32`) accesses `rows.first` even though `_extractRows` returns `[]` for empty files (`RangeError`).
6. **`MigrationV1` bug:**
   - `MigrationV1.run()` (`migration_v1.dart:58`) passes `imagePath: null` to `user.copyWith(...)`, which ignores `null` (`imagePath ?? this.imagePath`) and never clears `imagePath`, while resetting `createdAt`/`updatedAt` to `startDate` for all existing users.
7. **Division by zero risk:**
   - `UserModelExtensions.dailyPrice` (`user_model.dart:259`) divides `price / startDate.totalDays(endDate)` without guarding `<= 0` days.
8. **Silent/ignored storage errors in `StoreUserUseCase` & `UserCubit`:**
   - `StoreUserUseCase.call` (`store_user_use_case.dart:31`) ignores the `Either` returned by `_repo.storeUser`.
   - `UserCubit.removeUser` (`user_cubit.dart:81`) ignores the `Either` returned by `_repo.removeUser`. Both emit `RequestStatus.success` even if Hive fails.
9. **`PutUserScreen.saveUser` pops without `mounted` check or failure check:**
   - `put_user_screen.dart:118-119` awaits `putUser` then calls `Navigator.maybePop(context)` unconditionally.
10. **`RenewMembershipDialog` shadow typo:**
    - `renew_membership_dialog.dart:42` uses `Colors.black..withValues(alpha: .5)` (cascade discards result, leaving solid black).

### Lifecycle / Dispose / Stream Leaks
- `HomeScreenBody` (`display_users_body.dart:38,56`) subscribes to `routeObserver` in `didChangeDependencies()` but **never** calls `routeObserver.unsubscribe(this)` in `dispose()`. It also allocates `_searchController` (`line 52`) and never passes it to `sb.SearchBar()` (`line 184`).
- `MyAnimatedName` (`lib/features/me/my_animated_name.dart:19-21`) calls `setState` inside `Future.delayed` without checking `if (!mounted)`.
- `ZipService.extractZip` (`zip_service.dart:68,75`) calls `inputStream.close()` twice in `finally`.

### Catch Blocks & Unsafe Null Assertions (`!`)
- **Broad / unlogged catches:** `welcome_screen.dart:23` logs only `e.runtimeType`; `share_service.dart:31` catches and returns `false` without surfacing error; `file_data_source.dart:28,55` only catches `on AppException`, letting `Error`/`FormatException` escape; `user_local_data_source.dart:32,94` misses `on Error` in `storeUser` and misses `on Exception` in `removeOneUser`.
- **Unsafe `!` hotspots:** `user_local_data_source.dart:28` (`oldUser.updatedAt!`, `user.updatedAt!`), `user_repo_impl.dart:66` (`error!`), `user_cubit.dart:171,181` (`state.users[userId]!`, `oldUser.intervalTime!`), `put_user_screen.dart:110-114`, `user_to_csv_row.dart:10` (`user.intervalTime!`), `active_plan.dart:29`, `subscription_history.dart:21-22`, `firebase_authentication_service.dart:40` (`user.user!.uid`).
- **Missing image `errorBuilder`:** `ImageWithStatus` (`image_with_status.dart:44`) and `MemberCard` (`member_card.dart:35`) crash if `imageName` is set in Hive/CSV but the image file is missing on disk.

### Untested Critical Domain & Data Logic (`test/` is empty — 0 tests)
- `calcSubscriptonEndDate` (`lib/core/utils/end_date_calc.dart`) — month-end clamping (`Jan 31 + 1m -> Feb 28/29`).
- `DateRangeUtils.overlapDays` (`lib/core/utils/date_range_utils.dart`) & `IncomeCalculator.monthlyIncome` (`lib/features/user/domain/services/income_calculator.dart`).
- `ExtensionOnDateTime` (`expireDay`, `totalDays`) & `UserModelExtensions` (`isActive`, `dailyPrice`, `endDate`).
- `normalizeArabic` (`lib/core/helpers/normalize_arabic.dart`).
- `NotificationIdGenerator` (`lib/core/services/notification_generator.dart`) & `StoreUserUseCase` scheduling rules.
- `CsvParser`, `UserToCsvRow`, `UsersFromCSV` round-trip & malformed CSV handling.
- `UserCubit` optimistic add/remove/rollback & `renew` logic.

---

## 5. Action Plan (Prioritized Incremental Tasks)

### Phase 1: Cleanup (Small)
- [x] 1. **Prune unused packages in `pubspec.yaml`:** Removed the 11 unreferenced dependencies (`device_preview`, `flutter_image_compress`, `network_info_plus`, `qr_flutter`, `shelf`, `shelf_router`, `shelf_static`, `cloudinary_flutter`, `cloudinary_url_gen`, `cloudinary_api`, `connectivity_plus`), moved `flutter_launcher_icons` & `flutter_native_splash` to `dev_dependencies`, replaced direct `bloc` import in `lib/features/user/presentation/controllers/user_form_cubit/user_form_cubit.dart` with `flutter_bloc`, and removed `bloc` from `pubspec.yaml`.
- [x] 2. **Remove dead files & unused assets:**
   - Deleted dead Dart files: `lib/features/test.dart`, `lib/features/colors.dart`, `lib/features/user/domain/entities/user_entity.dart`, `lib/features/user/domain/usecases/get_all_users_usecase.dart`, `lib/features/user/presentation/widgets/renew_dialog.dart`, `lib/core/utils/select_and_save_image.dart`, `lib/core/services/notification_prepared.dart`, `lib/core/helpers/parse_field.dart`, `lib/core/apis_helper/api_result.dart`, `lib/core/extension/text_extension.dart`, `lib/core/theme/theme_extensions/text_theme_extension.dart`, `lib/core/utils/widgets/rounded_container.dart`, `lib/features/user/domain/services/notifications/notification_payload.dart` (deferred `lib/features/Authentication/{data,domain}/`).
   - Removed unused assets: `assets/images/wing.png` (1.29 MB), `assets/images/unkown_person.png`, `assets/images/svgs/coach.svg` (+ `AppVectorImages.coach` in `lib/core/utils/images/app_images.dart`), `assets/i18n/`, and `assets/fonts/Cairo-*.ttf` (+ `Cairo` font section in `pubspec.yaml`; kept `assets/images/weider.png` for `flutter_launcher_icons.yaml` & `flutter_native_splash.yaml`).
- [x] **1B. Remove Firebase, Auth, Dio, Dotenv & Cloudinary (Pure Offline-First):**
  - Removed `firebase_core`, `firebase_auth`, `cloud_firestore`, `google_sign_in`, `dio`, `flutter_dotenv`, and `.env` asset entry from `pubspec.yaml` (kept `assets/images/weider.png` for `flutter_launcher_icons.yaml` & `flutter_native_splash.yaml`).
  - Deleted `lib/firebase_options.dart`, `lib/features/Authentication/`, `lib/core/services/{firebase_authentication_service,firebase_firestore_service,cloudinary_service}.dart`, `lib/features/user/data/data_sources/user_remote_data_source.dart`, `lib/core/apis_helper/{api_generic,dio_generic,api_constants}.dart`, `lib/core/apis_helper/errors/api_error_handler.dart`, `lib/core/dtos/cloudinary_upload_response.dart`, and `lib/core/constants/env_keys.dart`.
  - Simplified `lib/main.dart`, `lib/core/routes.dart`, `lib/core/dependency_injection/di.dart`, `lib/features/user/domain/repo_interface/user_repo_interface.dart`, `lib/features/user/data/repos/user_repo_impl.dart`, `lib/core/exceptions.dart`, `lib/core/apis_helper/errors/app_error_model.dart`, and `lib/core/helpers/app_logger.dart` while preserving all `@HiveType`/`@HiveField` schemas in `UserModel` & `SubscriptionModel`.
- [x] **1C. Android & Root Firebase Config Cleanup:**
  - Removed `com.google.gms.google-services` plugin from `android/settings.gradle.kts`, `android/build.gradle.kts`, and `android/app/build.gradle.kts`, and removed `firebase-bom`, `firebase-auth`, and `googleid` from `android/app/build.gradle.kts`.
  - Deleted `android/app/google-services.json`, `.firebaserc`, `firebase.json`, `firestore.indexes.json`, and `firestore.rules` (left `.env` untouched).

### Phase 2: Reliability & Tests (Small → Medium)
- [x] **3. Add core domain/helper unit tests first (`test/`):**
   - Created `test/core/utils/end_date_calc_test.dart`, `test/core/utils/date_range_utils_test.dart`, `test/features/user/domain/income_calculator_test.dart`, `test/core/helpers/normalize_arabic_test.dart`, `test/features/sharing_file/csv_roundtrip_test.dart`, and `test/features/user/presentation/user_cubit_test.dart` (39 passing unit tests).
- [x] **4. Fix critical runtime & data-integrity bugs:**
   - `lib/core/services/cloudinary_service.dart`: Resolved via removal in Phase 1B.
   - `lib/core/services/image_picker_service.dart`: Awaited `ImageManager.save(...)`.
   - `lib/features/user/presentation/widgets/add_edit_users_widgets/details_list.dart` & `lib/features/user/presentation/view/put_user_screen.dart`: Guarded numeric price / null fallbacks, fixed `use_build_context_synchronously`, and popped only when `putUser` succeeds.
   - `lib/features/user/domain/usecases/store_user_use_case.dart`, `lib/features/user/data/data_sources/user_local_data_source.dart`, `lib/features/user/data/models/user_model/user_model.dart`, `lib/features/user/presentation/controllers/user_cubit/user_cubit.dart`: Propagated `Either` failures, guarded null `updatedAt`/`intervalTime`/`state.users[userId]` and `dailyPrice` division by zero.
   - `lib/features/sharing_file/data/helper/user_to_csv_row.dart`, `users_from_csv.dart`, `lib/features/sharing_file/data/data_sources/file_data_source.dart`, `lib/features/sharing_file/services/zip_service.dart`: Switched to `csv.encode`, serialized nulls cleanly while staying backward-compatible with `"null"`, guarded empty CSV rows, caught non-`AppException` errors in `FileDataSource`, and removed duplicate `inputStream.close()`.
- [x] **5. Fix lifecycle & UI safety:**
   - `lib/features/user/presentation/widgets/display_users_widgets/display_users_body.dart` & `search_bar.dart`: Unsubscribed `routeObserver` in `dispose()` and wired `_searchController` to `sb.SearchBar`.
   - `lib/features/me/my_animated_name.dart`: Guarded `setState` with `if (!mounted) return;`.
   - `lib/features/user/presentation/widgets/add_edit_users_widgets/image_part/image_with_status.dart`, `member_card.dart`, `renew_membership_dialog.dart`, `active_plan.dart`, `subscription_history.dart`: Added `errorBuilder` fallbacks, null-safe phone/interval/subscriptions guards, and fixed `Colors.black.withValues(alpha: .5)`.

### Phase 3: Performance (Small → Medium)
- [x] **6. Unblock startup in `lib/main.dart`:**
   - Moved `tz.initializeTimeZones()` before `notificationService.init()`, parallelized `HiveManager.init()` & `ImageManager.init()` via `Future.wait` before `MigrationService.migrate()`, deferred `notificationService.requestPermission()` post-frame after `runApp()`, hoisted `UserCubit` into root `MultiBlocProvider`, and cached `_lightTheme` / `_darkTheme` in `_MyAppState`.
- [x] **7. Scope rebuilds & memoize derived state:**
   - `lib/features/user/presentation/controllers/user_cubit/user_state.dart`: Memoized `activeUsers`, `inActiveUsers`, and `totalMonthPrice` via `late final` fields and included `filteredUser` in `props`.
   - `lib/features/user/presentation/widgets/display_users_widgets/display_users_body.dart`, `data_list_view.dart`, `attention_required_section.dart`: Added `listenWhen`/`buildWhen`, collapsed 3 `.where()` passes into 1 single loop in `AttentionRequiredSection`, and eliminated `build()`-time state mutation in `lib/features/user/presentation/view/users_list_screen.dart`.
   - Bounded `FileImage` decoding with `cacheWidth`/`cacheHeight` (`400x400` in `image_with_status.dart`, `256x256` in `member_card.dart`), switched badge positioning to `PositionedDirectional`, and added `const` constructors across touched widgets/gaps/paddings.

### Phase 4: Architecture Polish (Medium)
8. **Restore Clean Architecture boundaries:**
   - Introduce pure domain `UserEntity` & `SubscriptionEntity` (with mappers in `data/`), removing `data/models/` imports from `domain/` (`user_repo_interface.dart`, `store_user_use_case.dart`, `income_calculator.dart`, `file_repo_interface.dart`, `export_file_use_case.dart`) and `presentation/`.
   - Move `local_notification_adapter.dart`, `phone_call_service.dart`, and `whatsapp_chat_service.dart` implementations to `data/` or `core/services/`, keeping pure interfaces in `domain/`.
   - Move notification strings out of `StoreUserUseCase` into presentation/l10n or an injected formatter.
   - Migrate `lib/core/routes.dart` + `lib/main.dart` to `go_router` (when ready for routing refactor) and use `PositionedDirectional` / directional padding consistently for RTL.


### Phase 5A: UI/UX & Responsiveness (Small → Medium)
- [x] **9. Layout & Visual Polish:**
  - Created `lib/core/theme/app_layout.dart` with standard spacing, radii, and `600dp` breakpoint helpers (`isCompact` / `isExpanded` / `isWidthExpanded`).
  - Upgraded `HomeScreen`, `SummarySection`, `AttentionRequiredSection`, `SearchBar`, `CustomTextInputField`, `DayRemaingingContainer`, `PhoneWithContacts`, `UserCard`, `DismissibleUserCard`, `UserCardList`, `DataListView`, and `HomeScreenBody` for overflow resistance (`FittedBox.scaleDown`, `Flexible`, `TextOverflow.ellipsis`), RTL-safe directional geometry, clear (`X`) search button, status filter chips (`All` / `Active` / `Inactive`), localized empty state (`lib/l10n/*.arb`), and a 2-column member grid at `>= 600dp`.
  - Upgraded `PutUserScreen`, `DetailsList`, `IntervalSelection`, and `RenewMembershipDialog` with `SafeArea`, `MediaQuery.viewInsetsOf` keyboard padding, `600dp` max width constraint, and `TextInputAction.next` keyboard flow.

### Phase 5B: Notifications & Reminders Upgrade
- [x] **10. Reliable Scheduling, Timezone, Settings & L10n:**
  - Verified `RECEIVE_BOOT_COMPLETED`, `ScheduledNotificationReceiver`, and `ScheduledNotificationBootReceiver` in `android/app/src/main/AndroidManifest.xml`, and added explicit `POST_NOTIFICATIONS` permission.
  - Added `lib/core/utils/timezone_helper.dart` (`configureLocalTimeZone()`) so `tz.local` matches the device offset instead of defaulting to UTC, and updated `lib/main.dart` to call it before `notificationService.init()`.
  - Hardened `lib/features/user/domain/services/notifications/local_notification_adapter.dart` with `canScheduleExactNotifications()` checks, `AndroidScheduleMode.inexactAllowWhileIdle` fallback on `PlatformException`, future-date guards, terminated-app launch routing, and `repeatDaily` (`DateTimeComponents.time`) support.
  - Added persisted reminder time (`9:00 AM` default) & daily summary toggle in `lib/core/managers/shared_pref_manager.dart`, localized notification copy in `lib/l10n/app_{en,ar}.arb`, `ReminderSettingsSheet` in `lib/features/user/presentation/widgets/reminder_settings_sheet.dart`, and smart cancellation/rescheduling in `StoreUserUseCase` & `UserCubit`.
  - Added `test/features/user/domain/store_user_use_case_test.dart` (all 51 tests passing, 0 analyzer issues).

### Phase 5C: Image Storage Compression & Orphaned Image Cleanup
- [x] **11. Lightweight Captures & Orphaned File Cleanup:**
  - Updated `lib/core/services/image_picker_service.dart` (`maxWidth: 800`, `maxHeight: 800`, `imageQuality: 75`) so captured/picked member photos are stored resized and compressed.
  - Added `ImageManager.cleanupOrphanedImages(Set<String> activeImageNames)` and error-safe `ImageManager.delete` in `lib/core/managers/image_manager.dart`.
  - Updated `UserCubit` (`lib/features/user/presentation/controllers/user_cubit/user_cubit.dart`) to delete old images after successful delete/photo replacement, run `cleanupOrphanedImages` once after `getAllUsers` succeeds, and run `cleanupOrphanedImages` after ZIP import in `lib/features/sharing_file/services/import_service.dart`.
  - Added `test/core/managers/image_manager_test.dart` covering orphan cleanup, delete/replace behavior, and failure guards.

### Phase 6A: Nearby Sync Data Foundation & Two-Way Merge Engine
- [x] **12. Soft-Delete Model & Pure LWW Merge Engine:**
  - Appended backward-compatible `@HiveField(17)` `bool isDeleted` (default `false`) and `@HiveField(18)` `DateTime? deletedAt` to `lib/features/user/data/models/user_model/user_model.dart` and `user_model.g.dart` without altering existing indices, and updated `UserModel.create` / `updateVersion` to emit UTC timestamps.
  - Updated `lib/features/user/data/data_sources/user_local_data_source.dart` (`UserDataSource` interface aligned) so `removeOneUser` performs a soft delete (`isDeleted: true`, `deletedAt: nowUtc`, `updatedAt: nowUtc`), UI reads (`getAllUsers`, `getFilteredUsers`, `getOneUser`) filter out soft-deleted records, `getAllUsersIncludingDeleted()` exposes all records for sync, and `storeUser` / `storeUsers` stamp UTC `updatedAt` unless `preserveUpdatedAt: true` (used by sync and `ImportService` CSV merges).
  - Created pure-Dart sync domain models & engine under `lib/features/sync/domain/`: `SyncManifest` / `SyncPayload` (`models/sync_manifest.dart`), `SyncMergeResult` (`models/sync_merge_result.dart`), and `SyncMergeEngine` (`services/sync_merge_engine.dart`) with UTC Last-Write-Wins (`updatedAt` → `createdAt` → `startDate`), soft-delete/revival resolution, and missing image detection.
  - Added unit tests in `test/features/sync/sync_merge_engine_test.dart` and `test/features/user/data/user_local_data_source_test.dart` (74 passing tests, 0 analyzer issues).

### Phase 6B: Native Android Nearby Connections, SyncCoordinator & Sync UI
- [x] **13. Nearby Connections Native Layer, Two-Way Protocol & Material 3 UI:**
  - Added `com.google.android.gms:play-services-nearby:19.3.0` to `android/app/build.gradle.kts`, declared Android 10–14+ Bluetooth/Nearby Wi-Fi/Location permissions in `android/app/src/main/AndroidManifest.xml`, and implemented `NearbySyncHandler.kt` + `MainActivity.kt` (`MethodChannel("com.weider/nearby_sync")`, `EventChannel("com.weider/nearby_sync_events")`, `Strategy.P2P_POINT_TO_POINT`, `sendBytes` <=4KB, `sendFile`, runtime permissions, PIN auth digits, and `onDestroy` cleanup).
  - Created `NearbyTransport` (`lib/features/sync/domain/repositories/nearby_transport.dart`), `MethodChannelNearbyTransport` (`lib/features/sync/data/method_channel_nearby_transport.dart`), and `SyncCoordinator` (`lib/features/sync/data/sync_coordinator.dart`) with race-free `payloadId` manifest/image file pairing, `SyncMergeEngine` integration, `ImageManager` storage, and temp-file cleanup.
  - Added `SyncCubit` & `SyncScreen` (`lib/features/sync/presentation/`), registered `ScreensName.sync` in `lib/core/routes.dart`, wired DI in `lib/core/dependency_injection/di.dart`, added Sync button in `HomeScreen` AppBar, and localized all copy in `lib/l10n/app_{en,ar}.arb`.
  - Added `test/features/sync/sync_coordinator_test.dart` verifying end-to-end two-way merge, soft-delete/revival sync, image transfer, out-of-order delivery, and `SyncCubit` states (all 77 tests passing, 0 analyzer issues, Android `:app:compileDebugKotlin` passing).

### Phase 8A: Flexible Payment Tracking Data Model & Domain Logic
- [x] **14. Backward-Compatible Payment Tracking Model, Sync Support & Domain Helpers:**
  - Added `AdapterKeys.paymentEntry = 6` in `lib/core/constants/adapter_keys.dart` and created `PaymentEntry` Hive/JSON model (`lib/features/user/data/models/payment_entry/payment_entry.dart` + `.g.dart`) with `id`, `amount`, UTC-normalized `paidAt`, and optional `note`, registered in `HiveManager.init()`.
  - Extended `SubscriptionModel` (`lib/features/user/data/models/subscription_model/subscription_model.dart` + `.g.dart`) without altering existing `@HiveField(0..2)`: appended `@HiveField(3)` `List<PaymentEntry>? payments` (`null` preserves legacy records as fully paid, `[]` represents deferred/unpaid) and `@HiveField(4)` `DateTime? paymentDueDate` (strictly optional), plus `enum PaymentStatus { paid, partial, unpaid }`, `amountPaid`, `remainingAmount`, `advanceBalance`, `paymentStatus`, `copyWith`, and `Equatable`.
  - Updated `SyncPayload` (`lib/features/sync/domain/models/sync_payload.dart`) to normalize `paymentDueDate` and `PaymentEntry.paidAt` to UTC while preserving legacy `null` `payments`.
  - Created `PaymentTotals` (`lib/features/user/domain/services/payment_totals.dart`) and `PaymentTrackingService` (`lib/features/user/domain/services/payment_tracking_service.dart`) for creating full/partial/deferred subscriptions (optional due date), appending installments (preserving legacy `price` when needed and stamping UTC `updatedAt` + incrementing `version` on `UserModel`), and aggregating collected vs pending vs advance totals (skipping soft-deleted users).
  - Added `test/features/user/domain/payment_tracking_test.dart` covering legacy `payments == null`, full/partial/unpaid/free/overpaid states, installments & due-date clearing, Sync JSON round-trip, Hive binary round-trip + legacy 3-field record read compatibility, and totals aggregation (`dart analyze`: 0 issues; `flutter test`: 87/87 passing).

### Phase 8B: Flexible Payment Tracking UI & Cubit Wiring
- [x] **15. Payment UI, Cubit Wiring, Home Receivables & Tests:**
  - Fixed `lib/core/managers/hive_manager.dart` adapter check to use `AdapterKeys.intervals` (`0`) instead of `1`.
  - Added `PaymentMode` / `PaymentModeHelper` (`lib/features/user/domain/services/payment_mode.dart`), extended `UserFormDto` & `UserFormCubit`, memoized `UserState.paymentTotals`, and wired `PaymentTrackingService` into `UserCubit` (`putUser`, `renew`, `recordPayment` preserving UTC `updatedAt` + `version`).
  - Created modular payment widgets under `lib/features/user/presentation/widgets/payment/`: `payment_mode_selector.dart`, `payment_status_badge.dart`, `record_payment_dialog.dart`, and `payment_entries_list.dart`.
  - Wired `PaymentModeSelector` into `SubscriptionPlanSection` (`PutUserScreen`) and `RenewMembershipDialog`; displayed `PaymentStatusBadge`, past payment entries, and **Record Payment** actions on `UserCard`, `ActivePlan`, and `SubscriptionHistory`.
  - Added `PendingReceivablesCard` (`lib/features/user/presentation/widgets/display_users_widgets/pending_receivables_card.dart`) inside `SummarySection` and the **Pending Payment** `FilterChip` (`MemberFilter.pending`) in `SearchAndMemberList` / `DataListView`.
  - Added English & Arabic strings in `lib/l10n/app_{en,ar}.arb`, regenerated localizations, and added unit tests in `test/features/user/presentation/user_cubit_test.dart` covering partial/deferred create & renew (without due date), `recordPayment`, and rollback.

### Phase 9: In-App Notification Center & History Management
- [x] **16. Notification Log Storage, Scheduling Hooks, Cubit, UI & Tests:**
  - Added `AdapterKeys.notificationLog = 7` in `lib/core/constants/adapter_keys.dart`, `NotificationLogBox` typedef in `lib/core/constants/typedefs/type_defs.dart`, and created `NotificationLogModel` + `.g.dart` (`lib/features/notifications/data/models/notification_log_model.dart`) with UTC-normalized `scheduledAt`, deterministic ID helpers (`userId_preExpiry_YYYYMMDD`, `dailySummary_YYYYMMDD`), and `isRead`/`isDismissed` flags.
  - Registered `NotificationLogModelAdapter` and opened `notifications_box` in `lib/core/managers/hive_manager.dart`, and created `NotificationLogLocalDataSource` (`lib/features/notifications/data/data_sources/notification_log_local_data_source.dart`) with `upsertLog`, `getDeliveredLogs`, `markAsRead`, `markMatchingDeliveredAsRead`, `markAllAsRead`, `dismiss`, `clearAll`, `deletePendingForUser`, and `pruneOldLogs(maxAgeDays: 60)`.
  - Wired logging into `StoreUserUseCase` (via `lib/features/notifications/data/notification_schedule_logger.dart`) for pre-expiry, expiry-day, immediate inactive, and daily summary notifications plus `deletePendingForUser` on `cancelForUser`/renew; wired system notification tap read-marking into `LocalNotificationAdapter` (via `lib/features/user/domain/services/notifications/notification_tap_handler.dart`).
  - Added `NotificationCenterState`, `NotificationCenterCubit`, `NotificationCenterScreen`, `NotificationBellButton`, `NotificationFilterBar` (+ clear dialog), `NotificationLogTile`, and `NotificationEmptyState` under `lib/features/notifications/presentation/`; registered DI in `lib/core/dependency_injection/di.dart`, route `ScreensName.notifications` in `lib/core/routes.dart`, root `MultiBlocProvider` + app-resume refresh + post-frame `pruneOldLogs()` in `lib/main.dart`, refresh hooks in `UserCubitListener`, and `NotificationBellButton` in `HomeScreen` AppBar.
  - Added English & Arabic strings in `lib/l10n/app_{en,ar}.arb`, ran `flutter gen-l10n`, and added `test/features/notifications/notification_center_test.dart` (`dart format`, `dart analyze`: 0 issues; `flutter test`: 100/100 passing).

### Phase 10: Finance Screen & Home Screen Privacy Separation
- [x] **17. Dedicated Finance Screen & Privacy-Safe Home:**
  - Removed monthly revenue (`totalMonthPrice`) and `PendingReceivablesCard` from `SummarySection` and `HomeScreenBody` so zero monetary figures appear on `HomeScreen`.
  - Refactored `SummarySection` (`lib/features/user/presentation/widgets/display_users_widgets/summary_section.dart`) with a dedicated `MemberCountCard` (`member_count_card.dart`) using responsive `SliverLayoutBuilder` layout (Total Members full-width + Active/Expired 2-column row on compact; 3 equal columns on expanded `>= 600dp`).
  - Added a discreet wallet icon button (`Icons.account_balance_wallet_outlined`) in `HomeScreen` AppBar navigating to `ScreensName.finance`.
  - Created `FinanceScreen` (`lib/features/user/presentation/view/finance_screen.dart`) with a privacy toggle (eye icon masking/unmasking amounts as `••••`) and modular widgets under `lib/features/user/presentation/widgets/finance/`: `finance_summary_grid.dart` (Monthly Income, Total Collected, Pending Receivables, Advance Credit), `pending_members_section.dart`, and `pending_member_tile.dart` (due date, tap to open `UserInfoScreen`, quick **Record Payment** via `RecordPaymentDialog`, and settled empty state).
  - Registered `ScreensName.finance` in `lib/core/routes.dart`, deleted unused `pending_receivables_card.dart`, added English & Arabic strings to `lib/l10n/app_{en,ar}.arb`, and ran `flutter gen-l10n`.
