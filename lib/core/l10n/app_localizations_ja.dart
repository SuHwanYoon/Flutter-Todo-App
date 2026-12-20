// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'みんなのやること';

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get commonClose => '閉じる';

  @override
  String get commonDelete => '削除';

  @override
  String get commonUpdate => '更新';

  @override
  String commonError(String error) {
    return 'エラー: $error';
  }

  @override
  String get validationRequiredField => 'すべての項目を入力してください';

  @override
  String get validationInvalidEmail => '有効なメールアドレスを入力してください';

  @override
  String get validationWeakPassword => 'パスワードは6文字以上で入力してください';

  @override
  String get taskAddedSuccess => 'タスクを追加しました。';

  @override
  String get taskUpdatedSuccess => 'タスクを更新しました。';

  @override
  String get taskDeletedSuccess => 'タスクを削除しました。';

  @override
  String get navHome => 'ホーム';

  @override
  String get navIncomplete => '未完了';

  @override
  String get navAdd => '追加';

  @override
  String get navCompleted => '完了';

  @override
  String get navAccount => 'アカウント';

  @override
  String get signInTitle => 'アカウントにサインイン 🔐';

  @override
  String get emailHint => 'メールアドレスを入力';

  @override
  String get passwordHint => 'パスワードを入力';

  @override
  String get signInButton => 'サインイン 🔓';

  @override
  String get orDivider => 'または';

  @override
  String get continueAsGuest => 'ゲストとして続ける';

  @override
  String get dontHaveAccount => 'アカウントをお持ちでないですか？';

  @override
  String get registerLink => ' 新規登録👤';

  @override
  String get createAccountTitle => 'アカウントを作成 👤';

  @override
  String get signUpButton => '登録する 👤';

  @override
  String get alreadyHaveAccount => 'すでにアカウントをお持ちですか？';

  @override
  String get signInLink => ' サインイン🔓';

  @override
  String get myAccountTitle => 'マイアカウント';

  @override
  String get accountInformation => 'アカウント情報';

  @override
  String get guestModeLabel => 'ゲストモード';

  @override
  String get guestLocalOnlyNotice => 'データはこの端末内にのみ保存されます。';

  @override
  String get guestExitDialogTitle => 'サインイン画面に戻りますか？';

  @override
  String get guestExitDialogBody => 'ローカルのゲストタスクはこの端末に保存されたままになります。';

  @override
  String get signOutConfirmTitle => 'サインアウトしますか？';

  @override
  String get signInAction => 'サインイン';

  @override
  String get signOutAction => 'サインアウト';

  @override
  String get signInOrRegister => 'サインイン / 新規登録';

  @override
  String get notAvailable => 'なし';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsSectionAppearance => '表示';

  @override
  String get settingsDarkMode => 'ダークモード';

  @override
  String get settingsDarkThemeEnabled => 'ダークテーマが有効です';

  @override
  String get settingsLightThemeEnabled => 'ライトテーマが有効です';

  @override
  String get settingsLanguage => '言語';

  @override
  String get languageSystem => 'システム設定に従う';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageJapanese => '日本語';

  @override
  String get settingsSectionAccount => 'アカウント';

  @override
  String get deleteGuestDataTitle => 'ゲストデータを削除';

  @override
  String get deleteGuestDataSubtitle => '端末内のすべてのタスクと通知を削除します';

  @override
  String get deleteGuestDataDialogTitle => 'ゲストデータを削除しますか？';

  @override
  String get deleteGuestDataDialogBody => 'この端末に保存されているすべてのタスクと通知が完全に削除されます。';

  @override
  String get guestDataDeletedSuccess => 'ローカルのゲストデータをすべて削除しました。';

  @override
  String get deleteAccountTitle => 'アカウント削除';

  @override
  String get deleteAccountSubtitle => 'アカウントを完全に削除します';

  @override
  String get settingsSectionSupport => 'サポート';

  @override
  String get contactUsTitle => 'お問い合わせ';

  @override
  String get contactUsSubtitle => 'ヘルプやフィードバックを送信';

  @override
  String get privacyPolicyTitle => 'プライバシーポリシー';

  @override
  String get privacyPolicySubtitle => 'プライバシーポリシーを読む';

  @override
  String get settingsSectionDeveloper => '開発者';

  @override
  String get developerEmailTitle => '開発者メール';

  @override
  String get deleteAccountHeading => 'アカウントを削除';

  @override
  String get deleteAccountWarningTasks => 'すべてのタスクが完全に削除されます';

  @override
  String get deleteAccountWarningNotifications => '予約されたすべての通知がキャンセルされます';

  @override
  String get deleteAccountWarningIrreversible => '削除したアカウントは復元できません';

  @override
  String get enterPasswordTitle => 'パスワード入力';

  @override
  String get enterPasswordBody => 'アカウント削除を確認するためパスワードを入力してください。';

  @override
  String get passwordLabel => 'パスワード';

  @override
  String get enterYourPasswordError => 'パスワードを入力してください';

  @override
  String get incorrectPasswordError => 'パスワードが正しくありません。もう一度お試しください。';

  @override
  String get myTasksTitle => 'マイタスク';

  @override
  String get incompleteTasksTitle => '未完了のタスク';

  @override
  String get completedTasksTitle => '完了したタスク';

  @override
  String get addTaskTitle => 'タスクを追加';

  @override
  String get noTasks => 'タスクがありません';

  @override
  String get notificationsTooltip => '通知';

  @override
  String get manageAllTasksTooltip => 'すべてのタスクを管理';

  @override
  String get sortTasksTooltip => 'タスクを並び替え';

  @override
  String get completeAll => 'すべて完了';

  @override
  String get incompleteAll => 'すべて未完了';

  @override
  String get deleteAll => 'すべて削除';

  @override
  String get sortDateNewest => '新しい順';

  @override
  String get sortDateOldest => '古い順';

  @override
  String get sortPriorityHigh => '優先度が高い順';

  @override
  String get sortCompletedFirst => '完了済みを先に';

  @override
  String get sortIncompleteFirst => '未完了を先に';

  @override
  String get sortNotificationTime => '通知時刻順';

  @override
  String get noTasksToComplete => '完了できるタスクがありません';

  @override
  String completeAllConfirm(int count) {
    return '$count件のタスクをすべて完了にしますか？';
  }

  @override
  String get completeAction => '完了';

  @override
  String completedTasksCount(int count) {
    return '$count件のタスクを完了にしました';
  }

  @override
  String get noTasksToIncomplete => '未完了に戻すタスクがありません';

  @override
  String incompleteAllConfirm(int count) {
    return '$count件のタスクをすべて未完了にしますか？';
  }

  @override
  String get incompleteAction => '未完了';

  @override
  String markedIncompleteCount(int count) {
    return '$count件のタスクを未完了にしました';
  }

  @override
  String get noTasksToDelete => '削除するタスクがありません';

  @override
  String deleteAllTasksConfirm(int count) {
    return '$count件のタスクをすべて削除しますか？\nこの操作は元に戻せません。';
  }

  @override
  String deletedTasksCount(int count) {
    return '$count件のタスクを削除しました';
  }

  @override
  String get taskTitleLabel => 'タスクタイトル';

  @override
  String get taskTitleHint => 'タスクのタイトルを入力';

  @override
  String get taskDescriptionLabel => 'タスクの詳細';

  @override
  String get taskDescriptionHint => 'タスクの詳細を入力';

  @override
  String get priorityLabel => '優先度';

  @override
  String get priorityLow => '低';

  @override
  String get priorityMedium => '中';

  @override
  String get priorityHigh => '高';

  @override
  String get notificationLabel => '通知';

  @override
  String get selectNotificationTime => '通知日時を選択';

  @override
  String get closeKeyboardTooltip => 'キーボードを閉じる';

  @override
  String get notificationPermissionTitle => '通知の許可';

  @override
  String get notificationPermissionBody =>
      'タスクリマインダーを設定するには通知の許可が必要です。\n設定から通知を有効にしてください。';

  @override
  String get goToSettings => '設定へ移動';

  @override
  String get exactAlarmPermissionTitle => '正確なアラームの許可';

  @override
  String get exactAlarmPermissionBody =>
      '指定した時刻に正確に通知するには、設定でこのアプリの「アラームとリマインダー」を許可してください。';

  @override
  String get deleteTaskTitle => 'タスクを削除';

  @override
  String get deleteTaskConfirm => 'このタスクを削除してもよろしいですか？';

  @override
  String get updateTaskTitle => 'タスクを更新';

  @override
  String get titleLabel => 'タイトル';

  @override
  String get descriptionLabel => '説明';

  @override
  String get notificationDialogTitle => '通知';

  @override
  String get editTime => '時刻を変更';

  @override
  String get removeNotification => '通知を削除';

  @override
  String get notificationsTitle => '通知';

  @override
  String get signInToViewNotifications => '通知を表示するにはサインインしてください';

  @override
  String get deleteAllNotificationsTooltip => 'すべての通知を削除';

  @override
  String get noNotifications => '通知はありません';

  @override
  String get noNotificationsToDelete => '削除する通知がありません';

  @override
  String get notificationDeleted => '通知を削除しました';

  @override
  String deleteAllNotificationsConfirm(int count) {
    return '$count件の通知をすべて削除しますか？\n今後の予約通知もキャンセルされ、アプリバッジがリセットされます。';
  }

  @override
  String deletedAllNotificationsCount(int count) {
    return '$count件の通知をすべて削除しました';
  }

  @override
  String pastSection(int count) {
    return '過去 ($count)';
  }

  @override
  String upcomingSection(int count) {
    return '予定 ($count)';
  }

  @override
  String get taskNotFoundTitle => 'タスクが見つかりません';

  @override
  String get taskNotFoundSubtitle => 'タスクが見つかりません';

  @override
  String get associatedTaskDeletedBody => 'この通知に関連付けられたタスクは削除されました。';

  @override
  String priorityValue(String priority) {
    return '優先度: $priority';
  }

  @override
  String statusValue(String status) {
    return 'ステータス: $status';
  }

  @override
  String get statusCompleted => '完了';

  @override
  String get statusIncomplete => '未完了';

  @override
  String alertTimeValue(String time) {
    return '通知時刻: $time';
  }

  @override
  String get markIncomplete => '未完了にする';

  @override
  String get markComplete => '完了にする';

  @override
  String get deleteNotificationTooltip => '通知を削除';

  @override
  String get notificationReminderTitle => 'タスクリマインダー';

  @override
  String get notificationReminderBody => 'お忘れなく！';
}
