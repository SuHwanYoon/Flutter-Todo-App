import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_todo_app/features/authentication/data/repositories/firebase_auth_repository.dart';
import 'package:flutter_todo_app/features/authentication/domain/entities/auth_user.dart';
import 'package:flutter_todo_app/features/authentication/domain/repositories/auth_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_providers.g.dart';

/// 인증 저장소 구현체를 제공하는 Provider입니다.
@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  return FirebaseAuthRepository(FirebaseAuth.instance);
}

/// 인증 상태 변경 스트림을 제공하는 Provider입니다.
@Riverpod(keepAlive: true)
Stream<AuthUser?> authStateChange(Ref ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.authStateChanges();
}

/// 현재 로그인된 순수 도메인 사용자([AuthUser])를 제공하는 Provider입니다.
@Riverpod(keepAlive: true)
AuthUser? currentUser(Ref ref) {
  return ref.watch(authStateChangeProvider).value;
}
