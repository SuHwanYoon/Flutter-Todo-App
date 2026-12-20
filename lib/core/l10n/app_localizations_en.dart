// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Everyone\'s Todo';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonUpdate => 'Update';

  @override
  String commonError(String error) {
    return 'Error: $error';
  }

  @override
  String get validationRequiredField => 'Please fill in all fields';

  @override
  String get validationInvalidEmail => 'Please enter a valid email address';

  @override
  String get validationWeakPassword => 'Password must be at least 6 characters';

  @override
  String get taskAddedSuccess => 'Task added successfully.';

  @override
  String get taskUpdatedSuccess => 'Task updated successfully.';

  @override
  String get taskDeletedSuccess => 'Task deleted successfully.';

  @override
  String get navHome => 'Home';

  @override
  String get navIncomplete => 'Incomplete';

  @override
  String get navAdd => 'Add';

  @override
  String get navCompleted => 'Completed';

  @override
  String get navAccount => 'Account';

  @override
  String get signInTitle => 'Sign In to your account! 🔐';

  @override
  String get emailHint => 'Enter your email';

  @override
  String get passwordHint => 'Enter password';

  @override
  String get signInButton => 'Sign In 🔓';

  @override
  String get orDivider => 'OR';

  @override
  String get continueAsGuest => 'Continue as Guest';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get registerLink => ' Register👤';

  @override
  String get createAccountTitle => 'Create your account! 👤';

  @override
  String get signUpButton => 'Sign Up 👤';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get signInLink => ' Sign In🔓';

  @override
  String get myAccountTitle => 'My Account';

  @override
  String get accountInformation => 'Account Information';

  @override
  String get guestModeLabel => 'Guest Mode';

  @override
  String get guestLocalOnlyNotice =>
      'Data is stored locally on this device only.';

  @override
  String get guestExitDialogTitle => 'Return to the sign-in screen?';

  @override
  String get guestExitDialogBody =>
      'Your local guest tasks will remain saved on this device.';

  @override
  String get signOutConfirmTitle => 'Are you sure you want to sign out?';

  @override
  String get signInAction => 'Sign In';

  @override
  String get signOutAction => 'Sign Out';

  @override
  String get signInOrRegister => 'Sign In / Register';

  @override
  String get notAvailable => 'N/A';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsDarkMode => 'Dark Mode';

  @override
  String get settingsDarkThemeEnabled => 'Dark theme enabled';

  @override
  String get settingsLightThemeEnabled => 'Light theme enabled';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'System Default';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageJapanese => '日本語';

  @override
  String get settingsSectionAccount => 'Account';

  @override
  String get deleteGuestDataTitle => 'Delete Guest Data';

  @override
  String get deleteGuestDataSubtitle =>
      'Clear all local tasks and notifications';

  @override
  String get deleteGuestDataDialogTitle => 'Delete Guest Data?';

  @override
  String get deleteGuestDataDialogBody =>
      'All locally saved tasks and reminders on this device will be permanently deleted.';

  @override
  String get guestDataDeletedSuccess =>
      'All local guest data has been deleted.';

  @override
  String get deleteAccountTitle => 'Delete Account';

  @override
  String get deleteAccountSubtitle => 'Permanently delete your account';

  @override
  String get settingsSectionSupport => 'Support';

  @override
  String get contactUsTitle => 'Contact Us';

  @override
  String get contactUsSubtitle => 'Get help or send feedback';

  @override
  String get privacyPolicyTitle => 'Privacy Policy';

  @override
  String get privacyPolicySubtitle => 'Read our privacy policy';

  @override
  String get settingsSectionDeveloper => 'Developer';

  @override
  String get developerEmailTitle => 'Developer Email';

  @override
  String get deleteAccountHeading => 'Delete Your Account';

  @override
  String get deleteAccountWarningTasks =>
      'All your tasks will be permanently deleted';

  @override
  String get deleteAccountWarningNotifications =>
      'All scheduled notifications will be cancelled';

  @override
  String get deleteAccountWarningIrreversible =>
      'Your account cannot be recovered';

  @override
  String get enterPasswordTitle => 'Enter Password';

  @override
  String get enterPasswordBody =>
      'Please enter your password to confirm account deletion.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get enterYourPasswordError => 'Please enter your password';

  @override
  String get incorrectPasswordError => 'Incorrect password. Please try again.';

  @override
  String get myTasksTitle => 'My Tasks';

  @override
  String get incompleteTasksTitle => 'Incomplete Tasks';

  @override
  String get completedTasksTitle => 'Complete Tasks';

  @override
  String get addTaskTitle => 'Add Task';

  @override
  String get noTasks => 'No tasks';

  @override
  String get notificationsTooltip => 'Notifications';

  @override
  String get manageAllTasksTooltip => 'Manage all tasks';

  @override
  String get sortTasksTooltip => 'Sort tasks';

  @override
  String get completeAll => 'Complete All';

  @override
  String get incompleteAll => 'Incomplete All';

  @override
  String get deleteAll => 'Delete All';

  @override
  String get sortDateNewest => 'Newest First';

  @override
  String get sortDateOldest => 'Oldest First';

  @override
  String get sortPriorityHigh => 'Priority (High to Low)';

  @override
  String get sortCompletedFirst => 'Completed First';

  @override
  String get sortIncompleteFirst => 'Incomplete First';

  @override
  String get sortNotificationTime => 'Notification Time';

  @override
  String get noTasksToComplete => 'No tasks to complete';

  @override
  String completeAllConfirm(int count) {
    return 'Mark all $count tasks as complete?';
  }

  @override
  String get completeAction => 'Complete';

  @override
  String completedTasksCount(int count) {
    return 'Completed $count tasks';
  }

  @override
  String get noTasksToIncomplete => 'No tasks to mark as incomplete';

  @override
  String incompleteAllConfirm(int count) {
    return 'Mark all $count tasks as incomplete?';
  }

  @override
  String get incompleteAction => 'Incomplete';

  @override
  String markedIncompleteCount(int count) {
    return 'Marked $count tasks as incomplete';
  }

  @override
  String get noTasksToDelete => 'No tasks to delete';

  @override
  String deleteAllTasksConfirm(int count) {
    return 'Delete all $count tasks?\nThis action cannot be undone.';
  }

  @override
  String deletedTasksCount(int count) {
    return 'Deleted $count tasks';
  }

  @override
  String get taskTitleLabel => 'Task Title';

  @override
  String get taskTitleHint => 'Enter task title';

  @override
  String get taskDescriptionLabel => 'Task Description';

  @override
  String get taskDescriptionHint => 'Enter task description';

  @override
  String get priorityLabel => 'Priority';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get notificationLabel => 'Notification';

  @override
  String get selectNotificationTime => 'Select notification time';

  @override
  String get closeKeyboardTooltip => 'Close keyboard';

  @override
  String get notificationPermissionTitle => 'Notification Permission';

  @override
  String get notificationPermissionBody =>
      'Notification permission is required to schedule task reminders.\nPlease enable notifications in Settings.';

  @override
  String get goToSettings => 'Go to Settings';

  @override
  String get exactAlarmPermissionTitle => 'Exact Alarm Permission';

  @override
  String get exactAlarmPermissionBody =>
      'To schedule notifications at a precise time, please grant the \"Alarms & reminders\" permission for this app in your settings.';

  @override
  String get deleteTaskTitle => 'Delete Task';

  @override
  String get deleteTaskConfirm => 'Are you sure you want to delete this task?';

  @override
  String get updateTaskTitle => 'Update Task';

  @override
  String get titleLabel => 'Title';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get notificationDialogTitle => 'Notification';

  @override
  String get editTime => 'Edit Time';

  @override
  String get removeNotification => 'Remove Notification';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get signInToViewNotifications =>
      'Please sign in to view notifications';

  @override
  String get deleteAllNotificationsTooltip => 'Delete All Notifications';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get noNotificationsToDelete => 'No notifications to delete';

  @override
  String get notificationDeleted => 'Notification deleted';

  @override
  String deleteAllNotificationsConfirm(int count) {
    return 'Delete all $count notifications?\nThis will also cancel upcoming scheduled alerts and clear the app badge.';
  }

  @override
  String deletedAllNotificationsCount(int count) {
    return 'Deleted all $count notifications';
  }

  @override
  String pastSection(int count) {
    return 'Past ($count)';
  }

  @override
  String upcomingSection(int count) {
    return 'Upcoming ($count)';
  }

  @override
  String get taskNotFoundTitle => 'Task Not Found';

  @override
  String get taskNotFoundSubtitle => 'Task not found';

  @override
  String get associatedTaskDeletedBody =>
      'The task associated with this notification was deleted.';

  @override
  String priorityValue(String priority) {
    return 'Priority: $priority';
  }

  @override
  String statusValue(String status) {
    return 'Status: $status';
  }

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusIncomplete => 'Incomplete';

  @override
  String alertTimeValue(String time) {
    return 'Alert Time: $time';
  }

  @override
  String get markIncomplete => 'Mark Incomplete';

  @override
  String get markComplete => 'Mark Complete';

  @override
  String get deleteNotificationTooltip => 'Delete notification';

  @override
  String get notificationReminderTitle => 'Task Reminder';

  @override
  String get notificationReminderBody => 'Don\'t forget!';
}
