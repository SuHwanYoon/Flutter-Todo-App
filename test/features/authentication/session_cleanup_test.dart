import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_todo_app/features/authentication/data/repositories/firebase_auth_repository.dart';
import 'package:flutter_todo_app/features/authentication/data/services/session_cleanup_helper.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeFirebaseAuth extends Fake implements FirebaseAuth {
  int signOutCallCount = 0;

  @override
  Future<void> signOut() async {
    signOutCallCount++;
  }
}

class _FakeGoogleSignIn extends Fake implements GoogleSignIn {
  _FakeGoogleSignIn({this.shouldThrowOnSignOut = false});

  final bool shouldThrowOnSignOut;
  int signOutCallCount = 0;

  @override
  Future<GoogleSignInAccount?> signOut() async {
    signOutCallCount++;
    if (shouldThrowOnSignOut) {
      throw Exception('Google signOut failed');
    }
    return null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SessionCleanupHelper', () {
    test('clears session and sets flag on fresh install', () async {
      SharedPreferences.setMockInitialValues({});
      var signOutCount = 0;

      final cleared = await SessionCleanupHelper.clearStaleSessionOnFreshInstall(
        signOut: () async {
          signOutCount++;
        },
      );

      final prefs = await SharedPreferences.getInstance();
      expect(cleared, isTrue);
      expect(signOutCount, 1);
      expect(prefs.getBool(SessionCleanupHelper.hasRunBeforeKey), isTrue);
    });

    test('skips signOut on subsequent launches when flag is already true', () async {
      SharedPreferences.setMockInitialValues({
        SessionCleanupHelper.hasRunBeforeKey: true,
      });
      var signOutCount = 0;

      final cleared = await SessionCleanupHelper.clearStaleSessionOnFreshInstall(
        signOut: () async {
          signOutCount++;
        },
      );

      expect(cleared, isFalse);
      expect(signOutCount, 0);
    });

    test('does not persist flag if signOut throws', () async {
      SharedPreferences.setMockInitialValues({});

      await expectLater(
        SessionCleanupHelper.clearStaleSessionOnFreshInstall(
          signOut: () async {
            throw Exception('Firebase signOut error');
          },
        ),
        throwsException,
      );

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(SessionCleanupHelper.hasRunBeforeKey), isNull);
    });
  });

  group('AuthRepository.signOut', () {
    test('signs out from both FirebaseAuth and GoogleSignIn', () async {
      final fakeAuth = _FakeFirebaseAuth();
      final fakeGoogleSignIn = _FakeGoogleSignIn();
      final repository = FirebaseAuthRepository(
        fakeAuth,
        googleSignIn: fakeGoogleSignIn,
      );

      await repository.signOut();

      expect(fakeAuth.signOutCallCount, 1);
      expect(fakeGoogleSignIn.signOutCallCount, 1);
    });

    test('completes even when GoogleSignIn.signOut throws', () async {
      final fakeAuth = _FakeFirebaseAuth();
      final fakeGoogleSignIn = _FakeGoogleSignIn(shouldThrowOnSignOut: true);
      final repository = FirebaseAuthRepository(
        fakeAuth,
        googleSignIn: fakeGoogleSignIn,
      );

      await repository.signOut();

      expect(fakeAuth.signOutCallCount, 1);
      expect(fakeGoogleSignIn.signOutCallCount, 1);
    });
  });
}
