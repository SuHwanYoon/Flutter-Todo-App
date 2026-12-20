import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_todo_app/core/l10n/l10n_extensions.dart';
import 'package:flutter_todo_app/core/theme/app_styles.dart';

// 검증 메시지들을 중앙에서 관리
class ValidationMessages {
  static const String requiredField = 'Please fill in all fields';
  static const String invalidEmail = 'Please enter a valid email address';
  static const String weakPassword = 'Password must be at least 6 characters';

  // 성공 메시지들
  static const String taskDeleted = 'Task deleted successfully.';
  static const String taskUpdated = 'Task updated successfully.';
  static const String taskAdded = 'Task added successfully.';
}

// 기존클래스에 추가할 확장
// 이 확장은 AsyncValue타입에 한해서 적용한다
// riverpod로 AsyncValue를 참조하면 이 확장의 메서드를 사용할 수 있다.
extension AsyncValueUi on AsyncValue {
  // BuildContext를 매개변수로 받는 메서드
  void showAlertDialogOnError(BuildContext context) {
    // 로딩중이 아니고 에러가 발생했을 경우
    if (!isLoading && hasError) {
      // _errorMessage 메서드를 통해 에러 메시지를 가져온다.
      final message = _errorMessage(error);
      // 다이얼로그를 보여준다.
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          // 에러 아이콘
          icon: const Icon(Icons.error, color: Colors.red, size: 40),
          // 에러 메시지를 보여주는 타이틀
          title: Text(message, style: Appstyles.normalTextStyle),
          // 다이얼로그 액션
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(context.l10n.commonClose, style: Appstyles.normalTextStyle),
                ),
              ],
            ),
          ],
        ),
      );
    }
  }
}

String _errorMessage(Object? error) {
  return error?.toString() ?? 'Unknown error';
}
