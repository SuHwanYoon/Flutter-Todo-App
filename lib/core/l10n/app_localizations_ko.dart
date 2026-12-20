// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => '모두의 할일';

  @override
  String get commonCancel => '취소';

  @override
  String get commonClose => '닫기';

  @override
  String get commonDelete => '삭제';

  @override
  String get commonUpdate => '수정';

  @override
  String commonError(String error) {
    return '오류: $error';
  }

  @override
  String get validationRequiredField => '모든 항목을 입력해 주세요';

  @override
  String get validationInvalidEmail => '올바른 이메일 주소를 입력해 주세요';

  @override
  String get validationWeakPassword => '비밀번호는 6자 이상이어야 합니다';

  @override
  String get taskAddedSuccess => '할 일이 추가되었습니다.';

  @override
  String get taskUpdatedSuccess => '할 일이 수정되었습니다.';

  @override
  String get taskDeletedSuccess => '할 일이 삭제되었습니다.';

  @override
  String get navHome => '홈';

  @override
  String get navIncomplete => '미완료';

  @override
  String get navAdd => '추가';

  @override
  String get navCompleted => '완료';

  @override
  String get navAccount => '계정';

  @override
  String get signInTitle => '계정에 로그인하세요! 🔐';

  @override
  String get emailHint => '이메일을 입력하세요';

  @override
  String get passwordHint => '비밀번호를 입력하세요';

  @override
  String get signInButton => '로그인 🔓';

  @override
  String get orDivider => '또는';

  @override
  String get continueAsGuest => '게스트로 계속하기';

  @override
  String get dontHaveAccount => '계정이 없으신가요?';

  @override
  String get registerLink => ' 회원가입👤';

  @override
  String get createAccountTitle => '새 계정을 만드세요! 👤';

  @override
  String get signUpButton => '회원가입 👤';

  @override
  String get alreadyHaveAccount => '이미 계정이 있으신가요?';

  @override
  String get signInLink => ' 로그인🔓';

  @override
  String get myAccountTitle => '내 계정';

  @override
  String get accountInformation => '계정 정보';

  @override
  String get guestModeLabel => '게스트 모드';

  @override
  String get guestLocalOnlyNotice => '데이터는 현재 기기 내부에만 저장됩니다.';

  @override
  String get guestExitDialogTitle => '로그인 화면으로 이동할까요?';

  @override
  String get guestExitDialogBody => '로컬에 저장된 게스트 할 일은 이 기기에 그대로 유지됩니다.';

  @override
  String get signOutConfirmTitle => '로그아웃 하시겠습니까?';

  @override
  String get signInAction => '로그인';

  @override
  String get signOutAction => '로그아웃';

  @override
  String get signInOrRegister => '로그인 / 회원가입';

  @override
  String get notAvailable => '없음';

  @override
  String get settingsTitle => '설정';

  @override
  String get settingsSectionAppearance => '화면';

  @override
  String get settingsDarkMode => '다크 모드';

  @override
  String get settingsDarkThemeEnabled => '다크 테마 사용 중';

  @override
  String get settingsLightThemeEnabled => '라이트 테마 사용 중';

  @override
  String get settingsLanguage => '언어';

  @override
  String get languageSystem => '시스템 기본값';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageJapanese => '日本語';

  @override
  String get settingsSectionAccount => '계정';

  @override
  String get deleteGuestDataTitle => '게스트 데이터 삭제';

  @override
  String get deleteGuestDataSubtitle => '기기에 저장된 모든 할 일과 알림 삭제';

  @override
  String get deleteGuestDataDialogTitle => '게스트 데이터를 삭제할까요?';

  @override
  String get deleteGuestDataDialogBody =>
      '이 기기에 저장된 모든 로컬 할 일과 예약 알림이 영구적으로 삭제됩니다.';

  @override
  String get guestDataDeletedSuccess => '모든 로컬 게스트 데이터가 삭제되었습니다.';

  @override
  String get deleteAccountTitle => '계정 삭제';

  @override
  String get deleteAccountSubtitle => '계정을 영구적으로 삭제합니다';

  @override
  String get settingsSectionSupport => '지원';

  @override
  String get contactUsTitle => '문의하기';

  @override
  String get contactUsSubtitle => '도움말 요청 또는 피드백 보내기';

  @override
  String get privacyPolicyTitle => '개인정보 처리방침';

  @override
  String get privacyPolicySubtitle => '개인정보 처리방침 읽기';

  @override
  String get settingsSectionDeveloper => '개발자';

  @override
  String get developerEmailTitle => '개발자 이메일';

  @override
  String get deleteAccountHeading => '계정 삭제';

  @override
  String get deleteAccountWarningTasks => '모든 할 일이 영구적으로 삭제됩니다';

  @override
  String get deleteAccountWarningNotifications => '예약된 모든 알림이 취소됩니다';

  @override
  String get deleteAccountWarningIrreversible => '삭제된 계정은 복구할 수 없습니다';

  @override
  String get enterPasswordTitle => '비밀번호 입력';

  @override
  String get enterPasswordBody => '계정 삭제를 확인하려면 비밀번호를 입력해 주세요.';

  @override
  String get passwordLabel => '비밀번호';

  @override
  String get enterYourPasswordError => '비밀번호를 입력해 주세요';

  @override
  String get incorrectPasswordError => '비밀번호가 올바르지 않습니다. 다시 시도해 주세요.';

  @override
  String get myTasksTitle => '내 할 일';

  @override
  String get incompleteTasksTitle => '미완료 할 일';

  @override
  String get completedTasksTitle => '완료된 할 일';

  @override
  String get addTaskTitle => '할 일 추가';

  @override
  String get noTasks => '할 일이 없습니다';

  @override
  String get notificationsTooltip => '알림';

  @override
  String get manageAllTasksTooltip => '전체 할 일 관리';

  @override
  String get sortTasksTooltip => '할 일 정렬';

  @override
  String get completeAll => '모두 완료';

  @override
  String get incompleteAll => '모두 미완료';

  @override
  String get deleteAll => '모두 삭제';

  @override
  String get sortDateNewest => '최신순';

  @override
  String get sortDateOldest => '오래된순';

  @override
  String get sortPriorityHigh => '우선순위 높은순';

  @override
  String get sortCompletedFirst => '완료 항목 먼저';

  @override
  String get sortIncompleteFirst => '미완료 항목 먼저';

  @override
  String get sortNotificationTime => '알림 시간순';

  @override
  String get noTasksToComplete => '완료할 할 일이 없습니다';

  @override
  String completeAllConfirm(int count) {
    return '$count개의 할 일을 모두 완료 처리할까요?';
  }

  @override
  String get completeAction => '완료';

  @override
  String completedTasksCount(int count) {
    return '$count개의 할 일을 완료했습니다';
  }

  @override
  String get noTasksToIncomplete => '미완료로 변경할 할 일이 없습니다';

  @override
  String incompleteAllConfirm(int count) {
    return '$count개의 할 일을 모두 미완료로 변경할까요?';
  }

  @override
  String get incompleteAction => '미완료';

  @override
  String markedIncompleteCount(int count) {
    return '$count개의 할 일을 미완료로 변경했습니다';
  }

  @override
  String get noTasksToDelete => '삭제할 할 일이 없습니다';

  @override
  String deleteAllTasksConfirm(int count) {
    return '$count개의 할 일을 모두 삭제할까요?\n이 작업은 되돌릴 수 없습니다.';
  }

  @override
  String deletedTasksCount(int count) {
    return '$count개의 할 일을 삭제했습니다';
  }

  @override
  String get taskTitleLabel => '할 일 제목';

  @override
  String get taskTitleHint => '할 일 제목을 입력하세요';

  @override
  String get taskDescriptionLabel => '할 일 설명';

  @override
  String get taskDescriptionHint => '할 일 설명을 입력하세요';

  @override
  String get priorityLabel => '우선순위';

  @override
  String get priorityLow => '낮음';

  @override
  String get priorityMedium => '보통';

  @override
  String get priorityHigh => '높음';

  @override
  String get notificationLabel => '알림';

  @override
  String get selectNotificationTime => '알림 시간 선택';

  @override
  String get closeKeyboardTooltip => '키보드 닫기';

  @override
  String get notificationPermissionTitle => '알림 권한';

  @override
  String get notificationPermissionBody =>
      '할 일 예약 알림을 설정하려면 알림 권한이 필요합니다.\n설정에서 알림 권한을 허용해 주세요.';

  @override
  String get goToSettings => '설정으로 이동';

  @override
  String get exactAlarmPermissionTitle => '정확한 알람 권한';

  @override
  String get exactAlarmPermissionBody =>
      '정확한 시간에 알림을 받으려면 설정에서 이 앱의 \"알람 및 리마인더\" 권한을 허용해 주세요.';

  @override
  String get deleteTaskTitle => '할 일 삭제';

  @override
  String get deleteTaskConfirm => '이 할 일을 삭제하시겠습니까?';

  @override
  String get updateTaskTitle => '할 일 수정';

  @override
  String get titleLabel => '제목';

  @override
  String get descriptionLabel => '설명';

  @override
  String get notificationDialogTitle => '알림';

  @override
  String get editTime => '시간 수정';

  @override
  String get removeNotification => '알림 삭제';

  @override
  String get notificationsTitle => '알림 목록';

  @override
  String get signInToViewNotifications => '알림을 보려면 로그인해 주세요';

  @override
  String get deleteAllNotificationsTooltip => '모든 알림 삭제';

  @override
  String get noNotifications => '알림이 없습니다';

  @override
  String get noNotificationsToDelete => '삭제할 알림이 없습니다';

  @override
  String get notificationDeleted => '알림이 삭제되었습니다';

  @override
  String deleteAllNotificationsConfirm(int count) {
    return '$count개의 알림을 모두 삭제할까요?\n예약된 알림이 모두 취소되고 앱 배지가 초기화됩니다.';
  }

  @override
  String deletedAllNotificationsCount(int count) {
    return '$count개의 알림을 모두 삭제했습니다';
  }

  @override
  String pastSection(int count) {
    return '지난 알림 ($count)';
  }

  @override
  String upcomingSection(int count) {
    return '예정된 알림 ($count)';
  }

  @override
  String get taskNotFoundTitle => '할 일을 찾을 수 없음';

  @override
  String get taskNotFoundSubtitle => '할 일을 찾을 수 없음';

  @override
  String get associatedTaskDeletedBody => '이 알림과 연결된 할 일이 삭제되었습니다.';

  @override
  String priorityValue(String priority) {
    return '우선순위: $priority';
  }

  @override
  String statusValue(String status) {
    return '상태: $status';
  }

  @override
  String get statusCompleted => '완료';

  @override
  String get statusIncomplete => '미완료';

  @override
  String alertTimeValue(String time) {
    return '알림 시간: $time';
  }

  @override
  String get markIncomplete => '미완료로 표시';

  @override
  String get markComplete => '완료로 표시';

  @override
  String get deleteNotificationTooltip => '알림 삭제';

  @override
  String get notificationReminderTitle => '할 일 알림';

  @override
  String get notificationReminderBody => '잊지 마세요!';
}
