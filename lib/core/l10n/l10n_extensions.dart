import 'package:flutter/widgets.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;
import 'package:flutter_todo_app/core/l10n/app_localizations.dart';

/// 위젯 트리에서 [AppLocalizations]에 간결하게 접근하기 위한 확장입니다.
extension BuildContextL10n on BuildContext {
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('en'));
}

/// DB 저장값(`Low`, `Medium`, `High`)을 현재 언어의 화면 표시 문자열로 변환합니다.
String localizedPriorityLabel(AppLocalizations l10n, String priority) {
  switch (priority.toLowerCase()) {
    case 'high':
      return l10n.priorityHigh;
    case 'medium':
      return l10n.priorityMedium;
    case 'low':
      return l10n.priorityLow;
    default:
      return priority;
  }
}

/// 현재 [Locale]에 맞는 `flutter_datetime_picker_plus` 로케일을 반환합니다.
picker.LocaleType datePickerLocaleFor(Locale locale) {
  switch (locale.languageCode) {
    case 'ko':
      return picker.LocaleType.ko;
    case 'ja':
      return picker.LocaleType.jp;
    default:
      return picker.LocaleType.en;
  }
}
