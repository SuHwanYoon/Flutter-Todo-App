// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'guest_session_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$isGuestSessionHash() => r'6645472c7d8f7beb11942cef5e495eb3c3cb5c14';

/// 현재 활성 세션이 게스트 세션인지 여부를 반환합니다.
/// Firebase Auth 사용자가 로그인되어 있으면 항상 false를 반환합니다.
///
/// Copied from [isGuestSession].
@ProviderFor(isGuestSession)
final isGuestSessionProvider = Provider<bool>.internal(
  isGuestSession,
  name: r'isGuestSessionProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$isGuestSessionHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef IsGuestSessionRef = ProviderRef<bool>;
String _$activeUserIdHash() => r'81ce5871042ffa1a3db6b8a39196b213bd5fb225';

/// 현재 활성 사용자의 ID를 반환합니다.
/// Firebase 로그인 사용자는 uid, 게스트 사용자는 [guestUserId], 미로그인 시 null을 반환합니다.
///
/// Copied from [activeUserId].
@ProviderFor(activeUserId)
final activeUserIdProvider = Provider<String?>.internal(
  activeUserId,
  name: r'activeUserIdProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$activeUserIdHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ActiveUserIdRef = ProviderRef<String?>;
String _$guestModeHash() => r'c854aa2632ebdfb42081d0d610c6400e89676512';

/// 게스트 로그인 상태를 영속화하고 변경을 알리는 Notifier입니다.
///
/// Copied from [GuestMode].
@ProviderFor(GuestMode)
final guestModeProvider = NotifierProvider<GuestMode, bool>.internal(
  GuestMode.new,
  name: r'guestModeProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$guestModeHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$GuestMode = Notifier<bool>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
