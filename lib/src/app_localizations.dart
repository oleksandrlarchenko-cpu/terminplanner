import 'app_state.dart';

class AppText {
  static const Map<String, Map<AppLanguage, String>> values = {
    'appTitle': {
      AppLanguage.uk: 'Планувальник зустрічей',
      AppLanguage.de: 'Terminplaner',
      AppLanguage.en: 'Appointment Planner',
    },
    'loginTitle': {
      AppLanguage.uk: 'Вхід у систему',
      AppLanguage.de: 'Anmeldung',
      AppLanguage.en: 'Sign in',
    },
    'email': {
      AppLanguage.uk: 'Email',
      AppLanguage.de: 'E-Mail',
      AppLanguage.en: 'Email',
    },
    'password': {
      AppLanguage.uk: 'Пароль',
      AppLanguage.de: 'Passwort',
      AppLanguage.en: 'Password',
    },
    'language': {
      AppLanguage.uk: 'Мова',
      AppLanguage.de: 'Sprache',
      AppLanguage.en: 'Language',
    },
    'rememberDevice': {
      AppLanguage.uk: 'Запам’ятати на цьому пристрої',
      AppLanguage.de: 'Auf diesem Gerät merken',
      AppLanguage.en: 'Remember on this device',
    },
    'signIn': {
      AppLanguage.uk: 'Увійти',
      AppLanguage.de: 'Anmelden',
      AppLanguage.en: 'Sign in',
    },
    'wrongCredentials': {
      AppLanguage.uk: 'Невірний email або пароль.',
      AppLanguage.de: 'E-Mail oder Passwort ist falsch.',
      AppLanguage.en: 'Invalid email or password.',
    },
    'demoCredentials': {
      AppLanguage.uk: 'Demo: admin@demo.com / admin123',
      AppLanguage.de: 'Demo: admin@demo.com / admin123',
      AppLanguage.en: 'Demo: admin@demo.com / admin123',
    },
    'calendar': {
      AppLanguage.uk: 'Календар',
      AppLanguage.de: 'Kalender',
      AppLanguage.en: 'Calendar',
    },
    'clients': {
      AppLanguage.uk: 'Клієнти',
      AppLanguage.de: 'Kunden',
      AppLanguage.en: 'Clients',
    },
    'services': {
      AppLanguage.uk: 'Послуги',
      AppLanguage.de: 'Leistungen',
      AppLanguage.en: 'Services',
    },
    'users': {
      AppLanguage.uk: 'Користувачі',
      AppLanguage.de: 'Benutzer',
      AppLanguage.en: 'Users',
    },
    'stats': {
      AppLanguage.uk: 'Статистика',
      AppLanguage.de: 'Statistik',
      AppLanguage.en: 'Stats',
    },
    'logs': {
      AppLanguage.uk: 'Журнал',
      AppLanguage.de: 'Protokoll',
      AppLanguage.en: 'Logs',
    },
    'today': {
      AppLanguage.uk: 'Сьогодні',
      AppLanguage.de: 'Heute',
      AppLanguage.en: 'Today',
    },
    'addAppointment': {
      AppLanguage.uk: 'Нова зустріч',
      AppLanguage.de: 'Neuer Termin',
      AppLanguage.en: 'New appointment',
    },
    'editAppointment': {
      AppLanguage.uk: 'Редагувати зустріч',
      AppLanguage.de: 'Termin bearbeiten',
      AppLanguage.en: 'Edit appointment',
    },
    'addClient': {
      AppLanguage.uk: 'Новий клієнт',
      AppLanguage.de: 'Neuer Kunde',
      AppLanguage.en: 'New client',
    },
    'editClient': {
      AppLanguage.uk: 'Редагувати клієнта',
      AppLanguage.de: 'Kunde bearbeiten',
      AppLanguage.en: 'Edit client',
    },
    'addService': {
      AppLanguage.uk: 'Нова послуга',
      AppLanguage.de: 'Neue Leistung',
      AppLanguage.en: 'New service',
    },
    'editService': {
      AppLanguage.uk: 'Редагувати послугу',
      AppLanguage.de: 'Leistung bearbeiten',
      AppLanguage.en: 'Edit service',
    },
    'addUser': {
      AppLanguage.uk: 'Новий користувач',
      AppLanguage.de: 'Neuer Benutzer',
      AppLanguage.en: 'New user',
    },
    'editUser': {
      AppLanguage.uk: 'Редагувати користувача',
      AppLanguage.de: 'Benutzer bearbeiten',
      AppLanguage.en: 'Edit user',
    },
    'searchClients': {
      AppLanguage.uk: 'Пошук клієнтів',
      AppLanguage.de: 'Kunden suchen',
      AppLanguage.en: 'Search clients',
    },
    'search': {
      AppLanguage.uk: 'Пошук',
      AppLanguage.de: 'Suche',
      AppLanguage.en: 'Search',
    },
    'firstName': {
      AppLanguage.uk: 'Ім’я',
      AppLanguage.de: 'Vorname',
      AppLanguage.en: 'First name',
    },
    'lastName': {
      AppLanguage.uk: 'Прізвище',
      AppLanguage.de: 'Nachname',
      AppLanguage.en: 'Last name',
    },
    'phone': {
      AppLanguage.uk: 'Телефон',
      AppLanguage.de: 'Telefon',
      AppLanguage.en: 'Phone',
    },
    'socialAddress': {
      AppLanguage.uk: 'Соцмережі',
      AppLanguage.de: 'Social Media',
      AppLanguage.en: 'Social address',
    },
    'comments': {
      AppLanguage.uk: 'Коментарі',
      AppLanguage.de: 'Kommentare',
      AppLanguage.en: 'Comments',
    },
    'category': {
      AppLanguage.uk: 'Категорія',
      AppLanguage.de: 'Kategorie',
      AppLanguage.en: 'Category',
    },
    'price': {
      AppLanguage.uk: 'Ціна',
      AppLanguage.de: 'Preis',
      AppLanguage.en: 'Price',
    },
    'save': {
      AppLanguage.uk: 'Зберегти',
      AppLanguage.de: 'Speichern',
      AppLanguage.en: 'Save',
    },
    'delete': {
      AppLanguage.uk: 'Видалити',
      AppLanguage.de: 'Löschen',
      AppLanguage.en: 'Delete',
    },
    'client': {
      AppLanguage.uk: 'Клієнт',
      AppLanguage.de: 'Kunde',
      AppLanguage.en: 'Client',
    },
    'service': {
      AppLanguage.uk: 'Послуга',
      AppLanguage.de: 'Leistung',
      AppLanguage.en: 'Service',
    },
    'user': {
      AppLanguage.uk: 'Користувач',
      AppLanguage.de: 'Benutzer',
      AppLanguage.en: 'User',
    },
    'start': {
      AppLanguage.uk: 'Початок',
      AppLanguage.de: 'Start',
      AppLanguage.en: 'Start',
    },
    'end': {
      AppLanguage.uk: 'Кінець',
      AppLanguage.de: 'Ende',
      AppLanguage.en: 'End',
    },
    'moveHint': {
      AppLanguage.uk: 'Перетягніть зустріч на інший день',
      AppLanguage.de: 'Ziehe den Termin auf einen anderen Tag',
      AppLanguage.en: 'Drag the appointment to another day',
    },
    'showOtherUsers': {
      AppLanguage.uk: 'Показати інших',
      AppLanguage.de: 'Andere zeigen',
      AppLanguage.en: 'Show others',
    },
    'hideOtherUsers': {
      AppLanguage.uk: 'Сховати інших',
      AppLanguage.de: 'Andere ausblenden',
      AppLanguage.en: 'Hide others',
    },
    'weeklyRevenue': {
      AppLanguage.uk: 'Заробіток за тиждень',
      AppLanguage.de: 'Umsatz pro Woche',
      AppLanguage.en: 'Weekly revenue',
    },
    'monthlyRevenue': {
      AppLanguage.uk: 'Заробіток за місяць',
      AppLanguage.de: 'Umsatz pro Monat',
      AppLanguage.en: 'Monthly revenue',
    },
    'managerOnly': {
      AppLanguage.uk: 'Доступно лише менеджеру',
      AppLanguage.de: 'Nur für Manager',
      AppLanguage.en: 'Manager only',
    },
    'noData': {
      AppLanguage.uk: 'Немає даних',
      AppLanguage.de: 'Keine Daten',
      AppLanguage.en: 'No data',
    },
    'manualService': {
      AppLanguage.uk: 'Ручна послуга',
      AppLanguage.de: 'Manuelle Leistung',
      AppLanguage.en: 'Manual service',
    },
    'fromList': {
      AppLanguage.uk: 'Із списку',
      AppLanguage.de: 'Aus Liste',
      AppLanguage.en: 'From list',
    },
    'customName': {
      AppLanguage.uk: 'Назва вручну',
      AppLanguage.de: 'Name manuell',
      AppLanguage.en: 'Custom name',
    },
    'customPrice': {
      AppLanguage.uk: 'Ціна вручну',
      AppLanguage.de: 'Preis manuell',
      AppLanguage.en: 'Custom price',
    },
    'logout': {
      AppLanguage.uk: 'Вийти',
      AppLanguage.de: 'Abmelden',
      AppLanguage.en: 'Logout',
    },
    'currentUser': {
      AppLanguage.uk: 'Поточний користувач',
      AppLanguage.de: 'Aktiver Benutzer',
      AppLanguage.en: 'Current user',
    },
    'allAppointments': {
      AppLanguage.uk: 'Усі зустрічі',
      AppLanguage.de: 'Alle Termine',
      AppLanguage.en: 'All appointments',
    },
    'week': {
      AppLanguage.uk: 'Тиждень',
      AppLanguage.de: 'Woche',
      AppLanguage.en: 'Week',
    },
    'dayView': {
      AppLanguage.uk: '1 день',
      AppLanguage.de: '1 Tag',
      AppLanguage.en: '1 day',
    },
    'threeDayView': {
      AppLanguage.uk: '3 дні',
      AppLanguage.de: '3 Tage',
      AppLanguage.en: '3 days',
    },
    'month': {
      AppLanguage.uk: 'Місяць',
      AppLanguage.de: 'Monat',
      AppLanguage.en: 'Month',
    },
    'revenueSummary': {
      AppLanguage.uk: 'Сумарний дохід',
      AppLanguage.de: 'Gesamtumsatz',
      AppLanguage.en: 'Revenue summary',
    },
    'logsEmpty': {
      AppLanguage.uk: 'Журнал поки порожній',
      AppLanguage.de: 'Protokoll ist leer',
      AppLanguage.en: 'Log is empty',
    },
    'clientsEmpty': {
      AppLanguage.uk: 'Клієнтів ще немає',
      AppLanguage.de: 'Keine Kunden vorhanden',
      AppLanguage.en: 'No clients yet',
    },
    'servicesEmpty': {
      AppLanguage.uk: 'Послуг ще немає',
      AppLanguage.de: 'Keine Leistungen vorhanden',
      AppLanguage.en: 'No services yet',
    },
    'usersEmpty': {
      AppLanguage.uk: 'Користувачів ще немає',
      AppLanguage.de: 'Keine Benutzer vorhanden',
      AppLanguage.en: 'No users yet',
    },
    'appointmentsEmpty': {
      AppLanguage.uk: 'На цей день немає зустрічей',
      AppLanguage.de: 'Keine Termine an diesem Tag',
      AppLanguage.en: 'No appointments for this day',
    },
    'reminderEnabled': {
      AppLanguage.uk: 'SMS-сповіщення автоматично вмикаються, якщо у клієнта є телефон.',
      AppLanguage.de: 'SMS-Erinnerungen werden automatisch gesendet, wenn der Kunde eine Nummer hat.',
      AppLanguage.en: 'SMS reminders are sent automatically if the client has a phone number.',
    },
    'roleUser': {
      AppLanguage.uk: 'Користувач',
      AppLanguage.de: 'Benutzer',
      AppLanguage.en: 'User',
    },
    'roleManager': {
      AppLanguage.uk: 'Менеджер',
      AppLanguage.de: 'Manager',
      AppLanguage.en: 'Manager',
    },
    'titleCalendarHint': {
      AppLanguage.uk: 'Календар у стилі Google Calendar',
      AppLanguage.de: 'Google Calendar-ähnlicher Kalender',
      AppLanguage.en: 'Google Calendar-style calendar',
    },
  };

  static String t(AppLanguage language, String key) {
    return values[key]?[language] ?? values[key]?[AppLanguage.en] ?? key;
  }

  static String dayName(AppLanguage language, int weekday) {
    const english = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const german = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
    const ukrainian = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Нд'];
    final index = weekday < 1 ? 0 : weekday > 7 ? 6 : weekday - 1;
    return switch (language) {
      AppLanguage.uk => ukrainian[index],
      AppLanguage.de => german[index],
      AppLanguage.en => english[index],
    };
  }

  static String monthName(AppLanguage language, int month) {
    const english = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    const german = [
      'Januar',
      'Februar',
      'März',
      'April',
      'Mai',
      'Juni',
      'Juli',
      'August',
      'September',
      'Oktober',
      'November',
      'Dezember',
    ];
    const ukrainian = [
      'Січень',
      'Лютий',
      'Березень',
      'Квітень',
      'Травень',
      'Червень',
      'Липень',
      'Серпень',
      'Вересень',
      'Жовтень',
      'Листопад',
      'Грудень',
    ];
    final index = month < 1 ? 0 : month > 12 ? 11 : month - 1;
    return switch (language) {
      AppLanguage.uk => ukrainian[index],
      AppLanguage.de => german[index],
      AppLanguage.en => english[index],
    };
  }
}
