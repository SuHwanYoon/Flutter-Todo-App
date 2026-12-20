import 'package:flutter_todo_app/features/authentication/application/guest_session_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 앱 재설치 직후 OS Keychain/캐시에 남아 있을 수 있는 이전 인증 세션을 정리하는 헬퍼입니다.
class SessionCleanupHelper {
  /// 앱이 한 번이라도 정상 초기화된 적 있는지 저장하는 SharedPreferences 키입니다.
  static const String hasRunBeforeKey = 'has_run_before';

  /// 앱 설치(또는 재설치) 후 첫 실행인 경우 [signOut]을 호출해 잔존 세션을 정리하고,
  /// [hasRunBeforeKey]를 `true`로 기록합니다.
  ///
  /// 첫 실행 정리를 수행했으면 `true`, 이미 실행 이력이 있어 건너뛰었으면 `false`를 반환합니다.
  static Future<bool> clearStaleSessionOnFreshInstall({
    required Future<void> Function() signOut,
    SharedPreferences? prefs,
  }) async {
    final preferences = prefs ?? await SharedPreferences.getInstance();
    final hasRunBefore = preferences.getBool(hasRunBeforeKey) ?? false;
    if (hasRunBefore) {
      return false;
    }

    await signOut();
    await preferences.remove(isGuestModeKey);
    await preferences.setBool(hasRunBeforeKey, true);
    return true;
  }
}
