import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/booking_model.dart';
import '../models/tool_model.dart';
import '../utils/date_formatter.dart';

/// Experiment 4: Notification Manager powered by Flutter Local Notifications.
/// Handles booking confirmation, rental reminders, return date reminders,
/// successful booking notifications, and tool availability notifications.
class NotificationManager {
  NotificationManager._();
  static final NotificationManager instance = NotificationManager._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  int _nextId = 100;

  static const AndroidNotificationDetails _androidChannel =
      AndroidNotificationDetails(
    'gearshare_rentals_channel',
    'GearShare Rentals & Reminders',
    channelDescription:
        'Notifications for tool bookings, rental reminders, and return dates.',
    importance: Importance.high,
    priority: Priority.high,
  );

  static const NotificationDetails _notificationDetails = NotificationDetails(
    android: _androidChannel,
    iOS: DarwinNotificationDetails(),
    macOS: DarwinNotificationDetails(),
    linux: LinuxNotificationDetails(
      defaultActionName: 'Open notification',
    ),
    windows: WindowsNotificationDetails(),
    web: WebNotificationDetails(),
  );

  Future<void> init() async {
    if (_initialized) return;
    try {
      tz.initializeTimeZones();

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const linuxInit =
          LinuxInitializationSettings(defaultActionName: 'Open notification');
      const windowsInit = WindowsInitializationSettings(
        appName: 'GearShare',
        appUserModelId: 'com.gearshare.app',
        guid: 'd49b0314-ee7a-4626-bf79-97cdb8a991bb',
      );
      const webInit = WebInitializationSettings();

      const settings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
        macOS: darwinInit,
        linux: linuxInit,
        windows: windowsInit,
        web: webInit,
      );

      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (e) {
      debugPrint('NotificationManager init fallback: $e');
    }
  }

  Future<void> showBookingConfirmation(BookingModel booking) async {
    await init();
    final id = _nextId++;
    final title = 'Booking Confirmed: ${booking.toolName}';
    final body =
        'Dates: ${DateFormatter.formatDate(booking.rentalDate)} to ${DateFormatter.formatDate(booking.returnDate)} • Total ₹${booking.totalPrice.toStringAsFixed(0)}';

    await _safeShow(
      id: id,
      title: title,
      body: body,
      payload: 'booking_confirmation:${booking.id}',
    );
  }

  Future<void> showSuccessfulBookingNotification(BookingModel booking) async {
    await init();
    final id = _nextId++;
    await _safeShow(
      id: id,
      title: 'Successful Booking!',
      body:
          '${booking.toolName} is reserved for ${booking.totalDays} day(s). Pick up at ${booking.toolLocation}.',
      payload: 'booking_success:${booking.id}',
    );
  }

  Future<void> scheduleRentalReminder(BookingModel booking) async {
    await init();
    final id = _nextId++;
    final scheduled = booking.rentalDate.isAfter(DateTime.now())
        ? booking.rentalDate
        : DateTime.now().add(const Duration(seconds: 10));

    await _safeSchedule(
      id: id,
      title: 'Rental Reminder: ${booking.toolName}',
      body:
          'Your rental period starts on ${DateFormatter.formatDate(booking.rentalDate)} at ${booking.toolLocation}.',
      when: scheduled,
      payload: 'rental_reminder:${booking.id}',
    );
  }

  Future<void> scheduleReturnDateReminder(BookingModel booking) async {
    await init();
    final id = _nextId++;
    final scheduled = booking.returnDate.isAfter(DateTime.now())
        ? booking.returnDate
        : DateTime.now().add(const Duration(seconds: 20));

    await _safeSchedule(
      id: id,
      title: 'Return Date Reminder: ${booking.toolName}',
      body:
          'Please return ${booking.toolName} by ${DateFormatter.formatDate(booking.returnDate)} to avoid late fees.',
      when: scheduled,
      payload: 'return_reminder:${booking.id}',
    );
  }

  Future<void> showToolAvailabilityNotification(ToolModel tool) async {
    await init();
    final id = _nextId++;
    await _safeShow(
      id: id,
      title: 'Tool Available Now: ${tool.name}',
      body:
          '${tool.name} is now available for rent at ₹${tool.pricePerDay.toStringAsFixed(0)}/day in ${tool.location}.',
      payload: 'tool_availability:${tool.id}',
    );
  }

  Future<void> _safeShow({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: _notificationDetails,
        payload: payload,
      );
    } catch (e) {
      debugPrint('Local notification show skipped on current host: $e');
    }
  }

  Future<void> _safeSchedule({
    required int id,
    required String title,
    required String body,
    required DateTime when,
    String? payload,
  }) async {
    try {
      final tzWhen = tz.TZDateTime.from(when, tz.local);
      await _plugin.zonedSchedule(
        id: id,
        scheduledDate: tzWhen,
        notificationDetails: _notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: title,
        body: body,
        payload: payload,
      );
    } catch (e) {
      // Fallback to immediate notification if exact/zoned scheduling is unsupported on web/host.
      await _safeShow(id: id, title: title, body: body, payload: payload);
    }
  }
}
