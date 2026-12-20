import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_todo_app/features/authentication/domain/entities/auth_user.dart';
import 'package:flutter_todo_app/features/authentication/domain/exceptions/app_auth_exception.dart';
import 'package:flutter_todo_app/features/authentication/domain/repositories/auth_repository.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Firebase Authentication과 Google Sign-In을 사용하는 [AuthRepository] 구현체입니다.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, {GoogleSignIn? googleSignIn})
    : _googleSignIn = googleSignIn ?? GoogleSignIn();

  final fb.FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  static AuthUser? _mapUser(fb.User? user) {
    if (user == null) return null;
    return AuthUser(uid: user.uid, email: user.email);
  }

  Future<T> _runAuth<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on fb.FirebaseAuthException catch (e) {
      throw AppAuthException(e.message ?? e.toString());
    }
  }

  @override
  AuthUser? get currentUser => _mapUser(_auth.currentUser);

  @override
  Stream<AuthUser?> authStateChanges() {
    return _auth.authStateChanges().map(_mapUser);
  }

  @override
  Future<void> signInWithEmailAndPassword(String email, String password) {
    return _runAuth(
      () => _auth.signInWithEmailAndPassword(email: email, password: password),
    );
  }

  @override
  Future<void> createUserWithEmailAndPassword(String email, String password) {
    return _runAuth(
      () => _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      ),
    );
  }

  @override
  Future<void> signOut() async {
    await _runAuth(() => _auth.signOut());
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Google 로그인을 사용하지 않았거나 캐시 정리 실패 시에도 로그아웃은 정상 완료합니다.
    }
  }

  @override
  Future<void> reauthenticate(String password) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw const AppAuthException('User not found');
    }

    final credential = fb.EmailAuthProvider.credential(
      email: user.email!,
      password: password,
    );
    await _runAuth(() => user.reauthenticateWithCredential(credential));
  }

  @override
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AppAuthException('User not found');
    }
    await _runAuth(() => user.delete());
  }

  @override
  Future<void> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return;

    final googleAuth = await googleUser.authentication;
    final credential = fb.GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    await _runAuth(() => _auth.signInWithCredential(credential));
  }

  @override
  Future<void> signInWithApple() {
    final appleProvider = fb.AppleAuthProvider()
      ..addScope('email')
      ..addScope('name');
    return _runAuth(() => _auth.signInWithProvider(appleProvider));
  }
}
