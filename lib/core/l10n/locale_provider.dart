import 'dart:ui';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'locale_provider.g.dart';

/// 사용자가 선택한 앱 언어 코드를 저장하는 SharedPreferences 키입니다.
const String appLocaleKey = 'app_locale';

/// 앱이 지원하는 언어 목록입니다.
const List<Locale> supportedAppLocales = [
  Locale('en'),
  Locale('ko'),
  Locale('ja'),
];

/// 설정 화면에서 선택할 수 있는 언어 옵션입니다.
enum AppLanguageOption { system, en, ko, ja }

/// 앱 시작 전 main()에서 읽어온 초기 언어 코드입니다 (`null`이면 시스템 언어 사용).
final initialLocaleCodeProvider = Provider<String?>((ref) => null);

/// 기기의 선호 언어 목록에서 지원 언어(`en`, `ko`, `ja`)를 찾고, 없으면 `en`으로 폴백합니다.
Locale resolveAppLocaleFromList(
  List<Locale>? deviceLocales,
  Iterable<Locale> supportedLocales,
) {
  final supportedCodes = supportedLocales.map((l) => l.languageCode).toSet();
  if (deviceLocales != null) {
    for (final deviceLocale in deviceLocales) {
      if (supportedCodes.contains(deviceLocale.languageCode)) {
        return Locale(deviceLocale.languageCode);
      }
    }
  }
  return const Locale('en');
}

/// 수동 설정된 [overrideLocale]이 있으면 우선 사용하고, 없으면 시스템 언어 목록에서 결정합니다.
Locale resolveEffectiveLocale({
  Locale? overrideLocale,
  List<Locale>? systemLocales,
}) {
  if (overrideLocale != null &&
      supportedAppLocales.any(
        (l) => l.languageCode == overrideLocale.languageCode,
      )) {
    return Locale(overrideLocale.languageCode);
  }
  return resolveAppLocaleFromList(
    systemLocales ?? PlatformDispatcher.instance.locales,
    supportedAppLocales,
  );
}

Locale? _parseLocaleCode(String? code) {
  if (code == null) return null;
  for (final locale in supportedAppLocales) {
    if (locale.languageCode == code) return locale;
  }
  return null;
}

/// 앱의 현재 로케일을 관리하는 Notifier입니다.
/// `state == null`이면 기기 시스템 언어를 자동으로 따릅니다.
@Riverpod(keepAlive: true)
class AppLocale extends _$AppLocale {
  @override
  Locale? build() {
    return _parseLocaleCode(ref.read(initialLocaleCodeProvider));
  }

  /// 현재 활성화된 언어 옵션을 반환합니다.
  AppLanguageOption get currentOption {
    switch (state?.languageCode) {
      case 'en':
        return AppLanguageOption.en;
      case 'ko':
        return AppLanguageOption.ko;
      case 'ja':
        return AppLanguageOption.ja;
      default:
        return AppLanguageOption.system;
    }
  }

  /// 언어 설정을 변경하고 SharedPreferences에 영속화합니다.
  Future<void> setLanguageOption(AppLanguageOption option) async {
    final prefs = await SharedPreferences.getInstance();
    if (option == AppLanguageOption.system) {
      await prefs.remove(appLocaleKey);
      state = null;
      return;
    }

    await prefs.setString(appLocaleKey, option.name);
    state = Locale(option.name);
  }
}
