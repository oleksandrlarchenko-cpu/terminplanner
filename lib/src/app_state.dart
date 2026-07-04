import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage { uk, de, en }

enum AppRole { user, manager }

enum ServiceCategory { hands, feet, lashes, other }

enum LogKind { created, updated, deleted, moved, reminder }

enum CalendarViewMode { day, threeDays, week }

String _newId([String prefix = 'id']) =>
    '$prefix-${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(9999)}';

DateTime _dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

String _two(int value) => value.toString().padLeft(2, '0');

String formatDate(DateTime value) => '${_two(value.day)}.${_two(value.month)}.${value.year}';

String formatTime(DateTime value) => '${_two(value.hour)}:${_two(value.minute)}';

String formatMoney(double value) => '${value.toStringAsFixed(2)} €';

T? _firstWhereOrNull<T>(Iterable<T> values, bool Function(T value) test) {
  for (final value in values) {
    if (test(value)) return value;
  }
  return null;
}

Color _blend(Color a, Color b, [double t = 0.5]) => Color.lerp(a, b, t) ?? a;

extension AppRoleLabel on AppRole {
  String get name => switch (this) {
        AppRole.user => 'user',
        AppRole.manager => 'manager',
      };

  static AppRole fromName(String value) =>
      value == AppRole.manager.name ? AppRole.manager : AppRole.user;
}

extension ServiceCategoryLabel on ServiceCategory {
  String get name => switch (this) {
        ServiceCategory.hands => 'hands',
        ServiceCategory.feet => 'feet',
        ServiceCategory.lashes => 'lashes',
        ServiceCategory.other => 'other',
      };

  static ServiceCategory fromName(String value) => switch (value) {
        'hands' => ServiceCategory.hands,
        'feet' => ServiceCategory.feet,
        'lashes' => ServiceCategory.lashes,
        _ => ServiceCategory.other,
      };
}

extension AppLanguageLabel on AppLanguage {
  String get name => switch (this) {
        AppLanguage.uk => 'uk',
        AppLanguage.de => 'de',
        AppLanguage.en => 'en',
      };

  static AppLanguage fromName(String value) => switch (value) {
        'uk' => AppLanguage.uk,
        'de' => AppLanguage.de,
        _ => AppLanguage.en,
      };
}

extension LogKindLabel on LogKind {
  String get name => switch (this) {
        LogKind.created => 'created',
        LogKind.updated => 'updated',
        LogKind.deleted => 'deleted',
        LogKind.moved => 'moved',
        LogKind.reminder => 'reminder',
      };

  static LogKind fromName(String value) => switch (value) {
        'created' => LogKind.created,
        'updated' => LogKind.updated,
        'deleted' => LogKind.deleted,
        'moved' => LogKind.moved,
      _ => LogKind.reminder,
      };
}

extension CalendarViewModeLabel on CalendarViewMode {
  String get name => switch (this) {
        CalendarViewMode.day => 'day',
        CalendarViewMode.threeDays => 'threeDays',
        CalendarViewMode.week => 'week',
      };

  static CalendarViewMode fromName(String value) => switch (value) {
        'day' => CalendarViewMode.day,
        'threeDays' => CalendarViewMode.threeDays,
        _ => CalendarViewMode.week,
      };
}

class PlannerUser {
  PlannerUser({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    required this.baseColor,
    required Map<ServiceCategory, Color> categoryColors,
  }) : categoryColors = Map<ServiceCategory, Color>.from(categoryColors);

  final String id;
  final String name;
  final String email;
  final String password;
  final AppRole role;
  final Color baseColor;
  final Map<ServiceCategory, Color> categoryColors;

  PlannerUser copyWith({
    String? name,
    String? email,
    String? password,
    AppRole? role,
    Color? baseColor,
    Map<ServiceCategory, Color>? categoryColors,
  }) {
    return PlannerUser(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      baseColor: baseColor ?? this.baseColor,
      categoryColors: categoryColors ?? this.categoryColors,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'password': password,
        'role': role.name,
        'baseColor': baseColor.toARGB32(),
        'categoryColors': categoryColors.map((key, value) => MapEntry(key.name, value.toARGB32())),
      };

  factory PlannerUser.fromJson(Map<String, dynamic> json) {
    final rawCategoryColors = (json['categoryColors'] as Map<String, dynamic>? ?? {});
    return PlannerUser(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
      role: AppRoleLabel.fromName(json['role'] as String? ?? 'user'),
      baseColor: Color(json['baseColor'] as int? ?? Colors.blue.toARGB32()),
      categoryColors: {
        for (final entry in rawCategoryColors.entries)
          ServiceCategoryLabel.fromName(entry.key): Color(entry.value as int),
      },
    );
  }
}

class ClientRecord {
  ClientRecord({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.email,
    required this.socialAddress,
    required this.comments,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final String socialAddress;
  final String comments;

  String get fullName => '$firstName $lastName'.trim();

  ClientRecord copyWith({
    String? firstName,
    String? lastName,
    String? phone,
    String? email,
    String? socialAddress,
    String? comments,
  }) {
    return ClientRecord(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      socialAddress: socialAddress ?? this.socialAddress,
      comments: comments ?? this.comments,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'phone': phone,
        'email': email,
        'socialAddress': socialAddress,
        'comments': comments,
      };

  factory ClientRecord.fromJson(Map<String, dynamic> json) {
    return ClientRecord(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String,
      socialAddress: json['socialAddress'] as String,
      comments: json['comments'] as String,
    );
  }
}

class ServiceRecord {
  ServiceRecord({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
  });

  final String id;
  final String name;
  final ServiceCategory category;
  final double price;

  ServiceRecord copyWith({
    String? name,
    ServiceCategory? category,
    double? price,
  }) {
    return ServiceRecord(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category.name,
        'price': price,
      };

  factory ServiceRecord.fromJson(Map<String, dynamic> json) {
    return ServiceRecord(
      id: json['id'] as String,
      name: json['name'] as String,
      category: ServiceCategoryLabel.fromName(json['category'] as String? ?? 'other'),
      price: (json['price'] as num).toDouble(),
    );
  }
}

class AppointmentRecord {
  AppointmentRecord({
    required this.id,
    required this.start,
    required this.end,
    required this.userId,
    required this.clientId,
    required this.serviceName,
    required this.category,
    required this.price,
    required this.comment,
    required this.serviceId,
    required this.reminderSent,
  });

  final String id;
  final DateTime start;
  final DateTime end;
  final String userId;
  final String clientId;
  final String serviceName;
  final ServiceCategory category;
  final double price;
  final String comment;
  final String? serviceId;
  final bool reminderSent;

  AppointmentRecord copyWith({
    DateTime? start,
    DateTime? end,
    String? userId,
    String? clientId,
    String? serviceName,
    ServiceCategory? category,
    double? price,
    String? comment,
    String? serviceId,
    bool? reminderSent,
  }) {
    return AppointmentRecord(
      id: id,
      start: start ?? this.start,
      end: end ?? this.end,
      userId: userId ?? this.userId,
      clientId: clientId ?? this.clientId,
      serviceName: serviceName ?? this.serviceName,
      category: category ?? this.category,
      price: price ?? this.price,
      comment: comment ?? this.comment,
      serviceId: serviceId ?? this.serviceId,
      reminderSent: reminderSent ?? this.reminderSent,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'userId': userId,
        'clientId': clientId,
        'serviceName': serviceName,
        'category': category.name,
        'price': price,
        'comment': comment,
        'serviceId': serviceId,
        'reminderSent': reminderSent,
      };

  factory AppointmentRecord.fromJson(Map<String, dynamic> json) {
    return AppointmentRecord(
      id: json['id'] as String,
      start: DateTime.parse(json['start'] as String),
      end: DateTime.parse(json['end'] as String),
      userId: json['userId'] as String,
      clientId: json['clientId'] as String,
      serviceName: json['serviceName'] as String,
      category: ServiceCategoryLabel.fromName(json['category'] as String? ?? 'other'),
      price: (json['price'] as num).toDouble(),
      comment: json['comment'] as String? ?? '',
      serviceId: json['serviceId'] as String?,
      reminderSent: json['reminderSent'] as bool? ?? false,
    );
  }
}

class ChangeLogEntry {
  ChangeLogEntry({
    required this.id,
    required this.timestamp,
    required this.kind,
    required this.message,
  });

  final String id;
  final DateTime timestamp;
  final LogKind kind;
  final String message;

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'kind': kind.name,
        'message': message,
      };

  factory ChangeLogEntry.fromJson(Map<String, dynamic> json) {
    return ChangeLogEntry(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      kind: LogKindLabel.fromName(json['kind'] as String? ?? 'reminder'),
      message: json['message'] as String? ?? '',
    );
  }
}

class AppointmentDraft {
  AppointmentDraft({
    required this.start,
    required this.end,
    required this.userId,
    required this.clientId,
    required this.serviceName,
    required this.category,
    required this.price,
    required this.comment,
    this.serviceId,
    this.id,
  });

  final String? id;
  final DateTime start;
  final DateTime end;
  final String userId;
  final String clientId;
  final String serviceName;
  final ServiceCategory category;
  final double price;
  final String comment;
  final String? serviceId;
}

class ClientDraft {
  ClientDraft({
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.email,
    required this.socialAddress,
    required this.comments,
    this.id,
  });

  final String? id;
  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final String socialAddress;
  final String comments;
}

class ServiceDraft {
  ServiceDraft({
    required this.name,
    required this.category,
    required this.price,
    this.id,
  });

  final String? id;
  final String name;
  final ServiceCategory category;
  final double price;
}

class UserDraft {
  UserDraft({
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    required this.baseColor,
    required this.categoryColors,
    this.id,
  });

  final String? id;
  final String name;
  final String email;
  final String password;
  final AppRole role;
  final Color baseColor;
  final Map<ServiceCategory, Color> categoryColors;
}

class PlannerStore extends ChangeNotifier {
  PlannerStore({this.enableReminderTimer = true});

  static const _prefsKey = 'terminplanner_state_v1';

  final List<PlannerUser> users = [];
  final List<ClientRecord> clients = [];
  final List<ServiceRecord> services = [];
  final List<AppointmentRecord> appointments = [];
  final List<ChangeLogEntry> logs = [];

  SharedPreferences? _prefs;
  Timer? _reminderTimer;
  final bool enableReminderTimer;

  bool isLoading = true;
  bool isSigningIn = false;
  AppLanguage language = AppLanguage.en;
  CalendarViewMode calendarViewMode = CalendarViewMode.week;
  DateTime selectedDate = _dateOnly(DateTime.now());
  String clientQuery = '';
  String? currentUserId;
  final Set<String> visibleUserIds = {};

  bool get isLoggedIn => currentUserId != null;
  PlannerUser? get currentUser =>
      currentUserId == null ? null : _firstWhereOrNull(users, (item) => item.id == currentUserId);

  bool get isManager => currentUser?.role == AppRole.manager;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_prefsKey);
    if (raw == null || raw.isEmpty) {
      _seed();
      await _save();
    } else {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      _restore(data);
    }

    final savedLanguage = _prefs!.getString('terminplanner_language');
    if (savedLanguage != null) {
      language = AppLanguageLabel.fromName(savedLanguage);
    }

    final savedViewMode = _prefs!.getString('terminplanner_calendar_view');
    if (savedViewMode != null) {
      calendarViewMode = CalendarViewModeLabel.fromName(savedViewMode);
    }

    final savedUserId = _prefs!.getString('terminplanner_session_user');
    if (savedUserId != null && userById(savedUserId) != null) {
      currentUserId = savedUserId;
    }

    final savedVisible = _prefs!.getStringList('terminplanner_visible_users');
    if (savedVisible != null && savedVisible.isNotEmpty) {
      visibleUserIds
        ..clear()
        ..addAll(savedVisible);
    } else {
      visibleUserIds
        ..clear()
        ..addAll(users.map((user) => user.id));
    }

    isLoading = false;
    if (enableReminderTimer) {
      _startReminderTimer();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _reminderTimer?.cancel();
    super.dispose();
  }

  Future<void> setLanguage(AppLanguage value) async {
    language = value;
    await _prefs?.setString('terminplanner_language', value.name);
    notifyListeners();
  }

  Future<void> setCalendarViewMode(CalendarViewMode value) async {
    calendarViewMode = value;
    await _prefs?.setString('terminplanner_calendar_view', value.name);
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    isSigningIn = true;
    notifyListeners();

    final user = _firstWhereOrNull(
      users,
      (item) => item.email.toLowerCase() == email.toLowerCase() && item.password == password,
    );
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (user == null) {
      isSigningIn = false;
      notifyListeners();
      return false;
    }

    currentUserId = user.id;
    visibleUserIds.add(user.id);
    await _prefs?.setString('terminplanner_session_user', user.id);
    await _save();
    isSigningIn = false;
    notifyListeners();
    return true;
  }

  Future<void> signOut() async {
    currentUserId = null;
    await _prefs?.remove('terminplanner_session_user');
    notifyListeners();
  }

  Future<void> toggleUserVisibility(String userId) async {
    if (visibleUserIds.contains(userId)) {
      visibleUserIds.remove(userId);
    } else {
      visibleUserIds.add(userId);
    }
    await _prefs?.setStringList('terminplanner_visible_users', visibleUserIds.toList());
    notifyListeners();
  }

  void setClientQuery(String value) {
    clientQuery = value;
    notifyListeners();
  }

  void setSelectedDate(DateTime value) {
    selectedDate = _dateOnly(value);
    notifyListeners();
  }

  void moveSelectedDay(int delta) {
    selectedDate = _dateOnly(selectedDate.add(Duration(days: delta)));
    notifyListeners();
  }

  void previousPeriod() {
    selectedDate = _dateOnly(selectedDate.subtract(Duration(days: _calendarSpanDays)));
    notifyListeners();
  }

  void nextPeriod() {
    selectedDate = _dateOnly(selectedDate.add(Duration(days: _calendarSpanDays)));
    notifyListeners();
  }

  void goToToday() {
    selectedDate = _dateOnly(DateTime.now());
    notifyListeners();
  }

  int get _calendarSpanDays => switch (calendarViewMode) {
        CalendarViewMode.day => 1,
        CalendarViewMode.threeDays => 3,
        CalendarViewMode.week => 7,
      };

  List<DateTime> get visibleDates {
    final start = calendarViewMode == CalendarViewMode.week
        ? _dateOnly(selectedDate).subtract(Duration(days: selectedDate.weekday - 1))
        : _dateOnly(selectedDate);
    return List<DateTime>.generate(_calendarSpanDays, (index) => start.add(Duration(days: index)));
  }

  List<PlannerUser> get sortedUsers {
    final list = List<PlannerUser>.of(users);
    list.sort((left, right) => left.name.toLowerCase().compareTo(right.name.toLowerCase()));
    return list;
  }

  List<ClientRecord> get filteredClients {
    final query = clientQuery.trim().toLowerCase();
    final list = List<ClientRecord>.of(clients);
    list.sort((left, right) => left.fullName.toLowerCase().compareTo(right.fullName.toLowerCase()));
    if (query.isEmpty) return list;
    return list.where((client) {
      return client.fullName.toLowerCase().contains(query) ||
          client.phone.toLowerCase().contains(query) ||
          client.email.toLowerCase().contains(query) ||
          client.socialAddress.toLowerCase().contains(query) ||
          client.comments.toLowerCase().contains(query);
    }).toList();
  }

  List<ServiceRecord> get sortedServices {
    final list = List<ServiceRecord>.of(services);
    list.sort((left, right) => left.name.toLowerCase().compareTo(right.name.toLowerCase()));
    return list;
  }

  List<AppointmentRecord> appointmentsForDay(DateTime day) {
    final target = _dateOnly(day);
    final query = clientQuery.trim().toLowerCase();
    final list = appointments.where((appointment) {
      final appointmentDay = _dateOnly(appointment.start);
      if (appointmentDay != target) return false;
      if (!visibleUserIds.contains(appointment.userId)) return false;
      if (query.isEmpty) return true;
      final client = clientById(appointment.clientId);
      final user = userById(appointment.userId);
      final service = serviceById(appointment.serviceId);
      return (client?.fullName.toLowerCase().contains(query) ?? false) ||
          (client?.phone.toLowerCase().contains(query) ?? false) ||
          (user?.name.toLowerCase().contains(query) ?? false) ||
          appointment.serviceName.toLowerCase().contains(query) ||
          (service?.name.toLowerCase().contains(query) ?? false);
    }).toList();
    list.sort((left, right) => left.start.compareTo(right.start));
    return list;
  }

  List<AppointmentRecord> appointmentsForRange(Iterable<DateTime> days) {
    final daySet = days.map(_dateOnly).toSet();
    final query = clientQuery.trim().toLowerCase();
    final list = appointments.where((appointment) {
      final appointmentDay = _dateOnly(appointment.start);
      if (!daySet.contains(appointmentDay)) return false;
      if (!visibleUserIds.contains(appointment.userId)) return false;
      if (query.isEmpty) return true;
      final client = clientById(appointment.clientId);
      final user = userById(appointment.userId);
      final service = serviceById(appointment.serviceId);
      return (client?.fullName.toLowerCase().contains(query) ?? false) ||
          (client?.phone.toLowerCase().contains(query) ?? false) ||
          (user?.name.toLowerCase().contains(query) ?? false) ||
          appointment.serviceName.toLowerCase().contains(query) ||
          (service?.name.toLowerCase().contains(query) ?? false);
    }).toList();
    list.sort((left, right) => left.start.compareTo(right.start));
    return list;
  }

  PlannerUser? userById(String id) => _firstWhereOrNull(users, (user) => user.id == id);
  ClientRecord? clientById(String id) => _firstWhereOrNull(clients, (client) => client.id == id);
  ServiceRecord? serviceById(String? id) =>
      id == null ? null : _firstWhereOrNull(services, (service) => service.id == id);
  AppointmentRecord? appointmentById(String id) =>
      _firstWhereOrNull(appointments, (appointment) => appointment.id == id);

  double weeklyRevenueForUser(String userId) {
    final now = DateTime.now();
    final weekStart = _dateOnly(now).subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 7));
    return _revenueForRange(userId, weekStart, weekEnd);
  }

  double monthlyRevenueForUser(String userId) {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month);
    final monthEnd = DateTime(now.year, now.month + 1);
    return _revenueForRange(userId, monthStart, monthEnd);
  }

  double _revenueForRange(String userId, DateTime start, DateTime end) {
    return appointments
        .where((appointment) =>
            appointment.userId == userId && !appointment.start.isBefore(start) && appointment.start.isBefore(end))
        .fold<double>(0, (total, appointment) => total + appointment.price);
  }

  Color appointmentColor(PlannerUser user, ServiceCategory category) {
    return _blend(user.baseColor, user.categoryColors[category] ?? _fallbackCategoryColor(category), 0.5);
  }

  Color _fallbackCategoryColor(ServiceCategory category) {
    return switch (category) {
      ServiceCategory.hands => const Color(0xFF4CAF50),
      ServiceCategory.feet => const Color(0xFFF44336),
      ServiceCategory.lashes => const Color(0xFF2196F3),
      ServiceCategory.other => const Color(0xFFFFC107),
    };
  }

  Future<void> upsertClient(ClientDraft draft) async {
    final index = clients.indexWhere((client) => client.id == draft.id);
    final record = ClientRecord(
      id: draft.id ?? _newId('client'),
      firstName: draft.firstName.trim(),
      lastName: draft.lastName.trim(),
      phone: draft.phone.trim(),
      email: draft.email.trim(),
      socialAddress: draft.socialAddress.trim(),
      comments: draft.comments.trim(),
    );
    if (index >= 0) {
      clients[index] = record;
      _log(LogKind.updated, 'Client updated: ${record.fullName}');
    } else {
      clients.insert(0, record);
      _log(LogKind.created, 'Client created: ${record.fullName}');
    }
    await _save();
    notifyListeners();
  }

  Future<void> deleteClient(String id) async {
    final removed = clientById(id);
    clients.removeWhere((client) => client.id == id);
    appointments.removeWhere((appointment) => appointment.clientId == id);
    if (removed != null) {
      _log(LogKind.deleted, 'Client deleted: ${removed.fullName}');
    }
    await _save();
    notifyListeners();
  }

  Future<void> upsertService(ServiceDraft draft) async {
    final index = services.indexWhere((service) => service.id == draft.id);
    final record = ServiceRecord(
      id: draft.id ?? _newId('service'),
      name: draft.name.trim(),
      category: draft.category,
      price: draft.price,
    );
    if (index >= 0) {
      services[index] = record;
      _log(LogKind.updated, 'Service updated: ${record.name}');
    } else {
      services.insert(0, record);
      _log(LogKind.created, 'Service created: ${record.name}');
    }
    await _save();
    notifyListeners();
  }

  Future<void> deleteService(String id) async {
    final removed = serviceById(id);
    services.removeWhere((service) => service.id == id);
    if (removed != null) {
      _log(LogKind.deleted, 'Service deleted: ${removed.name}');
    }
    await _save();
    notifyListeners();
  }

  Future<void> upsertUser(UserDraft draft) async {
    if (!isManager) return;
    final index = users.indexWhere((user) => user.id == draft.id);
    final record = PlannerUser(
      id: draft.id ?? _newId('user'),
      name: draft.name.trim(),
      email: draft.email.trim(),
      password: draft.password,
      role: draft.role,
      baseColor: draft.baseColor,
      categoryColors: draft.categoryColors,
    );
    if (index >= 0) {
      users[index] = record;
      _log(LogKind.updated, 'User updated: ${record.name}');
    } else {
      users.insert(0, record);
      visibleUserIds.add(record.id);
      _log(LogKind.created, 'User created: ${record.name}');
    }
    await _prefs?.setStringList('terminplanner_visible_users', visibleUserIds.toList());
    await _save();
    notifyListeners();
  }

  Future<void> deleteUser(String id) async {
    if (!isManager) return;
    final removed = userById(id);
    users.removeWhere((user) => user.id == id);
    visibleUserIds.remove(id);
    appointments.removeWhere((appointment) => appointment.userId == id);
    if (removed != null) {
      _log(LogKind.deleted, 'User deleted: ${removed.name}');
    }
    await _prefs?.setStringList('terminplanner_visible_users', visibleUserIds.toList());
    await _save();
    notifyListeners();
  }

  Future<void> upsertAppointment(AppointmentDraft draft) async {
    final index = appointments.indexWhere((appointment) => appointment.id == draft.id);
    final record = AppointmentRecord(
      id: draft.id ?? _newId('appointment'),
      start: draft.start,
      end: draft.end,
      userId: draft.userId,
      clientId: draft.clientId,
      serviceName: draft.serviceName.trim(),
      category: draft.category,
      price: draft.price,
      comment: draft.comment.trim(),
      serviceId: draft.serviceId,
      reminderSent: false,
    );
    if (index >= 0) {
      appointments[index] = record;
      _log(LogKind.updated, 'Appointment updated');
    } else {
      appointments.insert(0, record);
      _log(LogKind.created, 'Appointment created');
    }
    await _save();
    notifyListeners();
  }

  Future<void> deleteAppointment(String id) async {
    appointments.removeWhere((appointment) => appointment.id == id);
    _log(LogKind.deleted, 'Appointment deleted');
    await _save();
    notifyListeners();
  }

  Future<void> moveAppointment(String id, DateTime newDay) async {
    final index = appointments.indexWhere((appointment) => appointment.id == id);
    if (index < 0) return;
    final current = appointments[index];
    final movedStart = DateTime(newDay.year, newDay.month, newDay.day, current.start.hour, current.start.minute);
    await moveAppointmentTo(id, movedStart);
  }

  Future<void> moveAppointmentTo(String id, DateTime newStart) async {
    final index = appointments.indexWhere((appointment) => appointment.id == id);
    if (index < 0) return;
    final current = appointments[index];
    final duration = current.end.difference(current.start);
    final moved = current.copyWith(start: newStart, end: newStart.add(duration));
    appointments[index] = moved;
    _log(LogKind.moved, 'Appointment moved to ${formatDate(moved.start)} ${formatTime(moved.start)}');
    await _save();
    notifyListeners();
  }

  void _log(LogKind kind, String message) {
    logs.insert(
      0,
      ChangeLogEntry(
        id: _newId('log'),
        timestamp: DateTime.now(),
        kind: kind,
        message: message,
      ),
    );
    if (logs.length > 200) {
      logs.removeLast();
    }
  }

  void _seed() {
    users
      ..clear()
      ..addAll([
        PlannerUser(
          id: 'manager',
          name: 'Manager',
          email: 'admin@demo.com',
          password: 'admin123',
          role: AppRole.manager,
          baseColor: const Color(0xFF1E88E5),
          categoryColors: {
            ServiceCategory.hands: const Color(0xFF43A047),
            ServiceCategory.feet: const Color(0xFFE53935),
            ServiceCategory.lashes: const Color(0xFF8E24AA),
            ServiceCategory.other: const Color(0xFFFFB300),
          },
        ),
        PlannerUser(
          id: 'user_anna',
          name: 'Anna',
          email: 'anna@demo.com',
          password: '123456',
          role: AppRole.user,
          baseColor: const Color(0xFF6D4C41),
          categoryColors: {
            ServiceCategory.hands: const Color(0xFF2E7D32),
            ServiceCategory.feet: const Color(0xFFC62828),
            ServiceCategory.lashes: const Color(0xFF1565C0),
            ServiceCategory.other: const Color(0xFFF9A825),
          },
        ),
        PlannerUser(
          id: 'user_mila',
          name: 'Mila',
          email: 'mila@demo.com',
          password: '123456',
          role: AppRole.user,
          baseColor: const Color(0xFF5E35B1),
          categoryColors: {
            ServiceCategory.hands: const Color(0xFF00ACC1),
            ServiceCategory.feet: const Color(0xFFF4511E),
            ServiceCategory.lashes: const Color(0xFF7CB342),
            ServiceCategory.other: const Color(0xFFFB8C00),
          },
        ),
      ]);

    clients
      ..clear()
      ..addAll([
        ClientRecord(
          id: 'client_1',
          firstName: 'Sofia',
          lastName: 'Meyer',
          phone: '+491701112233',
          email: 'sofia@example.com',
          socialAddress: '@sofia.me',
          comments: 'Prefers morning slots.',
        ),
        ClientRecord(
          id: 'client_2',
          firstName: 'Olena',
          lastName: 'Koval',
          phone: '+380501234567',
          email: 'olena@example.com',
          socialAddress: '@olena.k',
          comments: 'Sensitive skin.',
        ),
      ]);

    services
      ..clear()
      ..addAll([
        ServiceRecord(id: 'srv_1', name: 'Classic manicure', category: ServiceCategory.hands, price: 25),
        ServiceRecord(id: 'srv_2', name: 'Pedicure', category: ServiceCategory.feet, price: 35),
        ServiceRecord(id: 'srv_3', name: 'Lash lift', category: ServiceCategory.lashes, price: 45),
        ServiceRecord(id: 'srv_4', name: 'Consultation', category: ServiceCategory.other, price: 15),
      ]);

    final now = DateTime.now();
    appointments
      ..clear()
      ..addAll([
        AppointmentRecord(
          id: 'app_1',
          start: DateTime(now.year, now.month, now.day, 9, 30),
          end: DateTime(now.year, now.month, now.day, 10, 30),
          userId: 'user_anna',
          clientId: 'client_1',
          serviceName: 'Classic manicure',
          category: ServiceCategory.hands,
          price: 25,
          comment: 'Bring color palette.',
          serviceId: 'srv_1',
          reminderSent: false,
        ),
        AppointmentRecord(
          id: 'app_2',
          start: DateTime(now.year, now.month, now.day, 12, 0),
          end: DateTime(now.year, now.month, now.day, 13, 0),
          userId: 'user_mila',
          clientId: 'client_2',
          serviceName: 'Pedicure',
          category: ServiceCategory.feet,
          price: 35,
          comment: 'Sensitive treatment.',
          serviceId: 'srv_2',
          reminderSent: false,
        ),
      ]);

    logs
      ..clear()
      ..addAll([
        ChangeLogEntry(
          id: 'log_1',
          timestamp: DateTime.now().subtract(const Duration(hours: 6)),
          kind: LogKind.created,
          message: 'Demo project initialized',
        ),
      ]);

    visibleUserIds
      ..clear()
      ..addAll(users.map((user) => user.id));
  }

  void _restore(Map<String, dynamic> data) {
    users
      ..clear()
      ..addAll(
        ((data['users'] as List<dynamic>? ?? const [])).map(
          (item) => PlannerUser.fromJson(item as Map<String, dynamic>),
        ),
      );
    clients
      ..clear()
      ..addAll(
        ((data['clients'] as List<dynamic>? ?? const [])).map(
          (item) => ClientRecord.fromJson(item as Map<String, dynamic>),
        ),
      );
    services
      ..clear()
      ..addAll(
        ((data['services'] as List<dynamic>? ?? const [])).map(
          (item) => ServiceRecord.fromJson(item as Map<String, dynamic>),
        ),
      );
    appointments
      ..clear()
      ..addAll(
        ((data['appointments'] as List<dynamic>? ?? const [])).map(
          (item) => AppointmentRecord.fromJson(item as Map<String, dynamic>),
        ),
      );
    logs
      ..clear()
      ..addAll(
        ((data['logs'] as List<dynamic>? ?? const [])).map(
          (item) => ChangeLogEntry.fromJson(item as Map<String, dynamic>),
        ),
      );

    final selectedDateString = data['selectedDate'] as String?;
    if (selectedDateString != null) {
      selectedDate = _dateOnly(DateTime.parse(selectedDateString));
    }
    final viewModeString = data['calendarViewMode'] as String?;
    if (viewModeString != null) {
      calendarViewMode = CalendarViewModeLabel.fromName(viewModeString);
    }
    final visibleUsers = data['visibleUserIds'] as List<dynamic>? ?? const [];
    visibleUserIds
      ..clear()
      ..addAll(visibleUsers.cast<String>());
  }

  Map<String, dynamic> _toJson() => {
        'users': users.map((item) => item.toJson()).toList(),
        'clients': clients.map((item) => item.toJson()).toList(),
        'services': services.map((item) => item.toJson()).toList(),
        'appointments': appointments.map((item) => item.toJson()).toList(),
        'logs': logs.map((item) => item.toJson()).toList(),
        'selectedDate': selectedDate.toIso8601String(),
        'calendarViewMode': calendarViewMode.name,
        'visibleUserIds': visibleUserIds.toList(),
      };

  Future<void> _save() async {
    if (_prefs == null) return;
    await _prefs!.setString(_prefsKey, jsonEncode(_toJson()));
  }

  void _startReminderTimer() {
    _reminderTimer?.cancel();
    _reminderTimer = Timer.periodic(const Duration(minutes: 1), (_) => _checkReminders());
    _checkReminders();
  }

  Future<void> _checkReminders() async {
    if (_prefs == null) return;
    final now = DateTime.now();
    var changed = false;
    for (var index = 0; index < appointments.length; index++) {
      final appointment = appointments[index];
      final client = clientById(appointment.clientId);
      if (appointment.reminderSent || client?.phone.trim().isEmpty == true) continue;
      final reminderAt = appointment.start.subtract(const Duration(hours: 24));
      final isDue = now.isAfter(reminderAt) || now.isAtSameMomentAs(reminderAt);
      final isTooLate = now.isAfter(appointment.start);
      if (isDue && !isTooLate) {
        appointments[index] = appointment.copyWith(reminderSent: true);
        _log(LogKind.reminder, 'Reminder sent for ${client?.fullName ?? 'client'}');
        changed = true;
      }
    }
    if (changed) {
      await _save();
      notifyListeners();
    }
  }
}
