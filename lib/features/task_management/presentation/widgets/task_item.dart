import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_todo_app/core/l10n/l10n_extensions.dart';
import 'package:flutter_todo_app/core/theme/app_styles.dart';
import 'package:flutter_todo_app/core/theme/priority_colors.dart';
import 'package:flutter_todo_app/core/utils/size_config.dart';
import 'package:flutter_todo_app/features/authentication/application/guest_session_provider.dart';
import 'package:flutter_todo_app/features/task_management/application/task_providers.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task_notification.dart';
import 'package:flutter_todo_app/features/task_management/presentation/controllers/task_controller.dart';
import 'package:flutter_todo_app/features/task_management/presentation/screens/main_screen.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;
import 'package:intl/intl.dart';

// intl 패키지를 사용하여 날짜 형식을 지정합니다.
// 포맷팅을 할 함수를 정의 합니다.
String formatDate(DateTime date) {
  final DateFormat formatter = DateFormat('yyyy-MM-dd');
  return formatter.format(date);
}

// 알림 날짜/시간 포맷팅 함수
String formatNotificationDateTime(DateTime date) {
  final DateFormat formatter = DateFormat('MM-dd HH:mm');
  return formatter.format(date);
}

// TaskItem 위젯은 개별 작업 항목을 표시하는 데 사용됩니다.
// ConsumerStatefulWidget는 상태를 관리하고, 상태가 변경될 때 UI를 업데이트하는 데 사용됩니다.
// ConsumerStatefulWidget를 extends함으로서 Riverpod의 상태 관리 기능을 활용할 수 있습니다.
class TaskItem extends ConsumerStatefulWidget {
  const TaskItem(this.task, {super.key});
  // build 메서드에서 사용할 task 객체를 final 필드로 선언합니다.
  // 이 필드는 생성자에서 초기화되며, 변경할 수 없습니다.
  final Task task;

  // createState 메서드는 이 위젯의 상태를 관리하는 State 객체를 생성합니다.
  // State 클래스 안에는 get widget => widget;이 정의되어 있어
  // widget 필드를 통해 TaskItem 위젯에 접근할 수 있습니다.
  // _TaskItemState 클래스는 TaskItem 위젯의 상태를 관리합니다.
  // 이 클래스는 ConsumerState를 상속하여 Riverpod의 상태 관리 기능을 사용할 수 있습니다.
  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _TaskItemState();
}

class _TaskItemState extends ConsumerState<TaskItem> {
  // 삭제액션에 들어갈 함수를 정의
  // 이함수는 widget.task.id를 사용하여 특정 작업을 삭제합니다.
  // 삭제 전에 사용자에게 확인을 요청하는 다이얼로그를 표시합니다.
  void _deleteTask(String taskId) {
    final l10n = context.l10n;
    final userId = ref.read(activeUserIdProvider);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteTaskTitle),
        icon: const Icon(Icons.warning, color: Colors.red),
        content: Text(l10n.deleteTaskConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              if (userId == null) {
                navigator.pop();
                return;
              }
              await ref
                  .read(taskControllerProvider.notifier)
                  .deleteTask(userId: userId, taskId: taskId);
              mainScreenKey.currentState?.showSnackBar(
                l10n.taskDeletedSuccess,
                backgroundColor: Colors.red,
              );
              navigator.pop();
            },
            child: Text(
              l10n.commonDelete,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  // 수정액션에 들어갈 함수를 정의
  void _updateTask() {
    final l10n = context.l10n;
    TextEditingController titleController = TextEditingController(
      text: widget.task.title,
    );
    TextEditingController descriptionController = TextEditingController(
      text: widget.task.description,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.updateTaskTitle),
        icon: const Icon(Icons.edit, color: Colors.blue),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(labelText: l10n.titleLabel),
            ),
            TextField(
              controller: descriptionController,
              decoration: InputDecoration(labelText: l10n.descriptionLabel),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              final userId = ref.read(activeUserIdProvider);
              if (userId == null) {
                navigator.pop();
                return;
              }

              final updatedTask = Task(
                id: widget.task.id,
                title: titleController.text,
                description: descriptionController.text,
                date: DateTime.now(),
                priority: widget.task.priority,
                isCompleted: widget.task.isCompleted,
              );

              await ref
                  .read(taskControllerProvider.notifier)
                  .updateTask(
                    userId: userId,
                    taskId: widget.task.id,
                    task: updatedTask,
                  );
              mainScreenKey.currentState?.showSnackBar(
                l10n.taskUpdatedSuccess,
                backgroundColor: Colors.blue,
              );
              navigator.pop();
            },
            child: Text(
              l10n.commonUpdate,
              style: const TextStyle(color: Colors.blue),
            ),
          ),
        ],
      ),
    );
  }

  // 알림 옵션 다이얼로그 표시
  void _showNotificationOptionsDialog(TaskNotification notification) {
    final l10n = context.l10n;
    final currentLocale =
        Localizations.maybeLocaleOf(context) ?? const Locale('en');
    final userId = ref.read(activeUserIdProvider);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.notificationDialogTitle),
        icon: const Icon(Icons.notifications, color: Colors.orange),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.blue),
              title: Text(l10n.editTime),
              subtitle: Text(
                formatNotificationDateTime(notification.notificationTime),
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
              onTap: () {
                Navigator.of(dialogContext).pop();
                picker.DatePicker.showDateTimePicker(
                  context,
                  showTitleActions: true,
                  minTime: DateTime.now(),
                  maxTime: DateTime.now().add(const Duration(days: 365)),
                  currentTime: notification.notificationTime,
                  locale: datePickerLocaleFor(currentLocale),
                  onConfirm: (newTime) async {
                    if (userId == null) return;

                    await ref
                        .read(taskControllerProvider.notifier)
                        .updateTaskReminder(
                          userId: userId,
                          notification: notification,
                          taskTitle: widget.task.title,
                          newTime: newTime,
                          reminderBody: l10n.notificationReminderBody,
                        );
                  },
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: Text(l10n.removeNotification),
              onTap: () async {
                Navigator.of(dialogContext).pop();

                if (userId == null) return;

                await ref
                    .read(taskControllerProvider.notifier)
                    .deleteNotification(
                      userId: userId,
                      notification: notification,
                    );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonCancel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);

    // Get userId and notification for this task
    final userId = ref.watch(activeUserIdProvider) ?? '';
    final notificationAsync = ref.watch(
      taskNotificationProvider(userId: userId, taskId: widget.task.id),
    );

    // 다크 모드 여부 확인
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0),
        color: isDarkMode
            ? colorScheme.surfaceContainerHighest
            : Colors.grey[300],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start, // Column 자식들을 왼쪽 정렬합니다.
              children: [
                Text(
                  widget.task.title,
                  style: Appstyles.headingTextStyle.copyWith(
                    fontSize: 18,
                    color: colorScheme.onSurface,
                  ),
                ),
                SizedBox(height: SizeConfig.getProportionateHeight(8)),
                Text(
                  widget.task.description,
                  style: Appstyles.normalTextStyle.copyWith(
                    fontSize: 14,
                    color: colorScheme.onSurface,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: SizeConfig.getProportionateHeight(10)),
                // 우선순위 및 알림 표시
                Row(
                  children: [
                    // priority 표시 박스
                    Flexible(
                      // Flexible로 감싸서 공간을 유연하게 할당
                      flex: 1,
                      child: Container(
                        alignment: Alignment.center,
                        height: SizeConfig.getProportionateHeight(40),
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: PriorityColors.getColor(widget.task.priority),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            localizedPriorityLabel(
                              context.l10n,
                              widget.task.priority,
                            ),
                            style: Appstyles.normalTextStyle.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.0),
                    // 알림 시간 표시 (알림이 있는 경우에만)
                    notificationAsync.when(
                      data: (notification) {
                        if (notification == null) {
                          return const SizedBox.shrink();
                        }
                        return Flexible(
                          flex: 2,
                          child: InkWell(
                            onTap: () {
                              _showNotificationOptionsDialog(notification);
                            },
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              alignment: Alignment.center,
                              height: SizeConfig.getProportionateHeight(40),
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: Colors.orange,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.notifications_active,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 4.0),
                                  Flexible(
                                    child: Text(
                                      formatNotificationDateTime(
                                        notification.notificationTime,
                                      ),
                                      style: Appstyles.normalTextStyle.copyWith(
                                        color: Colors.white,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                  ],
                ),
                SizedBox(height: SizeConfig.getProportionateHeight(8)),
                // 작성 날짜 표시
                Row(
                  children: [
                    Icon(
                      Icons.history,
                      size: 14,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    SizedBox(width: SizeConfig.getProportionateWidth(5)),
                    Flexible(
                      child: Text(
                        formatDate(widget.task.date),
                        style: Appstyles.normalTextStyle.copyWith(
                          fontSize: 12,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // 오른쪽 액션 영역: 고정 너비를 주어 왼쪽 레이아웃이 영향을 덜 받게 함
          SizedBox(
            width: SizeConfig.getProportionateWidth(100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // 체크박스 (상태 연동은 추후 구현)
                Transform.scale(
                  scale: 1.5,
                  child: Checkbox(
                    value: widget.task.isCompleted,
                    activeColor: colorScheme.primary,
                    checkColor: colorScheme.onPrimary,
                    side: BorderSide(
                      color: colorScheme.onSurfaceVariant,
                      width: 2,
                    ),
                    onChanged: (bool? value) async {
                      // 체크박스 상태 변경 액션
                      if (value == null) {
                        return;
                      } else {
                        final userId = ref.read(activeUserIdProvider);
                        await ref
                            .read(taskControllerProvider.notifier)
                            .toggleTaskCompletion(
                              userId: userId,
                              taskId: widget.task.id,
                              isCompleted: value,
                            );
                      }
                    },
                  ),
                ),
                SizedBox(height: SizeConfig.getProportionateHeight(4)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.edit,
                        size: 30,
                        color: colorScheme.primary,
                      ),
                      onPressed: () {
                        _updateTask();
                      },
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.delete,
                        size: 30,
                        color: colorScheme.error,
                      ),
                      onPressed: () {
                        _deleteTask(widget.task.id);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
