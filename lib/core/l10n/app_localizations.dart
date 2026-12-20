import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('ko'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Everyone\'s Todo'**
  String get appTitle;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get commonUpdate;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String commonError(String error);

  /// No description provided for @validationRequiredField.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all fields'**
  String get validationRequiredField;

  /// No description provided for @validationInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get validationInvalidEmail;

  /// No description provided for @validationWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get validationWeakPassword;

  /// No description provided for @taskAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Task added successfully.'**
  String get taskAddedSuccess;

  /// No description provided for @taskUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Task updated successfully.'**
  String get taskUpdatedSuccess;

  /// No description provided for @taskDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Task deleted successfully.'**
  String get taskDeletedSuccess;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get navIncomplete;

  /// No description provided for @navAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get navAdd;

  /// No description provided for @navCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get navCompleted;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign In to your account! 🔐'**
  String get signInTitle;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get emailHint;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get passwordHint;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In 🔓'**
  String get signInButton;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get orDivider;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as Guest'**
  String get continueAsGuest;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @registerLink.
  ///
  /// In en, this message translates to:
  /// **' Register👤'**
  String get registerLink;

  /// No description provided for @createAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account! 👤'**
  String get createAccountTitle;

  /// No description provided for @signUpButton.
  ///
  /// In en, this message translates to:
  /// **'Sign Up 👤'**
  String get signUpButton;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @signInLink.
  ///
  /// In en, this message translates to:
  /// **' Sign In🔓'**
  String get signInLink;

  /// No description provided for @myAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'My Account'**
  String get myAccountTitle;

  /// No description provided for @accountInformation.
  ///
  /// In en, this message translates to:
  /// **'Account Information'**
  String get accountInformation;

  /// No description provided for @guestModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Guest Mode'**
  String get guestModeLabel;

  /// No description provided for @guestLocalOnlyNotice.
  ///
  /// In en, this message translates to:
  /// **'Data is stored locally on this device only.'**
  String get guestLocalOnlyNotice;

  /// No description provided for @guestExitDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Return to the sign-in screen?'**
  String get guestExitDialogTitle;

  /// No description provided for @guestExitDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Your local guest tasks will remain saved on this device.'**
  String get guestExitDialogBody;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get signOutConfirmTitle;

  /// No description provided for @signInAction.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInAction;

  /// No description provided for @signOutAction.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOutAction;

  /// No description provided for @signInOrRegister.
  ///
  /// In en, this message translates to:
  /// **'Sign In / Register'**
  String get signInOrRegister;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get notAvailable;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsSectionAppearance;

  /// No description provided for @settingsDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get settingsDarkMode;

  /// No description provided for @settingsDarkThemeEnabled.
  ///
  /// In en, this message translates to:
  /// **'Dark theme enabled'**
  String get settingsDarkThemeEnabled;

  /// No description provided for @settingsLightThemeEnabled.
  ///
  /// In en, this message translates to:
  /// **'Light theme enabled'**
  String get settingsLightThemeEnabled;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageKorean.
  ///
  /// In en, this message translates to:
  /// **'한국어'**
  String get languageKorean;

  /// No description provided for @languageJapanese.
  ///
  /// In en, this message translates to:
  /// **'日本語'**
  String get languageJapanese;

  /// No description provided for @settingsSectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsSectionAccount;

  /// No description provided for @deleteGuestDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Guest Data'**
  String get deleteGuestDataTitle;

  /// No description provided for @deleteGuestDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all local tasks and notifications'**
  String get deleteGuestDataSubtitle;

  /// No description provided for @deleteGuestDataDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Guest Data?'**
  String get deleteGuestDataDialogTitle;

  /// No description provided for @deleteGuestDataDialogBody.
  ///
  /// In en, this message translates to:
  /// **'All locally saved tasks and reminders on this device will be permanently deleted.'**
  String get deleteGuestDataDialogBody;

  /// No description provided for @guestDataDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'All local guest data has been deleted.'**
  String get guestDataDeletedSuccess;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete your account'**
  String get deleteAccountSubtitle;

  /// No description provided for @settingsSectionSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsSectionSupport;

  /// No description provided for @contactUsTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUsTitle;

  /// No description provided for @contactUsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get help or send feedback'**
  String get contactUsSubtitle;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyTitle;

  /// No description provided for @privacyPolicySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Read our privacy policy'**
  String get privacyPolicySubtitle;

  /// No description provided for @settingsSectionDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get settingsSectionDeveloper;

  /// No description provided for @developerEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Developer Email'**
  String get developerEmailTitle;

  /// No description provided for @deleteAccountHeading.
  ///
  /// In en, this message translates to:
  /// **'Delete Your Account'**
  String get deleteAccountHeading;

  /// No description provided for @deleteAccountWarningTasks.
  ///
  /// In en, this message translates to:
  /// **'All your tasks will be permanently deleted'**
  String get deleteAccountWarningTasks;

  /// No description provided for @deleteAccountWarningNotifications.
  ///
  /// In en, this message translates to:
  /// **'All scheduled notifications will be cancelled'**
  String get deleteAccountWarningNotifications;

  /// No description provided for @deleteAccountWarningIrreversible.
  ///
  /// In en, this message translates to:
  /// **'Your account cannot be recovered'**
  String get deleteAccountWarningIrreversible;

  /// No description provided for @enterPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Password'**
  String get enterPasswordTitle;

  /// No description provided for @enterPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password to confirm account deletion.'**
  String get enterPasswordBody;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @enterYourPasswordError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get enterYourPasswordError;

  /// No description provided for @incorrectPasswordError.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Please try again.'**
  String get incorrectPasswordError;

  /// No description provided for @myTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'My Tasks'**
  String get myTasksTitle;

  /// No description provided for @incompleteTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Incomplete Tasks'**
  String get incompleteTasksTitle;

  /// No description provided for @completedTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete Tasks'**
  String get completedTasksTitle;

  /// No description provided for @addTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Task'**
  String get addTaskTitle;

  /// No description provided for @noTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks'**
  String get noTasks;

  /// No description provided for @notificationsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTooltip;

  /// No description provided for @manageAllTasksTooltip.
  ///
  /// In en, this message translates to:
  /// **'Manage all tasks'**
  String get manageAllTasksTooltip;

  /// No description provided for @sortTasksTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sort tasks'**
  String get sortTasksTooltip;

  /// No description provided for @completeAll.
  ///
  /// In en, this message translates to:
  /// **'Complete All'**
  String get completeAll;

  /// No description provided for @incompleteAll.
  ///
  /// In en, this message translates to:
  /// **'Incomplete All'**
  String get incompleteAll;

  /// No description provided for @deleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete All'**
  String get deleteAll;

  /// No description provided for @sortDateNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest First'**
  String get sortDateNewest;

  /// No description provided for @sortDateOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest First'**
  String get sortDateOldest;

  /// No description provided for @sortPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'Priority (High to Low)'**
  String get sortPriorityHigh;

  /// No description provided for @sortCompletedFirst.
  ///
  /// In en, this message translates to:
  /// **'Completed First'**
  String get sortCompletedFirst;

  /// No description provided for @sortIncompleteFirst.
  ///
  /// In en, this message translates to:
  /// **'Incomplete First'**
  String get sortIncompleteFirst;

  /// No description provided for @sortNotificationTime.
  ///
  /// In en, this message translates to:
  /// **'Notification Time'**
  String get sortNotificationTime;

  /// No description provided for @noTasksToComplete.
  ///
  /// In en, this message translates to:
  /// **'No tasks to complete'**
  String get noTasksToComplete;

  /// No description provided for @completeAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Mark all {count} tasks as complete?'**
  String completeAllConfirm(int count);

  /// No description provided for @completeAction.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get completeAction;

  /// No description provided for @completedTasksCount.
  ///
  /// In en, this message translates to:
  /// **'Completed {count} tasks'**
  String completedTasksCount(int count);

  /// No description provided for @noTasksToIncomplete.
  ///
  /// In en, this message translates to:
  /// **'No tasks to mark as incomplete'**
  String get noTasksToIncomplete;

  /// No description provided for @incompleteAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Mark all {count} tasks as incomplete?'**
  String incompleteAllConfirm(int count);

  /// No description provided for @incompleteAction.
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get incompleteAction;

  /// No description provided for @markedIncompleteCount.
  ///
  /// In en, this message translates to:
  /// **'Marked {count} tasks as incomplete'**
  String markedIncompleteCount(int count);

  /// No description provided for @noTasksToDelete.
  ///
  /// In en, this message translates to:
  /// **'No tasks to delete'**
  String get noTasksToDelete;

  /// No description provided for @deleteAllTasksConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete all {count} tasks?\nThis action cannot be undone.'**
  String deleteAllTasksConfirm(int count);

  /// No description provided for @deletedTasksCount.
  ///
  /// In en, this message translates to:
  /// **'Deleted {count} tasks'**
  String deletedTasksCount(int count);

  /// No description provided for @taskTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Task Title'**
  String get taskTitleLabel;

  /// No description provided for @taskTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Enter task title'**
  String get taskTitleHint;

  /// No description provided for @taskDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Task Description'**
  String get taskDescriptionLabel;

  /// No description provided for @taskDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Enter task description'**
  String get taskDescriptionHint;

  /// No description provided for @priorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priorityLabel;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @notificationLabel.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notificationLabel;

  /// No description provided for @selectNotificationTime.
  ///
  /// In en, this message translates to:
  /// **'Select notification time'**
  String get selectNotificationTime;

  /// No description provided for @closeKeyboardTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close keyboard'**
  String get closeKeyboardTooltip;

  /// No description provided for @notificationPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification Permission'**
  String get notificationPermissionTitle;

  /// No description provided for @notificationPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Notification permission is required to schedule task reminders.\nPlease enable notifications in Settings.'**
  String get notificationPermissionBody;

  /// No description provided for @goToSettings.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings'**
  String get goToSettings;

  /// No description provided for @exactAlarmPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Exact Alarm Permission'**
  String get exactAlarmPermissionTitle;

  /// No description provided for @exactAlarmPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'To schedule notifications at a precise time, please grant the \"Alarms & reminders\" permission for this app in your settings.'**
  String get exactAlarmPermissionBody;

  /// No description provided for @deleteTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Task'**
  String get deleteTaskTitle;

  /// No description provided for @deleteTaskConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this task?'**
  String get deleteTaskConfirm;

  /// No description provided for @updateTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Task'**
  String get updateTaskTitle;

  /// No description provided for @titleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @notificationDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notificationDialogTitle;

  /// No description provided for @editTime.
  ///
  /// In en, this message translates to:
  /// **'Edit Time'**
  String get editTime;

  /// No description provided for @removeNotification.
  ///
  /// In en, this message translates to:
  /// **'Remove Notification'**
  String get removeNotification;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @signInToViewNotifications.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to view notifications'**
  String get signInToViewNotifications;

  /// No description provided for @deleteAllNotificationsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete All Notifications'**
  String get deleteAllNotificationsTooltip;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// No description provided for @noNotificationsToDelete.
  ///
  /// In en, this message translates to:
  /// **'No notifications to delete'**
  String get noNotificationsToDelete;

  /// No description provided for @notificationDeleted.
  ///
  /// In en, this message translates to:
  /// **'Notification deleted'**
  String get notificationDeleted;

  /// No description provided for @deleteAllNotificationsConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete all {count} notifications?\nThis will also cancel upcoming scheduled alerts and clear the app badge.'**
  String deleteAllNotificationsConfirm(int count);

  /// No description provided for @deletedAllNotificationsCount.
  ///
  /// In en, this message translates to:
  /// **'Deleted all {count} notifications'**
  String deletedAllNotificationsCount(int count);

  /// No description provided for @pastSection.
  ///
  /// In en, this message translates to:
  /// **'Past ({count})'**
  String pastSection(int count);

  /// No description provided for @upcomingSection.
  ///
  /// In en, this message translates to:
  /// **'Upcoming ({count})'**
  String upcomingSection(int count);

  /// No description provided for @taskNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Task Not Found'**
  String get taskNotFoundTitle;

  /// No description provided for @taskNotFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Task not found'**
  String get taskNotFoundSubtitle;

  /// No description provided for @associatedTaskDeletedBody.
  ///
  /// In en, this message translates to:
  /// **'The task associated with this notification was deleted.'**
  String get associatedTaskDeletedBody;

  /// No description provided for @priorityValue.
  ///
  /// In en, this message translates to:
  /// **'Priority: {priority}'**
  String priorityValue(String priority);

  /// No description provided for @statusValue.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String statusValue(String status);

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get statusIncomplete;

  /// No description provided for @alertTimeValue.
  ///
  /// In en, this message translates to:
  /// **'Alert Time: {time}'**
  String alertTimeValue(String time);

  /// No description provided for @markIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Mark Incomplete'**
  String get markIncomplete;

  /// No description provided for @markComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark Complete'**
  String get markComplete;

  /// No description provided for @deleteNotificationTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete notification'**
  String get deleteNotificationTooltip;

  /// No description provided for @notificationReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Task Reminder'**
  String get notificationReminderTitle;

  /// No description provided for @notificationReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Don\'t forget!'**
  String get notificationReminderBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
