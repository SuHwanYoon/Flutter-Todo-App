import 'package:flutter_todo_app/features/authentication/domain/entities/auth_user.dart';

/// 인증 저장소 인터페이스입니다.
/// Domain/Application/Presentation 레이어가 FirebaseAuth 등 외부 SDK에 직접 의존하지 않도록 분리합니다.
abstract interface class AuthRepository {
  AuthUser? get currentUser;

  Stream<AuthUser?> authStateChanges();

  Future<void> signInWithEmailAndPassword(String email, String password);

  Future<void> createUserWithEmailAndPassword(String email, String password);

  Future<void> signInWithGoogle();

  Future<void> signInWithApple();

  Future<void> signOut();

  Future<void> reauthenticate(String password);

  Future<void> deleteAccount();
}
