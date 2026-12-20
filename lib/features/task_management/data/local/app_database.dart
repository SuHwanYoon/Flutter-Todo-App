import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'app_database.g.dart';

/// 게스트 모드용 로컬 할 일 테이블입니다.
@DataClassName('LocalTaskRow')
class LocalTasks extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  TextColumn get priority => text()();
  DateTimeColumn get date => dateTime()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// 게스트 모드용 로컬 알림 테이블입니다.
@DataClassName('LocalNotificationRow')
class LocalNotifications extends Table {
  TextColumn get id => text()();
  TextColumn get taskId => text()();
  DateTimeColumn get notificationTime => dateTime()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  BoolColumn get isTriggered => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// 게스트 사용자의 할 일과 알림을 기기 내부 SQLite에 저장하는 Drift 데이터베이스입니다.
@DriftDatabase(tables: [LocalTasks, LocalNotifications])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'guest_todo_db');
  }
}

final Random _localIdRandom = Random();

/// 로컬 레코드용 충돌 가능성이 낮은 고유 문자열 ID를 생성합니다.
String generateLocalId() {
  final timestamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  final suffix =
      _localIdRandom.nextInt(1 << 32).toRadixString(36).padLeft(7, '0');
  return '$timestamp-$suffix';
}

/// 게스트 모드용 Drift 데이터베이스 싱글톤 Provider입니다.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
