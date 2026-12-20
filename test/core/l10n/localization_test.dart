import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_todo_app/core/l10n/app_localizations.dart';
import 'package:flutter_todo_app/core/l10n/l10n_extensions.dart';
import 'package:flutter_todo_app/core/l10n/locale_provider.dart';
import 'package:flutter_todo_app/features/authentication/application/auth_providers.dart';
import 'package:flutter_todo_app/features/authentication/application/guest_session_provider.dart';
import 'package:flutter_todo_app/features/authentication/domain/entities/auth_user.dart';
import 'package:flutter_todo_app/features/authentication/domain/repositories/auth_repository.dart';
import 'package:flutter_todo_app/features/authentication/presentation/screens/settings_screen.dart';
import 'package:flutter_todo_app/features/authentication/presentation/screens/sign_in_screen.dart';
import 'package:flutter_todo_app/features/task_management/application/task_providers.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task_notification.dart';
import 'package:flutter_todo_app/features/task_management/domain/repositories/task_notification_repository.dart';
import 'package:flutter_todo_app/features/task_management/domain/repositories/task_repository.dart';
import 'package:flutter_todo_app/features/task_management/presentation/screens/all_tasks_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthRepository extends Fake implements AuthRepository {
  final _controller = StreamController<AuthUser?>.broadcast();

  @override
  AuthUser? get currentUser => null;

  @override
  Stream<AuthUser?> authStateChanges() => _controller.stream;

  void dispose() => _controller.close();
}

class _FakeTaskRepository extends Fake implements TaskRepository {
  _FakeTaskRepository(this.tasks);

  final List<Task> tasks;

  @override
  Stream<List<Task>> loadTasks(String userId) => Stream.value(tasks);

  @override
  Stream<List<Task>> loadCompletedTasks(String userId) =>
      Stream.value(tasks.where((t) => t.isCompleted).toList());

  @override
  Stream<List<Task>> loadIncompleteTasks(String userId) =>
      Stream.value(tasks.where((t) => !t.isCompleted).toList());
}

class _FakeNotificationRepository extends Fake
    implements TaskNotificationRepository {
  @override
  Stream<List<TaskNotification>> watchAllNotifications({
    required String userId,
  }) =>
      Stream.value(const []);

  @override
  Stream<List<TaskNotification>> watchNotificationsForTask({
    required String userId,
    required String taskId,
  }) =>
      Stream.value(const []);
}

Widget _localizedApp({
  Key? scopeKey,
  required Widget home,
  List<dynamic> overrides = const [],
}) {
  return ProviderScope(
    key: scopeKey,
    overrides: overrides.cast(),
    child: Consumer(
      builder: (context, ref, _) {
        final locale = ref.watch(appLocaleProvider);
        return MaterialApp(
          locale: locale,
          supportedLocales: supportedAppLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          localeListResolutionCallback: resolveAppLocaleFromList,
          home: home,
        );
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Locale resolution', () {
    test('resolves supported locales and falls back to en', () {
      expect(
        resolveAppLocaleFromList(
          const [Locale('ko', 'KR')],
          supportedAppLocales,
        ),
        const Locale('ko'),
      );
      expect(
        resolveAppLocaleFromList(
          const [Locale('ja', 'JP')],
          supportedAppLocales,
        ),
        const Locale('ja'),
      );
      expect(
        resolveAppLocaleFromList(
          const [Locale('en', 'US')],
          supportedAppLocales,
        ),
        const Locale('en'),
      );
      expect(
        resolveAppLocaleFromList(
          const [Locale('es', 'ES')],
          supportedAppLocales,
        ),
        const Locale('en'),
      );
      expect(
        resolveAppLocaleFromList(
          const [Locale('fr', 'FR'), Locale('ja', 'JP')],
          supportedAppLocales,
        ),
        const Locale('ja'),
      );
    });

    test('resolveEffectiveLocale prefers valid overrideLocale over system', () {
      expect(
        resolveEffectiveLocale(
          overrideLocale: const Locale('ja'),
          systemLocales: const [Locale('ko', 'KR')],
        ),
        const Locale('ja'),
      );
      expect(
        resolveEffectiveLocale(
          overrideLocale: null,
          systemLocales: const [Locale('ko', 'KR')],
        ),
        const Locale('ko'),
      );
      expect(
        resolveEffectiveLocale(
          overrideLocale: const Locale('fr'),
          systemLocales: const [Locale('de', 'DE')],
        ),
        const Locale('en'),
      );
    });
  });

  group('AppLocale notifier & helpers', () {
    test('persists selected language option and resets on system', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(appLocaleProvider), isNull);
      expect(
        container.read(appLocaleProvider.notifier).currentOption,
        AppLanguageOption.system,
      );

      await container
          .read(appLocaleProvider.notifier)
          .setLanguageOption(AppLanguageOption.ko);

      expect(container.read(appLocaleProvider), const Locale('ko'));
      expect(
        container.read(appLocaleProvider.notifier).currentOption,
        AppLanguageOption.ko,
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(appLocaleKey), 'ko');

      await container
          .read(appLocaleProvider.notifier)
          .setLanguageOption(AppLanguageOption.system);

      expect(container.read(appLocaleProvider), isNull);
      expect(prefs.containsKey(appLocaleKey), isFalse);
    });

    test('localizedPriorityLabel and datePickerLocaleFor map all locales', () {
      final enL10n = lookupAppLocalizations(const Locale('en'));
      final koL10n = lookupAppLocalizations(const Locale('ko'));
      final jaL10n = lookupAppLocalizations(const Locale('ja'));

      expect(localizedPriorityLabel(enL10n, 'High'), 'High');
      expect(localizedPriorityLabel(koL10n, 'High'), '높음');
      expect(localizedPriorityLabel(koL10n, 'Medium'), '보통');
      expect(localizedPriorityLabel(koL10n, 'Low'), '낮음');
      expect(localizedPriorityLabel(jaL10n, 'High'), '高');
      expect(localizedPriorityLabel(jaL10n, 'Medium'), '中');
      expect(localizedPriorityLabel(jaL10n, 'Low'), '低');

      expect(datePickerLocaleFor(const Locale('en')), picker.LocaleType.en);
      expect(datePickerLocaleFor(const Locale('ko')), picker.LocaleType.ko);
      expect(datePickerLocaleFor(const Locale('ja')), picker.LocaleType.jp);
    });
  });

  group('Localized widget rendering', () {
    testWidgets('SettingsScreen switches locale between system, ko, and ja',
        (tester) async {
      final fakeAuthRepo = _FakeAuthRepository();
      addTearDown(fakeAuthRepo.dispose);

      await tester.pumpWidget(
        _localizedApp(
          home: const SettingsScreen(),
          overrides: [
            initialGuestModeProvider.overrideWithValue(true),
            authRepositoryProvider.overrideWithValue(fakeAuthRepo),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // Default mock test system locale is en_US -> English
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('System Default'), findsOneWidget);

      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('한국어').last);
      await tester.pumpAndSettle();

      expect(find.text('설정'), findsOneWidget);
      expect(find.text('언어'), findsOneWidget);

      await tester.tap(find.text('언어'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('日本語').last);
      await tester.pumpAndSettle();

      expect(find.text('設定'), findsOneWidget);
      expect(find.text('言語'), findsOneWidget);
    });

    testWidgets('SignInScreen renders localized strings in en, ko, and ja',
        (tester) async {
      tester.view.physicalSize = const Size(1179, 2556);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeAuthRepo = _FakeAuthRepository();
      addTearDown(fakeAuthRepo.dispose);

      Future<void> pumpWithLocale(String code) async {
        await tester.pumpWidget(
          _localizedApp(
            scopeKey: ValueKey(code),
            home: const SignInScreen(),
            overrides: [
              initialLocaleCodeProvider.overrideWithValue(code),
              authRepositoryProvider.overrideWithValue(fakeAuthRepo),
            ],
          ),
        );
        await tester.pumpAndSettle();
      }

      await pumpWithLocale('en');
      expect(find.text('Continue as Guest'), findsOneWidget);
      expect(find.text('Sign In 🔓'), findsOneWidget);

      await pumpWithLocale('ko');
      expect(find.text('게스트로 계속하기'), findsOneWidget);
      expect(find.text('로그인 🔓'), findsOneWidget);

      await pumpWithLocale('ja');
      expect(find.text('ゲストとして続ける'), findsOneWidget);
      expect(find.text('サインイン 🔓'), findsOneWidget);
    });

    testWidgets('AllTasksScreen translates header and task priority labels',
        (tester) async {
      tester.view.physicalSize = const Size(1179, 2556);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeAuthRepo = _FakeAuthRepository();
      addTearDown(fakeAuthRepo.dispose);
      final fakeTaskRepo = _FakeTaskRepository([
        Task(
          id: 't1',
          title: 'Write tests',
          description: 'Verify localization',
          priority: 'High',
          date: DateTime(2026, 12, 20, 10, 0),
          isCompleted: false,
        ),
      ]);
      final fakeNotifRepo = _FakeNotificationRepository();

      await tester.pumpWidget(
        _localizedApp(
          home: const AllTasksScreen(),
          overrides: [
            initialLocaleCodeProvider.overrideWithValue('ko'),
            initialGuestModeProvider.overrideWithValue(true),
            authRepositoryProvider.overrideWithValue(fakeAuthRepo),
            taskRepositoryProvider.overrideWithValue(fakeTaskRepo),
            taskNotificationRepositoryProvider.overrideWithValue(fakeNotifRepo),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('내 할 일'), findsOneWidget);
      expect(find.text('Write tests'), findsOneWidget);
      expect(find.text('높음'), findsOneWidget);
    });
  });
}
