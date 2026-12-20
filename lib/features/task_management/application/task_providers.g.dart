// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$localNotificationSchedulerHash() =>
    r'fb522210a4fa7568e54cc46d62f3280b089eb3e8';

/// 로컬 알림 스케줄러 구현체를 제공하는 Provider입니다.
///
/// Copied from [localNotificationScheduler].
@ProviderFor(localNotificationScheduler)
final localNotificationSchedulerProvider =
    Provider<LocalNotificationScheduler>.internal(
      localNotificationScheduler,
      name: r'localNotificationSchedulerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$localNotificationSchedulerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef LocalNotificationSchedulerRef = ProviderRef<LocalNotificationScheduler>;
String _$taskRepositoryHash() => r'c777f746f067815fa695713873ab364b44c29621';

/// 현재 세션(게스트 vs 로그인)에 맞는 [TaskRepository]를 제공합니다.
///
/// Copied from [taskRepository].
@ProviderFor(taskRepository)
final taskRepositoryProvider = Provider<TaskRepository>.internal(
  taskRepository,
  name: r'taskRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$taskRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TaskRepositoryRef = ProviderRef<TaskRepository>;
String _$taskNotificationRepositoryHash() =>
    r'e9d487521bf024ffbfb54e00056283afb01d6ac8';

/// 현재 세션(게스트 vs 로그인)에 맞는 [TaskNotificationRepository]를 제공합니다.
///
/// Copied from [taskNotificationRepository].
@ProviderFor(taskNotificationRepository)
final taskNotificationRepositoryProvider =
    Provider<TaskNotificationRepository>.internal(
      taskNotificationRepository,
      name: r'taskNotificationRepositoryProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$taskNotificationRepositoryHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TaskNotificationRepositoryRef = ProviderRef<TaskNotificationRepository>;
String _$loadTasksHash() => r'c63f0391612bd47b0b78183499700c09d3178e01';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [loadTasks].
@ProviderFor(loadTasks)
const loadTasksProvider = LoadTasksFamily();

/// See also [loadTasks].
class LoadTasksFamily extends Family<AsyncValue<List<Task>>> {
  /// See also [loadTasks].
  const LoadTasksFamily();

  /// See also [loadTasks].
  LoadTasksProvider call(String userId) {
    return LoadTasksProvider(userId);
  }

  @override
  LoadTasksProvider getProviderOverride(covariant LoadTasksProvider provider) {
    return call(provider.userId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'loadTasksProvider';
}

/// See also [loadTasks].
class LoadTasksProvider extends AutoDisposeStreamProvider<List<Task>> {
  /// See also [loadTasks].
  LoadTasksProvider(String userId)
    : this._internal(
        (ref) => loadTasks(ref as LoadTasksRef, userId),
        from: loadTasksProvider,
        name: r'loadTasksProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$loadTasksHash,
        dependencies: LoadTasksFamily._dependencies,
        allTransitiveDependencies: LoadTasksFamily._allTransitiveDependencies,
        userId: userId,
      );

  LoadTasksProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.userId,
  }) : super.internal();

  final String userId;

  @override
  Override overrideWith(
    Stream<List<Task>> Function(LoadTasksRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: LoadTasksProvider._internal(
        (ref) => create(ref as LoadTasksRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        userId: userId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<Task>> createElement() {
    return _LoadTasksProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is LoadTasksProvider && other.userId == userId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, userId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin LoadTasksRef on AutoDisposeStreamProviderRef<List<Task>> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _LoadTasksProviderElement
    extends AutoDisposeStreamProviderElement<List<Task>>
    with LoadTasksRef {
  _LoadTasksProviderElement(super.provider);

  @override
  String get userId => (origin as LoadTasksProvider).userId;
}

String _$loadCompletedTasksHash() =>
    r'5324d467dcb134f122ba3398c28a5bb6e261b5f0';

/// See also [loadCompletedTasks].
@ProviderFor(loadCompletedTasks)
const loadCompletedTasksProvider = LoadCompletedTasksFamily();

/// See also [loadCompletedTasks].
class LoadCompletedTasksFamily extends Family<AsyncValue<List<Task>>> {
  /// See also [loadCompletedTasks].
  const LoadCompletedTasksFamily();

  /// See also [loadCompletedTasks].
  LoadCompletedTasksProvider call(String userId) {
    return LoadCompletedTasksProvider(userId);
  }

  @override
  LoadCompletedTasksProvider getProviderOverride(
    covariant LoadCompletedTasksProvider provider,
  ) {
    return call(provider.userId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'loadCompletedTasksProvider';
}

/// See also [loadCompletedTasks].
class LoadCompletedTasksProvider extends AutoDisposeStreamProvider<List<Task>> {
  /// See also [loadCompletedTasks].
  LoadCompletedTasksProvider(String userId)
    : this._internal(
        (ref) => loadCompletedTasks(ref as LoadCompletedTasksRef, userId),
        from: loadCompletedTasksProvider,
        name: r'loadCompletedTasksProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$loadCompletedTasksHash,
        dependencies: LoadCompletedTasksFamily._dependencies,
        allTransitiveDependencies:
            LoadCompletedTasksFamily._allTransitiveDependencies,
        userId: userId,
      );

  LoadCompletedTasksProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.userId,
  }) : super.internal();

  final String userId;

  @override
  Override overrideWith(
    Stream<List<Task>> Function(LoadCompletedTasksRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: LoadCompletedTasksProvider._internal(
        (ref) => create(ref as LoadCompletedTasksRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        userId: userId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<Task>> createElement() {
    return _LoadCompletedTasksProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is LoadCompletedTasksProvider && other.userId == userId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, userId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin LoadCompletedTasksRef on AutoDisposeStreamProviderRef<List<Task>> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _LoadCompletedTasksProviderElement
    extends AutoDisposeStreamProviderElement<List<Task>>
    with LoadCompletedTasksRef {
  _LoadCompletedTasksProviderElement(super.provider);

  @override
  String get userId => (origin as LoadCompletedTasksProvider).userId;
}

String _$loadIncompleteTasksHash() =>
    r'f9c33fef9a6f7be1140fbb690ade4f59dcdcc9c5';

/// See also [loadIncompleteTasks].
@ProviderFor(loadIncompleteTasks)
const loadIncompleteTasksProvider = LoadIncompleteTasksFamily();

/// See also [loadIncompleteTasks].
class LoadIncompleteTasksFamily extends Family<AsyncValue<List<Task>>> {
  /// See also [loadIncompleteTasks].
  const LoadIncompleteTasksFamily();

  /// See also [loadIncompleteTasks].
  LoadIncompleteTasksProvider call(String userId) {
    return LoadIncompleteTasksProvider(userId);
  }

  @override
  LoadIncompleteTasksProvider getProviderOverride(
    covariant LoadIncompleteTasksProvider provider,
  ) {
    return call(provider.userId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'loadIncompleteTasksProvider';
}

/// See also [loadIncompleteTasks].
class LoadIncompleteTasksProvider
    extends AutoDisposeStreamProvider<List<Task>> {
  /// See also [loadIncompleteTasks].
  LoadIncompleteTasksProvider(String userId)
    : this._internal(
        (ref) => loadIncompleteTasks(ref as LoadIncompleteTasksRef, userId),
        from: loadIncompleteTasksProvider,
        name: r'loadIncompleteTasksProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$loadIncompleteTasksHash,
        dependencies: LoadIncompleteTasksFamily._dependencies,
        allTransitiveDependencies:
            LoadIncompleteTasksFamily._allTransitiveDependencies,
        userId: userId,
      );

  LoadIncompleteTasksProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.userId,
  }) : super.internal();

  final String userId;

  @override
  Override overrideWith(
    Stream<List<Task>> Function(LoadIncompleteTasksRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: LoadIncompleteTasksProvider._internal(
        (ref) => create(ref as LoadIncompleteTasksRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        userId: userId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<Task>> createElement() {
    return _LoadIncompleteTasksProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is LoadIncompleteTasksProvider && other.userId == userId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, userId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin LoadIncompleteTasksRef on AutoDisposeStreamProviderRef<List<Task>> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _LoadIncompleteTasksProviderElement
    extends AutoDisposeStreamProviderElement<List<Task>>
    with LoadIncompleteTasksRef {
  _LoadIncompleteTasksProviderElement(super.provider);

  @override
  String get userId => (origin as LoadIncompleteTasksProvider).userId;
}

String _$taskNotificationHash() => r'7f2d31eb7617e2d2be26baf32e354ca752003dab';

/// See also [taskNotification].
@ProviderFor(taskNotification)
const taskNotificationProvider = TaskNotificationFamily();

/// See also [taskNotification].
class TaskNotificationFamily extends Family<AsyncValue<TaskNotification?>> {
  /// See also [taskNotification].
  const TaskNotificationFamily();

  /// See also [taskNotification].
  TaskNotificationProvider call({
    required String userId,
    required String taskId,
  }) {
    return TaskNotificationProvider(userId: userId, taskId: taskId);
  }

  @override
  TaskNotificationProvider getProviderOverride(
    covariant TaskNotificationProvider provider,
  ) {
    return call(userId: provider.userId, taskId: provider.taskId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'taskNotificationProvider';
}

/// See also [taskNotification].
class TaskNotificationProvider
    extends AutoDisposeStreamProvider<TaskNotification?> {
  /// See also [taskNotification].
  TaskNotificationProvider({required String userId, required String taskId})
    : this._internal(
        (ref) => taskNotification(
          ref as TaskNotificationRef,
          userId: userId,
          taskId: taskId,
        ),
        from: taskNotificationProvider,
        name: r'taskNotificationProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$taskNotificationHash,
        dependencies: TaskNotificationFamily._dependencies,
        allTransitiveDependencies:
            TaskNotificationFamily._allTransitiveDependencies,
        userId: userId,
        taskId: taskId,
      );

  TaskNotificationProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.userId,
    required this.taskId,
  }) : super.internal();

  final String userId;
  final String taskId;

  @override
  Override overrideWith(
    Stream<TaskNotification?> Function(TaskNotificationRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TaskNotificationProvider._internal(
        (ref) => create(ref as TaskNotificationRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        userId: userId,
        taskId: taskId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<TaskNotification?> createElement() {
    return _TaskNotificationProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TaskNotificationProvider &&
        other.userId == userId &&
        other.taskId == taskId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, userId.hashCode);
    hash = _SystemHash.combine(hash, taskId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin TaskNotificationRef on AutoDisposeStreamProviderRef<TaskNotification?> {
  /// The parameter `userId` of this provider.
  String get userId;

  /// The parameter `taskId` of this provider.
  String get taskId;
}

class _TaskNotificationProviderElement
    extends AutoDisposeStreamProviderElement<TaskNotification?>
    with TaskNotificationRef {
  _TaskNotificationProviderElement(super.provider);

  @override
  String get userId => (origin as TaskNotificationProvider).userId;
  @override
  String get taskId => (origin as TaskNotificationProvider).taskId;
}

String _$loadNotificationsHash() => r'1be15e0f935ab814749fc37236d6a0f048cb8c2d';

/// See also [loadNotifications].
@ProviderFor(loadNotifications)
const loadNotificationsProvider = LoadNotificationsFamily();

/// See also [loadNotifications].
class LoadNotificationsFamily
    extends Family<AsyncValue<List<TaskNotification>>> {
  /// See also [loadNotifications].
  const LoadNotificationsFamily();

  /// See also [loadNotifications].
  LoadNotificationsProvider call(String userId) {
    return LoadNotificationsProvider(userId);
  }

  @override
  LoadNotificationsProvider getProviderOverride(
    covariant LoadNotificationsProvider provider,
  ) {
    return call(provider.userId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'loadNotificationsProvider';
}

/// See also [loadNotifications].
class LoadNotificationsProvider
    extends AutoDisposeStreamProvider<List<TaskNotification>> {
  /// See also [loadNotifications].
  LoadNotificationsProvider(String userId)
    : this._internal(
        (ref) => loadNotifications(ref as LoadNotificationsRef, userId),
        from: loadNotificationsProvider,
        name: r'loadNotificationsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$loadNotificationsHash,
        dependencies: LoadNotificationsFamily._dependencies,
        allTransitiveDependencies:
            LoadNotificationsFamily._allTransitiveDependencies,
        userId: userId,
      );

  LoadNotificationsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.userId,
  }) : super.internal();

  final String userId;

  @override
  Override overrideWith(
    Stream<List<TaskNotification>> Function(LoadNotificationsRef provider)
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: LoadNotificationsProvider._internal(
        (ref) => create(ref as LoadNotificationsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        userId: userId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<TaskNotification>> createElement() {
    return _LoadNotificationsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is LoadNotificationsProvider && other.userId == userId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, userId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin LoadNotificationsRef
    on AutoDisposeStreamProviderRef<List<TaskNotification>> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _LoadNotificationsProviderElement
    extends AutoDisposeStreamProviderElement<List<TaskNotification>>
    with LoadNotificationsRef {
  _LoadNotificationsProviderElement(super.provider);

  @override
  String get userId => (origin as LoadNotificationsProvider).userId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
