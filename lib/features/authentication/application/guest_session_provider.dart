import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_todo_app/features/authentication/data/auth_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'guest_session_provider.g.dart';

/// 게스트 모드일 때 Task/Notification 저장소 호출에 전달하는 고정 사용자 ID입니다.
const String guestUserId = 'guest';

/// 게스트 로그인 상태 여부를 저장하는 SharedPreferences 키입니다.
const String isGuestModeKey = 'is_guest_mode';

/// 앱 시작 전 main()에서 읽어온 초기 게스트 모드 상태입니다.
final initialGuestModeProvider = Provider<bool>((ref) => false);

/// 게스트 로그인 상태를 영속화하고 변경을 알리는 Notifier입니다.
@Riverpod(keepAlive: true)
class GuestMode extends _$GuestMode {
  @override
  bool build() {
    return ref.read(initialGuestModeProvider);
  }

  /// 게스트 모드로 진입하고 SharedPreferences에 상태를 저장합니다.
  Future<void> enterGuestMode() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(isGuestModeKey, true);
    state = true;
  }

  /// 게스트 모드를 종료하고 SharedPreferences의 게스트 플래그를 해제합니다.
  Future<void> exitGuestMode() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(isGuestModeKey);
    state = false;
  }
}

/// 현재 활성 세션이 게스트 세션인지 여부를 반환합니다.
/// Firebase Auth 사용자가 로그인되어 있으면 항상 false를 반환합니다.
@Riverpod(keepAlive: true)
bool isGuestSession(Ref ref) {
  final firebaseUser = ref.watch(currentUserProvider);
  if (firebaseUser != null) {
    return false;
  }
  return ref.watch(guestModeProvider);
}

/// 현재 활성 사용자의 ID를 반환합니다.
/// Firebase 로그인 사용자는 uid, 게스트 사용자는 [guestUserId], 미로그인 시 null을 반환합니다.
@Riverpod(keepAlive: true)
String? activeUserId(Ref ref) {
  final firebaseUser = ref.watch(currentUserProvider);
  if (firebaseUser != null) {
    return firebaseUser.uid;
  }
  return ref.watch(guestModeProvider) ? guestUserId : null;
}
