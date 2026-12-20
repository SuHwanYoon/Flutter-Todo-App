import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_todo_app/core/theme/app_styles.dart';
import 'package:flutter_todo_app/core/utils/size_config.dart';
import 'package:flutter_todo_app/features/authentication/application/auth_providers.dart';
import 'package:flutter_todo_app/features/authentication/application/guest_session_provider.dart';
import 'package:flutter_todo_app/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:flutter_todo_app/features/authentication/presentation/screens/settings_screen.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final isGuest = ref.watch(isGuestSessionProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Account'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Account Infomation',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              SizedBox(height: 20),
              Icon(
                Icons.account_circle,
                size: 100,
                color: colorScheme.primary,
              ),
              Text(
                isGuest ? 'Guest Mode' : (currentUser?.email ?? 'N/A'),
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
              if (isGuest) ...[
                const SizedBox(height: 8),
                Text(
                  'Data is stored locally on this device only.',
                  style: TextStyle(
                    fontSize: 13,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              // Text(currentUser?.uid ?? 'N/A'),
              SizedBox(height: SizeConfig.getProportionateHeight(20)),
              InkWell(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: Text(
                        isGuest
                            ? 'Return to the sign-in screen?'
                            : 'Are you sure you want to sign out?',
                        style: Appstyles.normalTextStyle.copyWith(
                          color: Theme.of(
                            dialogContext,
                          ).colorScheme.onSurface,
                        ),
                      ),
                      content: isGuest
                          ? const Text(
                              'Your local guest tasks will remain saved on this device.',
                            )
                          : null,
                      icon: Icon(
                        isGuest ? Icons.login : Icons.logout,
                        color: isGuest ? colorScheme.primary : Colors.red,
                        size: 60,
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: Text(
                            'Cancel',
                            style: Appstyles.normalTextStyle.copyWith(
                              color: Theme.of(
                                dialogContext,
                              ).colorScheme.onSurface,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            // 현재 컨텍스트를 저장
                            final navigator = Navigator.of(dialogContext);
                            final controller =
                                ref.read(authControllerProvider.notifier);
                            if (isGuest) {
                              await controller.exitGuestMode();
                            } else {
                              await controller.signOut();
                            }
                            // 다이얼로그 닫기
                            navigator.pop();
                          },
                          child: Text(
                            isGuest ? 'Sign In' : 'Sign Out',
                            style: Appstyles.normalTextStyle.copyWith(
                              color: isGuest ? colorScheme.primary : Colors.red,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                child: Container(
                  alignment: Alignment.center,
                  height: SizeConfig.getProportionateHeight(50),
                  width: SizeConfig.screenWidth * .80,
                  decoration: BoxDecoration(
                    color: isGuest ? colorScheme.primary : Colors.deepOrange,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isGuest ? 'Sign In / Register' : 'Sign Out',
                    style: Appstyles.titleTextStyle.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 25,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
