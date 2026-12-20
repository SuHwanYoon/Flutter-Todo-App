import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_todo_app/core/router/go_router_refresh_stream.dart';
import 'package:flutter_todo_app/features/authentication/application/auth_providers.dart';
import 'package:flutter_todo_app/features/authentication/application/guest_session_provider.dart';
import 'package:flutter_todo_app/features/authentication/presentation/screens/register_screen.dart';
import 'package:flutter_todo_app/features/authentication/presentation/screens/sign_in_screen.dart';
import 'package:flutter_todo_app/features/task_management/presentation/screens/main_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'routes.g.dart';

enum AppRoutes { main, signIn, register }

@Riverpod(keepAlive: true)
GoRouter goRouter(Ref ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final authStreamRefresh =
      GoRouterRefreshStream(authRepository.authStateChanges());
  final guestRefresh = ValueNotifier<bool>(ref.read(guestModeProvider));

  ref.listen<bool>(guestModeProvider, (_, next) {
    guestRefresh.value = next;
  });

  final mergedRefreshListenable = Listenable.merge([
    authStreamRefresh,
    guestRefresh,
  ]);

  ref.onDispose(() {
    authStreamRefresh.dispose();
    guestRefresh.dispose();
  });

  return GoRouter(
    initialLocation: '/main',
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isLoggedIn =
          authRepository.currentUser != null || ref.read(guestModeProvider);
      final goingTo = state.uri.toString();

      if (isLoggedIn && (goingTo == '/signIn' || goingTo == '/register')) {
        return '/main';
      } else if (!isLoggedIn && goingTo.startsWith('/main')) {
        return '/signIn';
      }
      return null;
    },
    refreshListenable: mergedRefreshListenable,
    routes: [
      GoRoute(
        path: '/main',
        name: AppRoutes.main.name,
        builder: (context, state) => MainScreen(key: mainScreenKey),
      ),
      GoRoute(
        path: '/signIn',
        name: AppRoutes.signIn.name,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/register',
        name: AppRoutes.register.name,
        builder: (context, state) => const RegisterScreen(),
      ),
    ],
  );
}
