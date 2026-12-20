import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_todo_app/core/l10n/app_localizations.dart';
import 'package:flutter_todo_app/core/l10n/l10n_extensions.dart';
import 'package:flutter_todo_app/core/l10n/locale_provider.dart';
import 'package:flutter_todo_app/core/notifications/notification_helper.dart';
import 'package:flutter_todo_app/core/router/routes.dart';
import 'package:flutter_todo_app/core/theme/theme_provider.dart';
import 'package:flutter_todo_app/features/authentication/application/guest_session_provider.dart';
import 'package:flutter_todo_app/features/authentication/data/repositories/firebase_auth_repository.dart';
import 'package:flutter_todo_app/features/authentication/data/services/session_cleanup_helper.dart';
import 'package:flutter_todo_app/features/authentication/domain/entities/auth_constants.dart';
import 'package:flutter_todo_app/firebase_options.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 앱이 처음 시작될 때 실행되는 메인 함수입니다.
// 'async'는 이 함수 안에서 비동기(await) 작업을 할 것이라는 의미입니다.
void main() async {
  // Flutter 앱이 실행될 준비가 되었는지 확인합니다.
  // Firebase.initializeApp()과 같이 Flutter 프레임워크 초기화 이전에
  // Firebase, android, ios 같은 네이티브 코드를 호출해야 할 때 반드시 필요합니다.
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase 서비스를 초기화합니다.
  // 'await'는 초기화가 끝날 때까지 기다리라는 의미입니다.
  // DefaultFirebaseOptions.currentPlatform는 현재 플랫폼(iOS, Android 등)에 맞는
  // Firebase 설정을 자동으로 가져옵니다.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 앱 삭제 후 재설치 시 OS Keychain 등에 남은 이전 로그인 세션을 정리합니다.
  final prefs = await SharedPreferences.getInstance();
  try {
    await SessionCleanupHelper.clearStaleSessionOnFreshInstall(
      signOut: FirebaseAuthRepository(FirebaseAuth.instance).signOut,
      prefs: prefs,
    );
  } catch (e) {
    debugPrint('⚠️ [Auth] 첫 실행 세션 정리 중 예외 발생 (앱 정상 실행): $e');
  }

  final initialGuestMode = prefs.getBool(isGuestModeKey) ?? false;
  final initialLocaleCode = prefs.getString(appLocaleKey);

  // Awesome Notifications 초기화
  try {
    await NotificationHelper.initialize();
  } catch (e) {
    print('⚠️ [Notification] 알림 초기화 중 예외 발생 (앱 정상 실행): $e');
  }

  // 시스템 UI 오버레이 스타일을 설정하여 상단 상태 표시줄의 배경을 투명하게 만듭니다.
  // AppBar의 배경색이 상태 표시줄 영역까지 자연스럽게 확장되도록 합니다.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.blue, // For diagnostics
      statusBarIconBrightness: Brightness.light, // For Android (light icons)
      statusBarBrightness: Brightness.dark, // For iOS (light icons)
    ),
  );

  // 앱의 최상위 위젯을 실행합니다.
  // ProviderScope는 Riverpod를 사용하기 위해 앱 전체를 감싸주는 위젯입니다.
  // 이 위젯 하위에서는 Riverpod의 Provider들을 사용할 수 있습니다.
  runApp(
    ProviderScope(
      overrides: [
        initialGuestModeProvider.overrideWithValue(initialGuestMode),
        initialLocaleCodeProvider.overrideWithValue(initialLocaleCode),
      ],
      child: const MyApp(),
    ),
  );
}

// MyApp 클래스는 앱의 루트(root) 위젯입니다.
// ConsumerStatefulWidget 상속으로 앱 라이프사이클(onResume) 감지 및 배지 동기화 처리
class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        NotificationHelper.syncBadgeWithDisplayedNotifications();
      },
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 현재 테마 모드 및 언어 설정 가져오기
    final themeMode = ref.watch(appThemeModeProvider);
    final appLocale = ref.watch(appLocaleProvider);

    // MaterialApp.router는 GoRouter와 같은 라우팅 패키지를 사용할 때 쓰는 위젯입니다.
    return MaterialApp.router(
      // 라우팅 설정을 지정합니다.
      routerConfig: ref.watch(goRouterProvider),

      // 다국어 설정 (null이면 시스템 언어 자동 감지, 미지원 언어는 영어 폴백)
      locale: appLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      localeListResolutionCallback: resolveAppLocaleFromList,

      // 앱의 제목을 설정합니다. (예: 앱 전환기에서 보임)
      onGenerateTitle: (context) => context.l10n.appTitle,

      // 디버그 모드일 때 화면 오른쪽 위에 표시되는 'DEBUG' 배너를 숨깁니다.
      debugShowCheckedModeBanner: false,

      // 테마 모드 설정 (light, dark, system)
      themeMode: themeMode,

      // Light 테마 설정
      theme: lightTheme,

      // Dark 테마 설정
      darkTheme: darkTheme,
    );
  }
}

