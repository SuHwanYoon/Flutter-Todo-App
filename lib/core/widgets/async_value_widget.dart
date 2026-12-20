import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_todo_app/core/l10n/l10n_extensions.dart';

// AsyncValueWidget는 비동기 상태(loading, error, data)를 처리하는 위젯입니다.
class AsyncValueWidget<T> extends StatelessWidget {
  const AsyncValueWidget({super.key, required this.value, required this.data});

  final AsyncValue<T> value;
  final Widget Function(T data) data;

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Builder(
        builder: (context) => Center(
          child: Text(context.l10n.commonError(error.toString())),
        ),
      ),
      data: data,
    );
  }
}
