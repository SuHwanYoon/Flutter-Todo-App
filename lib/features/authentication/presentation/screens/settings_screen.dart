import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_todo_app/core/l10n/app_localizations.dart';
import 'package:flutter_todo_app/core/l10n/l10n_extensions.dart';
import 'package:flutter_todo_app/core/l10n/locale_provider.dart';
import 'package:flutter_todo_app/core/theme/theme_provider.dart';
import 'package:flutter_todo_app/features/authentication/application/guest_session_provider.dart';
import 'package:flutter_todo_app/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:flutter_todo_app/features/authentication/presentation/screens/delete_account_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final themeMode = ref.watch(appThemeModeProvider);
    final isDarkMode = themeMode == ThemeMode.dark;
    final isGuest = ref.watch(isGuestSessionProvider);
    ref.watch(appLocaleProvider);
    final languageOption = ref.read(appLocaleProvider.notifier).currentOption;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
      ),
      body: ListView(
        children: [
          // Appearance Section
          _buildSectionHeader(context, l10n.settingsSectionAppearance),
          SwitchListTile(
            title: Text(l10n.settingsDarkMode),
            subtitle: Text(
              isDarkMode
                  ? l10n.settingsDarkThemeEnabled
                  : l10n.settingsLightThemeEnabled,
            ),
            secondary: Icon(
              isDarkMode ? Icons.dark_mode : Icons.light_mode,
              color: isDarkMode ? Colors.amber : Colors.orange,
            ),
            value: isDarkMode,
            onChanged: (value) {
              ref.read(appThemeModeProvider.notifier).toggleTheme();
            },
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l10n.settingsLanguage),
            subtitle: Text(_languageLabel(l10n, languageOption)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showLanguageDialog(context, ref, languageOption),
          ),

          const SizedBox(height: 16),

          // Account Section
          _buildSectionHeader(context, l10n.settingsSectionAccount),
          if (isGuest)
            ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: Text(l10n.deleteGuestDataTitle),
              subtitle: Text(l10n.deleteGuestDataSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _confirmClearGuestData(context, ref),
            )
          else
            ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: Text(l10n.deleteAccountTitle),
              subtitle: Text(l10n.deleteAccountSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const DeleteAccountScreen(),
                  ),
                );
              },
            ),

          const SizedBox(height: 16),

          // Support Section
          _buildSectionHeader(context, l10n.settingsSectionSupport),
          ListTile(
            leading: const Icon(Icons.mail_outline),
            title: Text(l10n.contactUsTitle),
            subtitle: Text(l10n.contactUsSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _launchUrl('https://forms.gle/MCcaaTJ2bKhyNp6a7'),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l10n.privacyPolicyTitle),
            subtitle: Text(l10n.privacyPolicySubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _launchUrl('https://doc-hosting.flycricket.io/oneulyi-halil-privacy-policy/f8f480a5-fa2d-4c65-b550-32bcb6f3b5b3/privacy'),
          ),

          const SizedBox(height: 16),

          // Developer Section
          _buildSectionHeader(context, l10n.settingsSectionDeveloper),
          ListTile(
            leading: const Icon(Icons.email_outlined),
            title: Text(l10n.developerEmailTitle),
            subtitle: const Text('suhwan6@gmail.com'),
          ),
        ],
      ),
    );
  }

  String _languageLabel(AppLocalizations l10n, AppLanguageOption option) {
    switch (option) {
      case AppLanguageOption.system:
        return l10n.languageSystem;
      case AppLanguageOption.en:
        return l10n.languageEnglish;
      case AppLanguageOption.ko:
        return l10n.languageKorean;
      case AppLanguageOption.ja:
        return l10n.languageJapanese;
    }
  }

  Future<void> _showLanguageDialog(
    BuildContext context,
    WidgetRef ref,
    AppLanguageOption currentOption,
  ) async {
    final l10n = context.l10n;
    final selected = await showDialog<AppLanguageOption>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l10n.settingsLanguage),
        children: AppLanguageOption.values.map((option) {
          final isSelected = option == currentOption;
          return SimpleDialogOption(
            onPressed: () => Navigator.pop(dialogContext, option),
            child: Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: isSelected
                      ? Theme.of(dialogContext).colorScheme.primary
                      : null,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Text(
                  _languageLabel(l10n, option),
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : null,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );

    if (selected == null || selected == currentOption) return;
    await ref.read(appLocaleProvider.notifier).setLanguageOption(selected);
  }

  // 섹션 헤더 위젯
  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  // 게스트 로컬 데이터 초기화 확인 다이얼로그
  Future<void> _confirmClearGuestData(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteGuestDataDialogTitle),
        content: Text(l10n.deleteGuestDataDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              l10n.commonDelete,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await ref.read(authControllerProvider.notifier).clearGuestData();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.guestDataDeletedSuccess),
      ),
    );
  }

  // URL 열기
  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

}
