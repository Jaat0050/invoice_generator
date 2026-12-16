You are an expert Flutter architect. Build my new Flutter application using the exact folder structure, global/common file architecture, and BLoC coding conventions specified below. Follow every naming convention, class pattern, and separation of concerns strictly.

---

### 1. Packages & Tech Stack (`pubspec.yaml`)
Use:
- `flutter_bloc` + `equatable` (BLoC state management)
- `dio` (HTTP / FormData & JSON API requests)
- `shared_preferences` (local key-value persistence)
- `flutter_screenutil` (responsive `.w` / `.h` / `.sp` sizing)
- `fluttertoast` (toasts)
- `flutter_spinkit` (loaders)
- `validator_regex` (input validation)
- `cached_network_image` / `shimmer` / `flutter_svg` (UI helpers)

---

### 2. Required Folder & File Structure

```text
lib/
├── main.dart
├── AppData/
│   ├── local/
│   │   ├── constants.dart              # Global in-memory app/user/session state singleton (`constant`)
│   │   └── shared_pref_helper.dart     # Singleton `SharedPreferencesHelper` with typed static getters/setters
│   ├── remote/
│   │   ├── url_controller.dart         # Environment URLs (PROD/UAT) + endpoint URLs singleton (`urlController`)
│   │   └── api_value.dart              # Shared app-wide APIs (logout, delete account, common dropdowns) (`apiValue`)
│   └── userData/
│       ├── model/
│       │   └── user_data_model.dart    # `UserDataModel` with `fromJson`
│       └── repo/
│           └── get_user_data.dart      # `GetUserData` syncing API -> SharedPreferencesHelper + `constant`
├── AppFunctions/
│   ├── api_request_function.dart       # Dio wrapper (`apiRequestFunction`, `logOutApiRequestFunction`)
│   ├── app_navigation_methods.dart     # Fade-transition Navigator helper singleton (`appNavigationMethods`)
│   ├── app_assets.dart                 # Asset path classes (`AppAsset`, feature asset classes)
│   ├── app_colors.dart                 # `AppColors` static color constants
│   ├── delete_app_data.dart            # `deleteAppDataFunction()` clearing `constant` & `SharedPreferencesHelper`
│   ├── get_device_details.dart         # `getDeviceDetailsForEvents()` populating device info into `constant`
│   ├── loader_functions.dart           # `getScreenLoader()` & `showDialogLoadingFunction()`
│   └── toast_function.dart             # `showToast()` wrapper around `Fluttertoast`
├── AppServices/
│   ├── navigation_service.dart         # Singleton holding `GlobalKey<NavigatorState> navigatorKey`
│   └── (deep_link_service.dart / notification_services.dart / force_update_service.dart as needed)
├── AppWidgets/
│   ├── app_button.dart                 # Reusable `AppButton`
│   ├── app_text_widget.dart            # Reusable `AppText`
│   ├── common_app_bar_widget.dart      # `appBarBuilder(...)`
│   ├── robust_cached_image.dart        # Cached network image with fallback/placeholder
│   ├── shimmer/
│   │   ├── custom_shimmer_widget.dart
│   │   └── list_shimmer_builder_widget.dart
│   └── dialogs/
│       ├── show_api_server_error_dialog.dart  # `showStatusFalse(context)`
│       ├── show_invalid_token_dialog.dart     # `showInvalidTokenDialog(context)`
│       └── logout_function_dialog.dart
└── Modules/
    ├── Auth/
    │   ├── splash_screen.dart
    │   ├── Login/
    │   │   ├── bloc/
    │   │   │   ├── login_bloc.dart
    │   │   │   ├── login_event.dart
    │   │   │   └── login_state.dart
    │   │   ├── data/
    │   │   │   ├── model/login_model.dart
    │   │   │   └── repo/login_repository.dart
    │   │   └── view/
    │   │       └── login_screen.dart
    │   └── (SignUp/, ForgotPassword/, OtpVerification/, Welcome/)
    ├── BottomNav/
    │   └── bottom_nav.dart             # IndexedStack + lazy-initialized tabs + global refresh flags
    └── <FeatureName>/
        ├── bloc/
        │   ├── <feature>_bloc.dart     # (Or sub-folders `bloc/<subFeatureBloc>/` for multi-bloc modules)
        │   ├── <feature>_event.dart
        │   └── <feature>_state.dart
        ├── data/
        │   ├── model/
        │   │   └── <feature>_model.dart
        │   └── repo/
        │       └── <feature>_repository.dart
        ├── utils/                      # (Optional) Pure feature helper/filter/search utilities
        └── view/
            ├── <feature>_screen.dart
            └── widgets/                # (Optional) Feature-specific widgets & dialogs
```

---

### 3. Global & Common Files Pattern (Implement These Core Files First)

#### A. `lib/AppServices/navigation_service.dart`
Singleton holding the global `navigatorKey` used by `MaterialApp` and Repositories:
```dart
import 'package:flutter/material.dart';

class NavigationService {
  static final NavigationService _instance = NavigationService._internal();
  factory NavigationService() => _instance;
  NavigationService._internal();

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
}
```

#### B. `lib/AppData/local/constants.dart`
Global singleton `constant` holding runtime session flags, user profile fields, device metadata, and `ValueNotifier` triggers:
```dart
import 'package:flutter/foundation.dart';

class Constant {
  String userToken = "";
  String userId = "";
  String userName = "";
  String userEmail = "";
  String userProfilePic = "";
  String userFcmToken = "";

  bool isTablet = false;
  bool isLoggedIn = false;
  bool isSkippedLogIn = false;

  // Cross-tab refresh dirty flags checked by BottomNav
  bool isHomeChanged = false;

  String currentDeviceId = "";
  String currentOsVersion = "";
  String currentAppVersion = "";
  String currentDeviceName = "";
  String currentDeviceType = "";
  String currentFcmToken = "";
  String currentOperatingSystem = "";

  ValueNotifier<int> badgeCount = ValueNotifier<int>(0);
}

Constant constant = Constant();
```

#### C. `lib/AppData/local/shared_pref_helper.dart`
Singleton with `init()`, static key constants, named-parameter setters, null-safe getters, and `clearSharedPreferences()`:
```dart
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesHelper {
  static final SharedPreferencesHelper _instance = SharedPreferencesHelper._ctor();
  factory SharedPreferencesHelper() => _instance;
  SharedPreferencesHelper._ctor();

  static late SharedPreferences _prefs;

  static const String USER_TOKEN = 'USERTOKEN';
  static const String USER_ID = 'USERID';
  static const String USER_NAME = 'USERNAME';
  static const String USER_EMAIL = 'USEREMAIL';
  static const String USER_PROFILE_PIC = 'USERPROFILEPIC';
  static const String IS_LOGGED_IN = 'ISLOGGEDIN';

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static void setUserId({required String id}) => _prefs.setString(USER_ID, id);
  static String getUserId() => _prefs.getString(USER_ID) ?? "";

  static void setUserToken({required String token}) => _prefs.setString(USER_TOKEN, token);
  static String getUserToken() => _prefs.getString(USER_TOKEN) ?? "";

  static void setUserName({required String name}) => _prefs.setString(USER_NAME, name);
  static String getUserName() => _prefs.getString(USER_NAME) ?? "";

  static void setUserEmail({required String email}) => _prefs.setString(USER_EMAIL, email);
  static String getUserEmail() => _prefs.getString(USER_EMAIL) ?? "";

  static void setUserProfilePic({required String link}) => _prefs.setString(USER_PROFILE_PIC, link);
  static String getUserProfilePic() => _prefs.getString(USER_PROFILE_PIC) ?? "";

  static void setIsLoggedIn({required bool loggedIn}) => _prefs.setBool(IS_LOGGED_IN, loggedIn);
  static bool getIsLoggedIn() => _prefs.getBool(IS_LOGGED_IN) ?? false;

  static Future<void> clearSharedPreferences() async {
    await _prefs.clear();
  }
}
```

#### D. `lib/AppData/remote/url_controller.dart`
```dart
class UrlControllers {
  static List<String> url = [
    "https://prod-api.example.com/api/", // PROD
    "https://uat-api.example.com/api/",  // UAT
  ];

  static int selectedUrlIndex = 0;
  static bool get isUAT => selectedUrlIndex == 1;

  // Auth
  String loginURL = "${url[selectedUrlIndex]}login";
  String registerURL = "${url[selectedUrlIndex]}register";
  String logoutURL = "${url[selectedUrlIndex]}logout";
  String myAccountApiURL = "${url[selectedUrlIndex]}me";
}

UrlControllers urlController = UrlControllers();
```

#### E. `lib/AppFunctions/api_request_function.dart`
Centralized Dio POST/GET wrapper supporting both `FormData.fromMap` and JSON (`sendAsJson`), automatic `401` -> `showInvalidTokenDialog(context)`, and server failure -> `showStatusFalse(context)`:
```dart
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../AppWidgets/dialogs/show_api_server_error_dialog.dart';
import '../AppWidgets/dialogs/show_invalid_token_dialog.dart';

Future<dynamic> apiRequestFunction(
  BuildContext context, {
  required String apiURL,
  required dynamic payloadData,
  bool isNoPayload = false,
  Map<String, dynamic>? headers,
  bool sendAsJson = false,
}) async {
  final Dio dio = Dio();
  try {
    final dynamic payload = isNoPayload
        ? null
        : sendAsJson
            ? payloadData
            : FormData.fromMap(payloadData);

    final Response response = await dio.post(
      apiURL,
      data: payload,
      options: Options(
        headers: headers,
        contentType: sendAsJson ? Headers.jsonContentType : null,
      ),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return _parseResponseData(response.data);
    } else {
      if (context.mounted) showStatusFalse(context);
      return null;
    }
  } on DioException catch (e) {
    if (e.response?.statusCode == 401) {
      if (context.mounted) showInvalidTokenDialog(context);
      return null;
    }
    if (sendAsJson && e.response?.data != null) {
      try {
        return _parseResponseData(e.response!.data);
      } catch (_) {
        if (context.mounted) showStatusFalse(context);
        return null;
      }
    }
    if (context.mounted) showStatusFalse(context);
    return null;
  } catch (_) {
    return null;
  }
}

dynamic _parseResponseData(dynamic data) {
  if (data == null) return null;
  if (data is String) {
    if (data.isEmpty) return null;
    return jsonDecode(data);
  }
  return data;
}
```

#### F. `lib/AppFunctions/app_navigation_methods.dart`
Global `appNavigationMethods` singleton using fade `PageRouteBuilder`:
```dart
import 'package:flutter/material.dart';

class NavigationMethods {
  PageRoute<T> _createRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final fadeAnimation = animation.drive(
          Tween<double>(begin: 0.0, end: 1.0).chain(CurveTween(curve: Curves.linear)),
        );
        return FadeTransition(opacity: fadeAnimation, child: child);
      },
    );
  }

  Future<dynamic> pushNavigation(BuildContext context, Widget page) =>
      Navigator.push(context, _createRoute(page));

  Future<dynamic> pushReplacementNavigation(BuildContext context, Widget page) =>
      Navigator.pushReplacement(context, _createRoute(page));

  Future<dynamic> pushAndRemoveUntilNavigation(BuildContext context, Widget page) =>
      Navigator.pushAndRemoveUntil(context, _createRoute(page), (route) => false);

  void goBack(BuildContext context) {
    if (Navigator.canPop(context)) Navigator.pop(context);
  }

  void goBackWithResult<T>(BuildContext context, [T? result]) {
    if (Navigator.canPop(context)) Navigator.pop(context, result);
  }
}

NavigationMethods appNavigationMethods = NavigationMethods();
```

#### G. `lib/AppFunctions/` & `lib/AppWidgets/` Common Helpers
- `toast_function.dart`: `showToast(String message, {ToastGravity gravity = ToastGravity.BOTTOM})`
- `loader_functions.dart`: `getScreenLoader(...)` (`SpinKitCircle`) and `showDialogLoadingFunction(String text, BuildContext context)`
- `app_colors.dart`: `class AppColors { static const Color primary = ...; ... }`
- `app_assets.dart`: `class AppAsset { ... }` + feature-grouped asset classes
- `app_text_widget.dart`: `AppText` widget wrapping `Text` with default font, overflow, color, size, weight
- `app_button.dart`: `AppButton` widget with `text`, `onTap`, `widget` (used to swap in `SpinKitCircle` during `state.isButtonLoading`), `buttonColor`, `textColor`, `height`
- `delete_app_data.dart`: `deleteAppDataFunction()` resetting all `constant` fields and clearing `SharedPreferencesHelper` (re-setting any persistent tutorial/onboarding flags if needed)

#### H. `lib/main.dart`
- Wrap startup in `runZonedGuarded`.
- Call `WidgetsFlutterBinding.ensureInitialized()`, `SharedPreferencesHelper.init()`, `getDeviceDetailsForEvents()`.
- Hydrate `constant.isLoggedIn` & `constant.userToken` from `SharedPreferencesHelper`.
- Detect tablet (`shortestSide >= 600`) and set `constant.isTablet`.
- Wrap `MaterialApp` in `ScreenUtilInit` (`designSize: isTablet ? const Size(834, 1194) : const Size.fromWidth(390)`).
- Attach `navigatorKey: NavigationService().navigatorKey` to `MaterialApp`.
- Lock text scaling in `MaterialApp.builder` with `MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(1.0))`.

---

### 4. BLoC Module Coding Pattern (Apply to Every Feature Module)

Follow these exact rules for every module under `lib/Modules/<Feature>/`:

1. **No `part` / `part of` directives** — use standard package imports in `*_bloc.dart`, `*_event.dart`, and `*_state.dart`.
2. **Events (`bloc/<feature>_event.dart`)**:
   - `abstract class <Feature>Event extends Equatable` with `const <Feature>Event();` and `@override List<Object?> get props => [];`.
   - Concrete events use `const` constructors, end in `Event` (e.g., `Initialize<Feature>Event`, `Load<Feature>Event`, `Refresh<Feature>Event`, `Submit<Feature>Event`, `Clear<Feature>NavigationEvent`), and override `props` with all constructor fields.
3. **States (`bloc/<feature>_state.dart`)**:
   - Define `enum <Feature>Status { initial, loading, buttonLoading, success, failure }` (and optionally `enum <Feature>Navigation { none, ... }` for multi-destination navigation).
   - Single immutable `class <Feature>State extends Equatable` with a `const` constructor and defaults (`status = <Feature>Status.initial`, lists `= const []`, booleans `= false`).
   - Add convenience getters: `bool get isLoading => status == <Feature>Status.loading;`, `bool get isButtonLoading => status == <Feature>Status.buttonLoading;`.
   - Implement `copyWith(...)` with explicit `bool clear<FieldName> = false` flags (e.g., `clearErrorMessage`, `clearNavigation`, `clearData`) so nullable/transient fields can be cleared safely.
   - Include every state property in `List<Object?> get props => [...]`.
4. **Repository (`data/repo/<feature>_repository.dart`)**:
   - Access context via `BuildContext? get _context => NavigationService().navigatorKey.currentContext;`.
   - Never pass `BuildContext` inside BLoC events.
   - Call `apiRequestFunction(context, apiURL: urlController.<endpoint>, payloadData: {...})`.
   - Parse into typed models from `data/model/`, show toast messages when appropriate, and return typed data, `bool`, or an outcome/result class (e.g., `<Feature>Result`).
5. **BLoC (`bloc/<feature>_bloc.dart`)**:
   - Accept `final <Feature>Repository repository;` as a `required` named parameter (plus any immutable screen arguments like `id`).
   - Register all handlers in the constructor (`on<...Event>(_on...)`).
   - Validate form inputs inside submit handlers (`showToast(...)` + early `return;`) before emitting `buttonLoading`.
   - Wrap async repository calls in `try / catch`, emitting `loading` / `buttonLoading` -> `success` / `failure` and clearing transient flags.
   - Provide `Clear...NavigationEvent` / `Clear...Event` handlers to reset one-shot flags.
6. **View (`view/<feature>_screen.dart`)**:
   - Public `<Feature>Screen extends StatelessWidget` provides the BLoC via `BlocProvider(create: (_) => <Feature>Bloc(repository: <Feature>Repository())..add(const Initialize<Feature>Event()), child: const _<Feature>View())`.
   - Private `_<Feature>View` is `StatefulWidget` when managing `TextEditingController`s / `ScrollController`s (disposed in `dispose()`), or `StatelessWidget` otherwise.
   - Wrap Scaffold with `BlocListener<<Feature>Bloc, <Feature>State>` using `listenWhen` for one-shot navigation/dialogs, and immediately dispatch `Clear...Event` after handling.
   - Use `BlocBuilder<<Feature>Bloc, <Feature>State>` for reactive UI rendering and `context.read<<Feature>Bloc>().add(...)` for dispatching events.

---

### 5. Reference Module Implementation Template

```dart
// ── data/model/feature_model.dart ──────────────────────────────────────────
class FeatureItemModel {
  final String id;
  final String title;

  const FeatureItemModel({required this.id, required this.title});

  factory FeatureItemModel.fromJson(Map<String, dynamic> json) {
    return FeatureItemModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
    );
  }
}

// ── data/repo/feature_repository.dart ──────────────────────────────────────
import 'package:flutter/material.dart';
import '../../../../AppData/local/constants.dart';
import '../../../../AppData/remote/url_controller.dart';
import '../../../../AppFunctions/api_request_function.dart';
import '../../../../AppFunctions/toast_function.dart';
import '../../../../AppServices/navigation_service.dart';
import '../model/feature_model.dart';

class FeatureRepository {
  BuildContext? get _context => NavigationService().navigatorKey.currentContext;

  Future<List<FeatureItemModel>> fetchItems() async {
    final context = _context;
    if (context == null) return [];

    final response = await apiRequestFunction(
      context,
      apiURL: urlController.loginURL, // replace with feature endpoint
      payloadData: {'userLoginToken': constant.userToken},
    );

    if (response != null && response['status']?.toString() == 'true' && response['data'] != null) {
      final List list = response['data'] as List;
      return list.map((e) => FeatureItemModel.fromJson(Map<String, dynamic>.from(e))).toList();
    }
    return [];
  }

  Future<bool> submitItem({required String title}) async {
    final context = _context;
    if (context == null) return false;

    final response = await apiRequestFunction(
      context,
      apiURL: urlController.loginURL, // replace with feature endpoint
      payloadData: {'userLoginToken': constant.userToken, 'title': title},
    );

    if (response != null && response['status'] != null) {
      showToast(response['message']?.toString() ?? '');
      return response['status']?.toString() == 'true';
    }
    return false;
  }
}

// ── bloc/feature_event.dart ────────────────────────────────────────────────
import 'package:equatable/equatable.dart';

abstract class FeatureEvent extends Equatable {
  const FeatureEvent();
  @override
  List<Object?> get props => [];
}

class InitializeFeatureEvent extends FeatureEvent {
  const InitializeFeatureEvent();
}

class RefreshFeatureEvent extends FeatureEvent {
  const RefreshFeatureEvent();
}

class SubmitFeatureEvent extends FeatureEvent {
  final String title;
  const SubmitFeatureEvent({required this.title});

  @override
  List<Object?> get props => [title];
}

class ClearFeatureNavigationEvent extends FeatureEvent {
  const ClearFeatureNavigationEvent();
}

// ── bloc/feature_state.dart ────────────────────────────────────────────────
import 'package:equatable/equatable.dart';
import '../data/model/feature_model.dart';

enum FeatureStatus { initial, loading, buttonLoading, success, failure }
enum FeatureNavigation { none, completed }

class FeatureState extends Equatable {
  final FeatureStatus status;
  final FeatureNavigation navigation;
  final String? errorMessage;
  final List<FeatureItemModel> items;

  const FeatureState({
    this.status = FeatureStatus.initial,
    this.navigation = FeatureNavigation.none,
    this.errorMessage,
    this.items = const [],
  });

  bool get isLoading => status == FeatureStatus.loading;
  bool get isButtonLoading => status == FeatureStatus.buttonLoading;

  FeatureState copyWith({
    FeatureStatus? status,
    FeatureNavigation? navigation,
    String? errorMessage,
    List<FeatureItemModel>? items,
    bool clearNavigation = false,
    bool clearErrorMessage = false,
  }) {
    return FeatureState(
      status: status ?? this.status,
      navigation: clearNavigation ? FeatureNavigation.none : (navigation ?? this.navigation),
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      items: items ?? this.items,
    );
  }

  @override
  List<Object?> get props => [status, navigation, errorMessage, items];
}

// ── bloc/feature_bloc.dart ─────────────────────────────────────────────────
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../AppFunctions/toast_function.dart';
import '../data/repo/feature_repository.dart';
import 'feature_event.dart';
import 'feature_state.dart';

class FeatureBloc extends Bloc<FeatureEvent, FeatureState> {
  final FeatureRepository repository;

  FeatureBloc({required this.repository}) : super(const FeatureState()) {
    on<InitializeFeatureEvent>(_onLoad);
    on<RefreshFeatureEvent>(_onLoad);
    on<SubmitFeatureEvent>(_onSubmit);
    on<ClearFeatureNavigationEvent>(_onClearNavigation);
  }

  Future<void> _onLoad(FeatureEvent event, Emitter<FeatureState> emit) async {
    emit(state.copyWith(status: FeatureStatus.loading, clearErrorMessage: true));
    try {
      final items = await repository.fetchItems();
      emit(state.copyWith(status: FeatureStatus.success, items: items));
    } catch (_) {
      emit(state.copyWith(status: FeatureStatus.failure, errorMessage: 'Failed to load data'));
    }
  }

  Future<void> _onSubmit(SubmitFeatureEvent event, Emitter<FeatureState> emit) async {
    if (event.title.trim().isEmpty) {
      showToast('Please enter title');
      return;
    }

    emit(state.copyWith(status: FeatureStatus.buttonLoading, clearNavigation: true, clearErrorMessage: true));
    try {
      final ok = await repository.submitItem(title: event.title.trim());
      if (ok) {
        emit(state.copyWith(status: FeatureStatus.success, navigation: FeatureNavigation.completed));
      } else {
        emit(state.copyWith(status: FeatureStatus.failure));
      }
    } catch (_) {
      emit(state.copyWith(status: FeatureStatus.failure, errorMessage: 'Failed to submit'));
    }
  }

  void _onClearNavigation(ClearFeatureNavigationEvent event, Emitter<FeatureState> emit) {
    emit(state.copyWith(clearNavigation: true));
  }
}

// ── view/feature_screen.dart ───────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../../../../AppFunctions/app_colors.dart';
import '../../../../AppFunctions/app_navigation_methods.dart';
import '../../../../AppWidgets/app_button.dart';
import '../bloc/feature_bloc.dart';
import '../bloc/feature_event.dart';
import '../bloc/feature_state.dart';
import '../data/repo/feature_repository.dart';

class FeatureScreen extends StatelessWidget {
  const FeatureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FeatureBloc(repository: FeatureRepository())..add(const InitializeFeatureEvent()),
      child: const _FeatureView(),
    );
  }
}

class _FeatureView extends StatefulWidget {
  const _FeatureView();

  @override
  State<_FeatureView> createState() => _FeatureViewState();
}

class _FeatureViewState extends State<_FeatureView> {
  final TextEditingController _titleController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FeatureBloc, FeatureState>(
      listenWhen: (previous, current) => previous.navigation != current.navigation && current.navigation != FeatureNavigation.none,
      listener: (context, state) {
        if (state.navigation == FeatureNavigation.completed) {
          context.read<FeatureBloc>().add(const ClearFeatureNavigationEvent());
          appNavigationMethods.goBack(context);
        }
      },
      child: Scaffold(
        body: BlocBuilder<FeatureBloc, FeatureState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator.adaptive());
            }
            return Column(
              children: [
                TextField(controller: _titleController),
                AppButton(
                  text: 'Submit',
                  onTap: state.isButtonLoading
                      ? null
                      : () {
                          FocusScope.of(context).unfocus();
                          context.read<FeatureBloc>().add(SubmitFeatureEvent(title: _titleController.text));
                        },
                  widget: state.isButtonLoading ? const SpinKitCircle(size: 35, color: Colors.white) : null,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
```

---

### 6. Task Instruction
1. First, scaffold the complete `AppData`, `AppFunctions`, `AppServices`, `AppWidgets`, and `main.dart` foundation matching the patterns above.
2. Then, for each feature I ask for, create its module under `lib/Modules/<FeatureName>/` with `bloc/`, `data/model/`, `data/repo/`, and `view/` following the exact BLoC, Repository, and View patterns above.
3. Ask me for my new app's name, package name, base API URLs, brand colors/fonts, and the first feature modules to generate.