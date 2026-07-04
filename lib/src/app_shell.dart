import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;

import 'app_localizations.dart';
import 'app_state.dart';

String _two(int value) => value.toString().padLeft(2, '0');

DateTime _dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

class PlannerScope extends InheritedNotifier<PlannerStore> {
  const PlannerScope({
    super.key,
    required PlannerStore store,
    required super.child,
  }) : super(notifier: store);

  static PlannerStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PlannerScope>();
    assert(scope != null, 'PlannerScope not found in widget tree');
    return scope!.notifier!;
  }
}

class PlannerApp extends StatelessWidget {
  const PlannerApp({super.key, required this.store});

  final PlannerStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return PlannerScope(
          store: store,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: AppText.t(store.language, 'appTitle'),
            theme: _theme(),
            home: store.isLoggedIn ? const PlannerShell() : const LoginPage(),
          ),
        );
      },
    );
  }

  ThemeData _theme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF2F80ED),
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF5F7FB),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Color(0xFF101828),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        filled: true,
        fillColor: Colors.white,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFDCEBFF),
      ),
    );
  }
}

class PlannerShell extends StatefulWidget {
  const PlannerShell({super.key});

  @override
  State<PlannerShell> createState() => _PlannerShellState();
}

class _PlannerShellState extends State<PlannerShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final store = PlannerScope.of(context);
    final language = store.language;
    final pages = <Widget>[
      const CalendarPage(),
      ClientsPage(onAdd: () => _showClientEditor(context)),
      ServicesPage(onAdd: () => _showServiceEditor(context)),
      UsersPage(onAdd: () => _showUserEditor(context)),
      StatsPage(),
      LogsPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppText.t(language, _titles[_index])),
            Text(
              AppText.t(language, 'titleCalendarHint'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          if (_index == 0)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Image.asset(
                'images/Manik_Logo_horizontal_black_transparent.png',
                height: 22,
                fit: BoxFit.contain,
              ),
            ),
          _languageMenu(context),
          IconButton(
            onPressed: () => store.signOut(),
            icon: const Icon(Icons.logout_rounded),
            tooltip: AppText.t(language, 'logout'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month),
            label: AppText.t(language, 'calendar'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.people_outline_rounded),
            selectedIcon: const Icon(Icons.people_rounded),
            label: AppText.t(language, 'clients'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.content_cut_outlined),
            selectedIcon: const Icon(Icons.content_cut_rounded),
            label: AppText.t(language, 'services'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.badge_outlined),
            selectedIcon: const Icon(Icons.badge_rounded),
            label: AppText.t(language, 'users'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.query_stats_outlined),
            selectedIcon: const Icon(Icons.query_stats_rounded),
            label: AppText.t(language, 'stats'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long_rounded),
            label: AppText.t(language, 'logs'),
          ),
        ],
      ),
    );
  }

  final List<String> _titles = const [
    'calendar',
    'clients',
    'services',
    'users',
    'stats',
    'logs',
  ];

  Widget _languageMenu(BuildContext context) {
    final store = PlannerScope.of(context);
    return PopupMenuButton<AppLanguage>(
      tooltip: AppText.t(store.language, 'language'),
      icon: const Icon(Icons.language_rounded),
      onSelected: store.setLanguage,
      itemBuilder: (context) => [
        PopupMenuItem(value: AppLanguage.uk, child: Text('Українська')),
        PopupMenuItem(value: AppLanguage.de, child: Text('Deutsch')),
        PopupMenuItem(value: AppLanguage.en, child: Text('English')),
      ],
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController(text: 'admin@demo.com');
  final _password = TextEditingController(text: 'admin123');

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = PlannerScope.of(context);
    final language = store.language;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFEAF2FF), Color(0xFFF8FAFC), Color(0xFFDCEBFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppText.t(language, 'loginTitle'),
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      Text(AppText.t(language, 'demoCredentials')),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(labelText: AppText.t(language, 'email')),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _password,
                        obscureText: true,
                        decoration: InputDecoration(labelText: AppText.t(language, 'password')),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<AppLanguage>(
                        initialValue: store.language,
                        decoration: InputDecoration(labelText: AppText.t(language, 'language')),
                        items: [
                          DropdownMenuItem(value: AppLanguage.uk, child: Text('Українська')),
                          DropdownMenuItem(value: AppLanguage.de, child: Text('Deutsch')),
                          DropdownMenuItem(value: AppLanguage.en, child: Text('English')),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            store.setLanguage(value);
                          }
                        },
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: store.isSigningIn ? null : () async {
                          final ok = await store.signIn(_email.text, _password.text);
                          if (!ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(AppText.t(language, 'wrongCredentials'))),
                            );
                          }
                        },
                        child: store.isSigningIn
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(AppText.t(language, 'signIn')),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppText.t(language, 'reminderEnabled'),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _sectionCard({
  required BuildContext context,
  required Widget child,
  EdgeInsets padding = const EdgeInsets.all(16),
}) {
  return Card(
    child: Padding(padding: padding, child: child),
  );
}

Color _colorFromIndex(int index) {
  const colors = [
    Color(0xFF2F80ED),
    Color(0xFF27AE60),
    Color(0xFFF2994A),
    Color(0xFF9B51E0),
    Color(0xFFEB5757),
    Color(0xFF2196F3),
    Color(0xFF00ACC1),
    Color(0xFFF2C94C),
  ];
  return colors[index % colors.length];
}

List<Color> get _palette => const [
      Color(0xFF2F80ED),
      Color(0xFF27AE60),
      Color(0xFFF2994A),
      Color(0xFF9B51E0),
      Color(0xFFEB5757),
      Color(0xFF2196F3),
      Color(0xFF00ACC1),
      Color(0xFFF2C94C),
      Color(0xFF6D4C41),
      Color(0xFF37474F),
    ];

String _categoryLabel(AppLanguage language, ServiceCategory category) {
  return switch (category) {
    ServiceCategory.hands => switch (language) {
        AppLanguage.uk => 'Руки',
        AppLanguage.de => 'Hände',
        AppLanguage.en => 'Hands',
      },
    ServiceCategory.feet => switch (language) {
        AppLanguage.uk => 'Ноги',
        AppLanguage.de => 'Füße',
        AppLanguage.en => 'Feet',
      },
    ServiceCategory.lashes => switch (language) {
        AppLanguage.uk => 'Ресниці',
        AppLanguage.de => 'Wimpern',
        AppLanguage.en => 'Lashes',
      },
    ServiceCategory.other => switch (language) {
        AppLanguage.uk => 'Друге',
        AppLanguage.de => 'Andere',
        AppLanguage.en => 'Other',
      },
  };
}

String _roleLabel(AppLanguage language, AppRole role) {
  return switch (role) {
    AppRole.user => AppText.t(language, 'roleUser'),
    AppRole.manager => AppText.t(language, 'roleManager'),
  };
}

String _initial(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return '?';
  return trimmed.substring(0, 1).toUpperCase();
}

String _calendarRangeLabel(AppLanguage language, List<DateTime> dates) {
  if (dates.isEmpty) return '';
  if (dates.length == 1) {
    final day = dates.first;
    return '${AppText.dayName(language, day.weekday)} ${formatDate(day)}';
  }
  final first = dates.first;
  final last = dates.last;
  if (first.month == last.month && first.year == last.year) {
    return '${_two(first.day)} - ${_two(last.day)} ${AppText.monthName(language, first.month)} ${first.year}';
  }
  return '${formatDate(first)} - ${formatDate(last)}';
}

String _calendarSelectedLabel(AppLanguage language, DateTime date) {
  return '${AppText.dayName(language, date.weekday)} ${formatDate(date)}';
}

const int _calendarStartHour = 8;
const int _calendarEndHour = 20;
const double _calendarHourHeight = 60.0;
const int _calendarSnapMinutes = 15;

DateTime _calendarDayStart(DateTime day) => DateTime(day.year, day.month, day.day, _calendarStartHour);

DateTime _calendarClampStart(DateTime start, Duration duration) {
  final dayStart = _calendarDayStart(start);
  final dayEnd = DateTime(start.year, start.month, start.day, _calendarEndHour);
  final latestStart = dayEnd.subtract(duration);
  if (latestStart.isBefore(dayStart)) return dayStart;
  if (start.isBefore(dayStart)) return dayStart;
  if (start.isAfter(latestStart)) return latestStart;
  return start;
}

DateTime _calendarStartFromOffset({
  required DateTime day,
  required double localDy,
  required double hourHeight,
  Duration duration = const Duration(hours: 1),
}) {
  const totalMinutes = (_calendarEndHour - _calendarStartHour) * 60;
  final rawMinutes = (localDy / hourHeight * 60).round();
  final snappedMinutes = (rawMinutes / _calendarSnapMinutes).round() * _calendarSnapMinutes;
  final clampedMinutes = snappedMinutes.clamp(0, totalMinutes);
  final candidate = _calendarDayStart(day).add(Duration(minutes: clampedMinutes));
  return _calendarClampStart(candidate, duration);
}

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = PlannerScope.of(context);
    final language = store.language;
    final visibleDates = store.visibleDates;
    final rangeAppointments = store.appointmentsForRange(visibleDates);
    final users = store.sortedUsers;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 360,
                child: TextField(
                  onChanged: store.setClientQuery,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search_rounded),
                    hintText: AppText.t(language, 'searchClients'),
                  ),
                ),
              ),
              SegmentedButton<CalendarViewMode>(
                segments: [
                  ButtonSegment(
                    value: CalendarViewMode.day,
                    label: Text(AppText.t(language, 'dayView')),
                    icon: const Icon(Icons.view_day_rounded),
                  ),
                  ButtonSegment(
                    value: CalendarViewMode.threeDays,
                    label: Text(AppText.t(language, 'threeDayView')),
                    icon: const Icon(Icons.view_timeline_rounded),
                  ),
                  ButtonSegment(
                    value: CalendarViewMode.week,
                    label: Text(AppText.t(language, 'week')),
                    icon: const Icon(Icons.view_week_rounded),
                  ),
                ],
                selected: {store.calendarViewMode},
                onSelectionChanged: (values) => store.setCalendarViewMode(values.first),
              ),
              FilledButton.icon(
                onPressed: store.goToToday,
                icon: const Icon(Icons.today_rounded),
                label: Text(AppText.t(language, 'today')),
              ),
              IconButton(
                onPressed: store.previousPeriod,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              IconButton(
                onPressed: store.nextPeriod,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _sectionCard(
            context: context,
            padding: const EdgeInsets.all(12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final user in users) ...[
                    _CalendarUserToggle(
                      user: user,
                      visible: store.visibleUserIds.contains(user.id),
                      onChanged: () => store.toggleUserVisibility(user.id),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _sectionCard(
              context: context,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const timeColumnWidth = 68.0;
                  const hourHeight = _calendarHourHeight;
                  final minDayWidth = visibleDates.length == 1
                      ? 260.0
                      : visibleDates.length == 3
                          ? 208.0
                          : 170.0;
                  final availableDayWidth = (constraints.maxWidth - timeColumnWidth) / visibleDates.length;
                  final dayWidth = math.max(minDayWidth, availableDayWidth);
                  final gridWidth = timeColumnWidth + dayWidth * visibleDates.length;
                  final gridHeight = (_calendarEndHour - _calendarStartHour) * hourHeight;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _calendarRangeLabel(language, visibleDates),
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            _calendarSelectedLabel(language, store.selectedDate),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: SingleChildScrollView(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: SizedBox(
                              width: math.max(gridWidth, constraints.maxWidth),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: timeColumnWidth,
                                        height: 42,
                                        child: Align(
                                          alignment: Alignment.centerRight,
                                          child: Text(
                                            AppText.t(language, 'today'),
                                            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.transparent),
                                          ),
                                        ),
                                      ),
                                      for (final day in visibleDates)
                                        SizedBox(
                                          width: dayWidth,
                                          child: Padding(
                                            padding: const EdgeInsets.only(left: 4, right: 4),
                                            child: InkWell(
                                              onTap: () => store.setSelectedDate(day),
                                              borderRadius: BorderRadius.circular(10),
                                              child: AnimatedContainer(
                                                duration: const Duration(milliseconds: 160),
                                                height: 42,
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                                decoration: BoxDecoration(
                                                  color: _dateOnly(day) == _dateOnly(store.selectedDate)
                                                      ? const Color(0xFFDCEBFF)
                                                      : const Color(0xFFF8FAFC),
                                                  borderRadius: BorderRadius.circular(10),
                                                  border: Border.all(color: const Color(0xFFE5E7EB)),
                                                ),
                                                child: Column(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      AppText.dayName(language, day.weekday),
                                                      style: Theme.of(context).textTheme.labelSmall,
                                                    ),
                                                    Text(
                                                      '${_two(day.day)} ${AppText.monthName(language, day.month)}',
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    height: gridHeight,
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          width: timeColumnWidth,
                                          height: gridHeight,
                                          child: Stack(
                                            children: [
                                              for (var minute = 0; minute <= (_calendarEndHour - _calendarStartHour) * 60; minute += 30)
                                                Positioned(
                                                  top: minute / 60 * hourHeight - 8,
                                                  left: 0,
                                                  right: 8,
                                                  child: Align(
                                                    alignment: Alignment.centerRight,
                                                    child: Text(
                                                      minute % 60 == 0 ? '${_two(_calendarStartHour + (minute ~/ 60))}:00' : '',
                                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                            color: minute % 60 == 0 ? const Color(0xFF667085) : Colors.transparent,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        for (final day in visibleDates)
                                          _DayScheduleColumn(
                                            width: dayWidth,
                                            height: gridHeight,
                                            day: day,
                                            appointments: rangeAppointments.where((appointment) => _dateOnly(appointment.start) == _dateOnly(day)).toList(),
                                            hourHeight: hourHeight,
                                            store: store,
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        AppText.t(language, 'calendarHint'),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalendarUserToggle extends StatelessWidget {
  const _CalendarUserToggle({
    required this.user,
    required this.visible,
    required this.onChanged,
  });

  final PlannerUser user;
  final bool visible;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final role = user.role == AppRole.manager ? 'M' : 'U';
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onChanged,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: visible ? const Color(0xFFDCEBFF) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: visible ? const Color(0xFFBFD7FF) : const Color(0xFFE5E7EB)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(
              value: visible,
              onChanged: (_) => onChanged(),
            ),
            CircleAvatar(
              radius: 14,
              backgroundColor: user.baseColor,
              child: Text(
                _initial(user.name),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(user.name, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                Text(role, style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DayScheduleColumn extends StatelessWidget {
  const _DayScheduleColumn({
    required this.width,
    required this.height,
    required this.day,
    required this.appointments,
    required this.hourHeight,
    required this.store,
  });

  final double width;
  final double height;
  final DateTime day;
  final List<AppointmentRecord> appointments;
  final double hourHeight;
  final PlannerStore store;

  @override
  Widget build(BuildContext context) {
    final layouts = _buildAppointmentLayouts(appointments, hourHeight);
    const sidePadding = 8.0;
    const innerGap = 6.0;
    final usableWidth = width - sidePadding * 2;
    return SizedBox(
      width: width,
      height: height,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: DragTarget<String>(
          onAcceptWithDetails: (details) {
            final renderBox = context.findRenderObject() as RenderBox?;
            if (renderBox == null) return;
            final local = renderBox.globalToLocal(details.offset);
            final targetStart = _calendarStartFromOffset(
              day: day,
              localDy: local.dy,
              hourHeight: hourHeight,
              duration: const Duration(hours: 1),
            );
            store.moveAppointmentTo(details.data, targetStart);
          },
          builder: (context, candidate, rejected) {
            return RawGestureDetector(
              gestures: {
                LongPressGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
                  () => LongPressGestureRecognizer(duration: const Duration(seconds: 1)),
                  (instance) {
                    instance.onLongPressStart = (details) {
                      final targetStart = _calendarStartFromOffset(
                        day: day,
                        localDy: details.localPosition.dy,
                        hourHeight: hourHeight,
                        duration: const Duration(hours: 1),
                      );
                      _showAppointmentEditor(context, initialStart: targetStart);
                    };
                  },
                ),
              },
              behavior: HitTestBehavior.opaque,
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: candidate.isNotEmpty ? const Color(0xFFF3F8FF) : const Color(0xFFF8FAFC),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  for (var minute = 0; minute <= (_calendarEndHour - _calendarStartHour) * 60; minute += 15)
                    Positioned(
                      top: minute / 60 * hourHeight,
                      left: 0,
                      right: 0,
                      child: Divider(
                        height: 1,
                        thickness: minute % 60 == 0 ? 1 : 0.4,
                        color: minute % 60 == 0 ? const Color(0xFFD1D5DB) : const Color(0xFFEDEFF2),
                      ),
                    ),
                  for (final layout in layouts)
                    Builder(
                      builder: (context) {
                        final cardWidth = (usableWidth - innerGap * (layout.laneCount - 1)) / layout.laneCount;
                        return Positioned(
                          top: layout.top,
                          left: layout.lane * (cardWidth + innerGap),
                          width: cardWidth,
                          height: layout.height,
                          child: LongPressDraggable<String>(
                            data: layout.appointment.id,
                            feedback: Material(
                              color: Colors.transparent,
                              child: SizedBox(
                                width: cardWidth,
                                child: _scheduleAppointmentCard(
                                  context: context,
                                  store: store,
                                  appointment: layout.appointment,
                                  compact: true,
                                ),
                              ),
                            ),
                            child: _scheduleAppointmentCard(
                              context: context,
                              store: store,
                              appointment: layout.appointment,
                              compact: true,
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AppointmentLayout {
  _AppointmentLayout({
    required this.appointment,
    required this.top,
    required this.height,
    required this.lane,
    required this.laneCount,
  });

  final AppointmentRecord appointment;
  final double top;
  final double height;
  final int lane;
  final int laneCount;
}

List<_AppointmentLayout> _buildAppointmentLayouts(List<AppointmentRecord> appointments, double hourHeight) {
  final sorted = List<AppointmentRecord>.of(appointments)
    ..sort((left, right) => left.start.compareTo(right.start));
  final layouts = <_AppointmentLayout>[];
  final cluster = <AppointmentRecord>[];
  DateTime? clusterEnd;

  void flushCluster() {
    if (cluster.isEmpty) return;
    final lanesEnd = <DateTime>[];
    final laneAssignments = <MapEntry<AppointmentRecord, int>>[];
    for (final appointment in cluster) {
      var laneIndex = lanesEnd.indexWhere((end) => !end.isAfter(appointment.start));
      if (laneIndex == -1) {
        laneIndex = lanesEnd.length;
        lanesEnd.add(appointment.end);
      } else {
        lanesEnd[laneIndex] = appointment.end;
      }
      laneAssignments.add(MapEntry(appointment, laneIndex));
    }
    final laneCount = lanesEnd.length;
    for (final assignment in laneAssignments) {
      final appointment = assignment.key;
      final laneIndex = assignment.value;
      final startMinutes = appointment.start.hour * 60 + appointment.start.minute;
      final endMinutes = appointment.end.hour * 60 + appointment.end.minute;
      final visibleStartMinutes = math.max(startMinutes, _calendarStartHour * 60);
      final visibleEndMinutes = math.min(endMinutes, (_calendarEndHour + 1) * 60);
      if (visibleEndMinutes <= visibleStartMinutes) continue;
      final durationMinutes = (visibleEndMinutes - visibleStartMinutes).clamp(15, 24 * 60);
      layouts.add(
        _AppointmentLayout(
          appointment: appointment,
          top: (visibleStartMinutes - _calendarStartHour * 60) / 60 * hourHeight,
          height: durationMinutes / 60 * hourHeight,
          lane: laneIndex,
          laneCount: laneCount,
        ),
      );
    }
    cluster.clear();
  }

  for (final appointment in sorted) {
    if (cluster.isEmpty) {
      cluster.add(appointment);
      clusterEnd = appointment.end;
      continue;
    }
    final currentClusterEnd = clusterEnd;
    if (currentClusterEnd != null && appointment.start.isBefore(currentClusterEnd)) {
      cluster.add(appointment);
      if (appointment.end.isAfter(currentClusterEnd)) {
        clusterEnd = appointment.end;
      }
    } else {
      flushCluster();
      cluster.add(appointment);
      clusterEnd = appointment.end;
    }
  }
  flushCluster();
  return layouts;
}

Widget _scheduleAppointmentCard({
  required BuildContext context,
  required PlannerStore store,
  required AppointmentRecord appointment,
  required bool compact,
}) {
  final user = store.userById(appointment.userId);
  final client = store.clientById(appointment.clientId);
  final language = store.language;
  final color = user == null
      ? const Color(0xFF2F80ED)
      : store.appointmentColor(user, appointment.category);
  return Card(
    child: InkWell(
      onTap: () => _showAppointmentEditor(context, existing: appointment),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border(left: BorderSide(color: color, width: 5)),
        ),
        child: Stack(
          children: [
            DefaultTextStyle(
              style: Theme.of(context).textTheme.bodySmall!.copyWith(fontSize: compact ? 10.0 : 11.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    client?.fullName ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: compact ? 11.0 : 12.0,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${appointment.serviceName} · ${formatMoney(appointment.price)}',
                          maxLines: compact ? 2 : 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontSize: compact ? 10.0 : 11.0,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        iconSize: compact ? 18 : 20,
                        onSelected: (value) async {
                          if (value == 'edit') {
                            await _showAppointmentEditor(context, existing: appointment);
                          }
                          if (value == 'delete') {
                            await store.deleteAppointment(appointment.id);
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(value: 'edit', child: Text(AppText.t(language, 'editAppointment'))),
                          PopupMenuItem(value: 'delete', child: Text(AppText.t(language, 'delete'))),
                        ],
                      ),
                    ],
                  ),
                  if (appointment.comment.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      appointment.comment,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: compact ? 9.5 : 10.5),
                    ),
                  ],
                ],
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class ClientsPage extends StatelessWidget {
  const ClientsPage({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final store = PlannerScope.of(context);
    final language = store.language;
    final clients = store.filteredClients;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: store.setClientQuery,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search_rounded),
                    hintText: AppText.t(language, 'searchClients'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
                label: Text(AppText.t(language, 'addClient')),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: clients.isEmpty
                ? _sectionCard(
                    context: context,
                    child: Center(child: Text(AppText.t(language, 'clientsEmpty'))),
                  )
                : ListView.separated(
                    itemCount: clients.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final client = clients[index];
                      return _sectionCard(
                        context: context,
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(client.fullName, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(
                            [
                              if (client.phone.isNotEmpty) client.phone,
                              if (client.email.isNotEmpty) client.email,
                              if (client.socialAddress.isNotEmpty) client.socialAddress,
                              if (client.comments.isNotEmpty) client.comments,
                            ].join(' • '),
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == 'edit') {
                                await _showClientEditor(context, existing: client);
                              }
                              if (value == 'delete') {
                                await store.deleteClient(client.id);
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(value: 'edit', child: Text(AppText.t(language, 'editClient'))),
                              PopupMenuItem(value: 'delete', child: Text(AppText.t(language, 'delete'))),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final store = PlannerScope.of(context);
    final language = store.language;
    final services = store.sortedServices;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                AppText.t(language, 'services'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              if (store.isManager)
                FilledButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(AppText.t(language, 'addService')),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: services.isEmpty
                ? _sectionCard(
                    context: context,
                    child: Center(child: Text(AppText.t(language, 'servicesEmpty'))),
                  )
                : ListView.separated(
                    itemCount: services.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final service = services[index];
                      final color = _colorFromIndex(index);
                      return _sectionCard(
                        context: context,
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(backgroundColor: color, child: Text(_two(index + 1))),
                          title: Text(service.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text('${_categoryLabel(language, service.category)} • ${formatMoney(service.price)}'),
                          trailing: store.isManager
                              ? PopupMenuButton<String>(
                                  onSelected: (value) async {
                                    if (value == 'edit') {
                                      await _showServiceEditor(context, existing: service);
                                    }
                                    if (value == 'delete') {
                                      await store.deleteService(service.id);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    PopupMenuItem(value: 'edit', child: Text(AppText.t(language, 'editService'))),
                                    PopupMenuItem(value: 'delete', child: Text(AppText.t(language, 'delete'))),
                                  ],
                                )
                              : null,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class UsersPage extends StatelessWidget {
  const UsersPage({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final store = PlannerScope.of(context);
    final language = store.language;
    final currentUser = store.currentUser;
    final users = store.sortedUsers;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                AppText.t(language, 'users'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              if (store.isManager)
                FilledButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(AppText.t(language, 'addUser')),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: store.isManager
                ? users.isEmpty
                    ? _sectionCard(
                        context: context,
                        child: Center(child: Text(AppText.t(language, 'usersEmpty'))),
                      )
                    : ListView.separated(
                        itemCount: users.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final user = users[index];
                          return _sectionCard(
                            context: context,
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(backgroundColor: user.baseColor, child: Text(_initial(user.name))),
                              title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                              subtitle: Text('${user.email} • ${_roleLabel(language, user.role)}'),
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) async {
                                  if (value == 'edit') {
                                    await _showUserEditor(context, existing: user);
                                  }
                                  if (value == 'delete') {
                                    await store.deleteUser(user.id);
                                  }
                                },
                                itemBuilder: (context) => [
                                  PopupMenuItem(value: 'edit', child: Text(AppText.t(language, 'editUser'))),
                                  PopupMenuItem(value: 'delete', child: Text(AppText.t(language, 'delete'))),
                                ],
                              ),
                            ),
                          );
                        },
                      )
                : _sectionCard(
                    context: context,
                    child: currentUser == null
                        ? const SizedBox.shrink()
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(currentUser.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 8),
                              Text(currentUser.email),
                              const SizedBox(height: 8),
                              Text(_roleLabel(language, currentUser.role)),
                              const SizedBox(height: 16),
                              Text(AppText.t(language, 'showOtherUsers')),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: users.map((user) {
                                  final visible = store.visibleUserIds.contains(user.id);
                                  return FilterChip(
                                    label: Text(user.name),
                                    selected: visible,
                                    onSelected: (_) => store.toggleUserVisibility(user.id),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = PlannerScope.of(context);
    final language = store.language;
    final users = store.isManager
        ? store.sortedUsers
        : <PlannerUser>[if (store.currentUser != null) store.currentUser!];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ListView.separated(
        itemCount: users.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final user = users[index];
          final week = store.weeklyRevenueForUser(user.id);
          final month = store.monthlyRevenueForUser(user.id);
          return _sectionCard(
            context: context,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(backgroundColor: user.baseColor, child: Text(_initial(user.name))),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        user.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _statTile(
                        context: context,
                        title: AppText.t(language, 'weeklyRevenue'),
                        value: formatMoney(week),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statTile(
                        context: context,
                        title: AppText.t(language, 'monthlyRevenue'),
                        value: formatMoney(month),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

Widget _statTile({
  required BuildContext context,
  required String title,
  required String value,
}) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFE5E7EB)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
      ],
    ),
  );
}

class LogsPage extends StatelessWidget {
  const LogsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = PlannerScope.of(context);
    final language = store.language;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: _sectionCard(
        context: context,
        child: store.logs.isEmpty
            ? Center(child: Text(AppText.t(language, 'logsEmpty')))
            : ListView.separated(
                shrinkWrap: true,
                itemCount: store.logs.length,
                separatorBuilder: (_, __) => const Divider(height: 24),
                itemBuilder: (context, index) {
                  final entry = store.logs[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: switch (entry.kind) {
                        LogKind.created => const Color(0xFF27AE60),
                        LogKind.updated => const Color(0xFF2F80ED),
                        LogKind.deleted => const Color(0xFFEB5757),
                        LogKind.moved => const Color(0xFFF2994A),
                        LogKind.reminder => const Color(0xFF9B51E0),
                      },
                      child: const Icon(Icons.history_rounded, color: Colors.white),
                    ),
                    title: Text(entry.message),
                    subtitle: Text('${formatDate(entry.timestamp)} ${formatTime(entry.timestamp)}'),
                  );
                },
              ),
      ),
    );
  }
}

Future<void> _showAppointmentEditor(
  BuildContext context, {
  AppointmentRecord? existing,
  DateTime? initialStart,
}) async {
  final store = PlannerScope.of(context);
  final language = store.language;
  final users = store.sortedUsers;
  final clients = List<ClientRecord>.of(store.clients)
    ..sort((left, right) => left.fullName.toLowerCase().compareTo(right.fullName.toLowerCase()));
  final services = store.sortedServices;
  if (users.isEmpty || clients.isEmpty) return;

  var selectedUserId = existing?.userId ?? store.currentUserId ?? users.first.id;
  var selectedClientId = existing?.clientId ?? clients.first.id;
  var selectedServiceId = existing?.serviceId;
  var useCustomService = selectedServiceId == null;
  var selectedCategory = existing?.category ?? ServiceCategory.hands;
  var serviceName = existing?.serviceName ?? '';
  var price = existing?.price.toStringAsFixed(2) ?? '';
  var comment = existing?.comment ?? '';
  var start = existing?.start ?? initialStart ?? DateTime.now().add(const Duration(hours: 1));
  var end = existing?.end ?? start.add(const Duration(hours: 1));

  if (selectedServiceId != null) {
    final service = store.serviceById(selectedServiceId);
    if (service != null) {
      serviceName = service.name;
      selectedCategory = service.category;
      price = service.price.toStringAsFixed(2);
    }
  }

  final formKey = GlobalKey<FormState>();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          Future<void> pickDateTime({required bool startTime}) async {
              final current = startTime ? start : end;
            DateTime updated;
            if (startTime) {
              final date = await showDatePicker(
                context: context,
                initialDate: current,
                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
              );
              if (!context.mounted) return;
              if (date == null) return;
              final time = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.fromDateTime(current),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                  child: child!,
                ),
              );
              if (!context.mounted) return;
              if (time == null) return;
              updated = DateTime(date.year, date.month, date.day, time.hour, time.minute);
            } else {
              final time = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.fromDateTime(current),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                  child: child!,
                ),
              );
              if (!context.mounted) return;
              if (time == null) return;
              updated = DateTime(start.year, start.month, start.day, time.hour, time.minute);
            }
            setState(() {
              if (startTime) {
                start = updated;
                if (!end.isAfter(start)) {
                  end = start.add(const Duration(hours: 1));
                }
              } else {
                end = updated;
                if (!end.isAfter(start)) {
                  end = start.add(const Duration(minutes: 30));
                }
              }
            });
          }

          void syncService(ServiceRecord? service) {
            if (service == null) return;
            setState(() {
              selectedServiceId = service.id;
              useCustomService = false;
              serviceName = service.name;
              selectedCategory = service.category;
              price = service.price.toStringAsFixed(2);
            });
          }

          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 8,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      existing == null ? AppText.t(language, 'addAppointment') : AppText.t(language, 'editAppointment'),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _dateButton(
                          context,
                          label: '${AppText.t(language, 'start')}: ${formatDate(start)} ${formatTime(start)}',
                          onPressed: () => pickDateTime(startTime: true),
                        ),
                        _dateButton(
                          context,
                          label: '${AppText.t(language, 'end')}: ${formatTime(end)}',
                          onPressed: () => pickDateTime(startTime: false),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: selectedUserId,
                      items: users.map((user) => DropdownMenuItem(value: user.id, child: Text(user.name))).toList(),
                      onChanged: (value) => setState(() => selectedUserId = value ?? selectedUserId),
                      decoration: InputDecoration(labelText: AppText.t(language, 'user')),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedClientId,
                      items: clients.map((client) => DropdownMenuItem(value: client.id, child: Text(client.fullName))).toList(),
                      onChanged: (value) => setState(() => selectedClientId = value ?? selectedClientId),
                      decoration: InputDecoration(labelText: AppText.t(language, 'client')),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(value: false, label: Text(AppText.t(language, 'fromList')), icon: const Icon(Icons.list_rounded)),
                        ButtonSegment(value: true, label: Text(AppText.t(language, 'manualService')), icon: const Icon(Icons.edit_rounded)),
                      ],
                      selected: {useCustomService},
                      onSelectionChanged: (values) => setState(() => useCustomService = values.first),
                    ),
                    const SizedBox(height: 12),
                    if (!useCustomService)
                      DropdownButtonFormField<String>(
                        initialValue: selectedServiceId,
                        items: services.map((service) => DropdownMenuItem(value: service.id, child: Text(service.name))).toList(),
                        onChanged: (value) => syncService(store.serviceById(value)),
                        decoration: InputDecoration(labelText: AppText.t(language, 'service')),
                      ),
                    if (useCustomService) ...[
                      TextFormField(
                        initialValue: serviceName,
                        decoration: InputDecoration(labelText: AppText.t(language, 'customName')),
                        onChanged: (value) => serviceName = value,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<ServiceCategory>(
                        initialValue: selectedCategory,
                        items: ServiceCategory.values
                            .map((category) => DropdownMenuItem(value: category, child: Text(_categoryLabel(language, category))))
                            .toList(),
                        onChanged: (value) => setState(() {
                          selectedCategory = value ?? selectedCategory;
                        }),
                        decoration: InputDecoration(labelText: AppText.t(language, 'category')),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        initialValue: price,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: AppText.t(language, 'customPrice')),
                        onChanged: (value) => price = value,
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: comment,
                      maxLines: 3,
                      decoration: InputDecoration(labelText: AppText.t(language, 'comments')),
                      onChanged: (value) => comment = value,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: () async {
                              final service = useCustomService ? null : store.serviceById(selectedServiceId);
                              final parsedPrice = useCustomService ? double.tryParse(price.replaceAll(',', '.')) ?? 0 : service?.price ?? 0;
                              final parsedName = useCustomService ? serviceName.trim() : service?.name ?? '';
                              final parsedCategory = useCustomService ? selectedCategory : service?.category ?? selectedCategory;
                              if (parsedName.isEmpty || parsedPrice <= 0) return;
                              await store.upsertAppointment(
                                AppointmentDraft(
                                  id: existing?.id,
                                  start: start,
                                  end: end,
                                  userId: selectedUserId,
                                  clientId: selectedClientId,
                                  serviceName: parsedName,
                                  category: parsedCategory,
                                  price: parsedPrice,
                                  comment: comment,
                                  serviceId: service?.id,
                                ),
                              );
                              if (!context.mounted) return;
                              Navigator.of(context).pop();
                            },
                            child: Text(AppText.t(language, 'save')),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

Future<void> _showClientEditor(BuildContext context, {ClientRecord? existing}) async {
  final store = PlannerScope.of(context);
  final language = store.language;
  final formKey = GlobalKey<FormState>();
  var firstName = existing?.firstName ?? '';
  var lastName = existing?.lastName ?? '';
  var phone = existing?.phone ?? '';
  var email = existing?.email ?? '';
  var social = existing?.socialAddress ?? '';
  var comments = existing?.comments ?? '';
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 8,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  existing == null ? AppText.t(language, 'addClient') : AppText.t(language, 'editClient'),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                TextFormField(initialValue: firstName, decoration: InputDecoration(labelText: AppText.t(language, 'firstName')), onChanged: (value) => firstName = value),
                const SizedBox(height: 12),
                TextFormField(initialValue: lastName, decoration: InputDecoration(labelText: AppText.t(language, 'lastName')), onChanged: (value) => lastName = value),
                const SizedBox(height: 12),
                TextFormField(initialValue: phone, decoration: InputDecoration(labelText: AppText.t(language, 'phone')), onChanged: (value) => phone = value),
                const SizedBox(height: 12),
                TextFormField(initialValue: email, decoration: InputDecoration(labelText: AppText.t(language, 'email')), onChanged: (value) => email = value),
                const SizedBox(height: 12),
                TextFormField(initialValue: social, decoration: InputDecoration(labelText: AppText.t(language, 'socialAddress')), onChanged: (value) => social = value),
                const SizedBox(height: 12),
                TextFormField(initialValue: comments, maxLines: 3, decoration: InputDecoration(labelText: AppText.t(language, 'comments')), onChanged: (value) => comments = value),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () async {
                          if (firstName.trim().isEmpty || lastName.trim().isEmpty) return;
                          await store.upsertClient(
                            ClientDraft(
                              id: existing?.id,
                              firstName: firstName,
                              lastName: lastName,
                              phone: phone,
                              email: email,
                              socialAddress: social,
                              comments: comments,
                            ),
                          );
                          if (!context.mounted) return;
                          Navigator.of(context).pop();
                        },
                        child: Text(AppText.t(language, 'save')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<void> _showServiceEditor(BuildContext context, {ServiceRecord? existing}) async {
  final store = PlannerScope.of(context);
  final language = store.language;
  final formKey = GlobalKey<FormState>();
  var name = existing?.name ?? '';
  var category = existing?.category ?? ServiceCategory.hands;
  var price = existing?.price.toStringAsFixed(2) ?? '';
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 8,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  existing == null ? AppText.t(language, 'addService') : AppText.t(language, 'editService'),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                TextFormField(initialValue: name, decoration: InputDecoration(labelText: AppText.t(language, 'name')), onChanged: (value) => name = value),
                const SizedBox(height: 12),
                DropdownButtonFormField<ServiceCategory>(
                  initialValue: category,
                  items: ServiceCategory.values
                      .map((item) => DropdownMenuItem(value: item, child: Text(_categoryLabel(language, item))))
                      .toList(),
                  onChanged: (value) => category = value ?? category,
                  decoration: InputDecoration(labelText: AppText.t(language, 'category')),
                ),
                const SizedBox(height: 12),
                TextFormField(initialValue: price, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: AppText.t(language, 'price')), onChanged: (value) => price = value),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () async {
                          final parsedPrice = double.tryParse(price.replaceAll(',', '.')) ?? 0;
                          if (name.trim().isEmpty || parsedPrice <= 0) return;
                          await store.upsertService(
                            ServiceDraft(
                              id: existing?.id,
                              name: name,
                              category: category,
                              price: parsedPrice,
                            ),
                          );
                          if (!context.mounted) return;
                          Navigator.of(context).pop();
                        },
                        child: Text(AppText.t(language, 'save')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<void> _showUserEditor(BuildContext context, {PlannerUser? existing}) async {
  final store = PlannerScope.of(context);
  final language = store.language;
  final formKey = GlobalKey<FormState>();
  var name = existing?.name ?? '';
  var email = existing?.email ?? '';
  var password = existing?.password ?? '';
  var role = existing?.role ?? AppRole.user;
  var baseColor = existing?.baseColor ?? _palette.first;
  final categoryColors = {
    ServiceCategory.hands: existing?.categoryColors[ServiceCategory.hands] ?? _palette[1],
    ServiceCategory.feet: existing?.categoryColors[ServiceCategory.feet] ?? _palette[4],
    ServiceCategory.lashes: existing?.categoryColors[ServiceCategory.lashes] ?? _palette[3],
    ServiceCategory.other: existing?.categoryColors[ServiceCategory.other] ?? _palette[2],
  };

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 8,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      existing == null ? AppText.t(language, 'addUser') : AppText.t(language, 'editUser'),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(initialValue: name, decoration: InputDecoration(labelText: AppText.t(language, 'name')), onChanged: (value) => name = value),
                    const SizedBox(height: 12),
                    TextFormField(initialValue: email, decoration: InputDecoration(labelText: AppText.t(language, 'email')), onChanged: (value) => email = value),
                    const SizedBox(height: 12),
                    TextFormField(initialValue: password, obscureText: true, decoration: InputDecoration(labelText: AppText.t(language, 'password')), onChanged: (value) => password = value),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<AppRole>(
                      initialValue: role,
                      items: AppRole.values
                          .map((item) => DropdownMenuItem(value: item, child: Text(_roleLabel(language, item))))
                          .toList(),
                      onChanged: (value) => setState(() => role = value ?? role),
                      decoration: InputDecoration(labelText: AppText.t(language, 'roleUser')),
                    ),
                    const SizedBox(height: 16),
                    Text(AppText.t(language, 'category')),
                    const SizedBox(height: 8),
                    _colorSelectRow(
                      context: context,
                      value: baseColor,
                      onChanged: (value) => setState(() => baseColor = value),
                    ),
                    const SizedBox(height: 16),
                    ...ServiceCategory.values.map((category) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            SizedBox(width: 90, child: Text(_categoryLabel(language, category))),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _colorSelectRow(
                                context: context,
                                value: categoryColors[category]!,
                                onChanged: (value) => setState(() => categoryColors[category] = value),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: () async {
                              if (name.trim().isEmpty || email.trim().isEmpty || password.isEmpty) return;
                              await store.upsertUser(
                                UserDraft(
                                  id: existing?.id,
                                  name: name,
                                  email: email,
                                  password: password,
                                  role: role,
                                  baseColor: baseColor,
                                  categoryColors: categoryColors,
                                ),
                              );
                              if (!context.mounted) return;
                              Navigator.of(context).pop();
                            },
                            child: Text(AppText.t(language, 'save')),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

Widget _colorSelectRow({
  required BuildContext context,
  required Color value,
  required ValueChanged<Color> onChanged,
}) {
  return Wrap(
    spacing: 8,
    runSpacing: 8,
    children: _palette.map((color) {
      final selected = color.toARGB32() == value.toARGB32();
      return GestureDetector(
        onTap: () => onChanged(color),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: selected ? Colors.black : Colors.transparent, width: 2),
          ),
        ),
      );
    }).toList(),
  );
}

Widget _dateButton(BuildContext context, {required String label, required VoidCallback onPressed}) {
  return OutlinedButton.icon(
    onPressed: onPressed,
    icon: const Icon(Icons.schedule_rounded),
    label: Text(label),
  );
}
