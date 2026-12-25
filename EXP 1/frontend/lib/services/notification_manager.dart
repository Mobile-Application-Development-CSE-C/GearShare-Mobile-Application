import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/booking_model.dart';
import '../models/notification_model.dart';
import '../models/tool_model.dart';
import '../utils/date_formatter.dart';
import '../utils/session_manager.dart';
import 'notification_service.dart';

/// Top-level background handler required by Firebase Cloud Messaging (Experiment 7).
/// Invoked when a remote message arrives while the app is in the background/terminated.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
  debugPrint(
    'FCM background message received: ${message.notification?.title ?? message.messageId}',
  );
}

/// Experiment 4 & Experiment 7: Unified Notification Manager powered by
/// Flutter Local Notifications + Firebase Cloud Messaging (FCM).
/// Handles:
/// - Booking confirmations & successful booking alerts
/// - Rental & return date reminders
/// - Tool availability alerts
/// - Incoming GearShare messages (foreground & background)
/// - Deep-link tap routing via [onNotificationTap]
/// - Automatic persistence to MongoDB backend when reachable
class NotificationManager {
  NotificationManager._();
  static final NotificationManager instance = NotificationManager._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  final StreamController<AppNotification> _alertStreamController =
      StreamController<AppNotification>.broadcast();

  /// Broadcast stream fired whenever a foreground message/alert arrives.
  Stream<AppNotification> get alertStream => _alertStreamController.stream;

  /// Callback invoked when user taps a local or FCM notification.
  /// Payload format: `<type>:<relatedId>` (e.g., `booking_confirmation:123`).
  void Function(String payload)? onNotificationTap;

  bool _initialized = false;
  bool _fcmReady = false;
  String? _fcmToken;
  int _nextId = 100;

  bool get isFcmReady => _fcmReady;
  String? get fcmToken => _fcmToken;

  static const AndroidNotificationDetails _androidChannel =
      AndroidNotificationDetails(
    'gearshare_rentals_channel',
    'GearShare Rentals & Alerts',
    channelDescription:
        'Notifications for tool bookings, rental reminders, return dates, and messages.',
    importance: Importance.high,
    priority: Priority.high,
    playSound: true,
    enableVibration: true,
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

      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          final payload = response.payload;
          if (payload != null && payload.isNotEmpty) {
            onNotificationTap?.call(payload);
          }
        },
      );

      // Request runtime notification permission on Android 13+ devices.
      await _requestLocalPermissions();

      _initialized = true;
    } catch (e) {
      debugPrint('NotificationManager local init fallback: $e');
    }

    // Initialize Firebase Cloud Messaging gracefully (safe if google-services.json not yet added).
    await _initFirebaseMessaging();
  }

  Future<void> _requestLocalPermissions() async {
    try {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();
    } catch (_) {}
  }

  Future<void> _initFirebaseMessaging() async {
    if (kIsWeb) {
      // FCM on web requires firebase_options.dart + service worker.
      _fcmReady = false;
      return;
    }

    try {
      await Firebase.initializeApp();
      final messaging = FirebaseMessaging.instance;

      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      _fcmToken = await messaging.getToken();
      _fcmReady = true;

      // Foreground FCM message handler
      FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
        final title = message.notification?.title ??
            message.data['title']?.toString() ??
            'GearShare Alert';
        final body = message.notification?.body ??
            message.data['body']?.toString() ??
            message.data['message']?.toString() ??
            'You have a new GearShare notification.';
        final type = message.data['type']?.toString() ?? 'message';
        final bookingId = message.data['bookingId']?.toString() ?? '';
        final toolId = message.data['toolId']?.toString() ?? '';

        await showMessageAlert(
          title: title,
          body: body,
          type: type,
          relatedBookingId: bookingId,
          relatedToolId: toolId,
          source: 'fcm',
        );
      });

      // Handle notification taps when app opened from background
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        final type = message.data['type']?.toString() ?? 'message';
        final id = message.data['bookingId']?.toString() ??
            message.data['toolId']?.toString() ??
            '';
        onNotificationTap?.call('$type:$id');
      });

      // Handle notification tap when app launched from terminated state
      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        final type = initialMessage.data['type']?.toString() ?? 'message';
        final id = initialMessage.data['bookingId']?.toString() ??
            initialMessage.data['toolId']?.toString() ??
            '';
        onNotificationTap?.call('$type:$id');
      }
    } catch (e) {
      _fcmReady = false;
      debugPrint(
        'FCM not configured on this build (local notifications remain active): $e',
      );
    }
  }

  /// Displays a local notification, emits an in-app alert event, and attempts
  /// to persist the notification record in MongoDB via the existing backend.
  Future<AppNotification> showMessageAlert({
    required String title,
    required String body,
    String type = 'message',
    String relatedBookingId = '',
    String relatedToolId = '',
    String source = 'local',
    bool persistToBackend = true,
  }) async {
    await init();
    final id = _nextId++;
    final relatedId =
        relatedBookingId.isNotEmpty ? relatedBookingId : relatedToolId;

    await _safeShow(
      id: id,
      title: title,
      body: body,
      payload: '$type:$relatedId',
    );

    final userId = SessionManager.instance.currentUser?.id ?? 'guest_user';
    AppNotification record = AppNotification(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      title: title,
      message: body,
      type: type,
      relatedBookingId: relatedBookingId,
      relatedToolId: relatedToolId,
      source: source,
      createdAt: DateTime.now(),
    );

    if (persistToBackend) {
      try {
        record = await NotificationService.createNotification(
          userId: userId,
          title: title,
          message: body,
          type: type,
          relatedBookingId: relatedBookingId,
          relatedToolId: relatedToolId,
          source: source,
        );
      } catch (_) {
        // Keep local record when backend is offline.
      }
    }

    _alertStreamController.add(record);
    return record;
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

    final userId = SessionManager.instance.currentUser?.id ?? 'guest_user';
    _alertStreamController.add(
      AppNotification(
        id: 'local_${DateTime.now().millisecondsSinceEpoch}',
        userId: userId,
        title: title,
        message: body,
        type: 'booking_confirmation',
        relatedBookingId: booking.id,
        relatedToolId: booking.toolId,
        source: 'local',
        createdAt: DateTime.now(),
      ),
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
    final title = 'Tool Available Now: ${tool.name}';
    final body =
        '${tool.name} is now available for rent at ₹${tool.pricePerDay.toStringAsFixed(0)}/day in ${tool.location}.';

    await _safeShow(
      id: id,
      title: title,
      body: body,
      payload: 'tool_availability:${tool.id}',
    );

    final userId = SessionManager.instance.currentUser?.id ?? 'guest_user';
    _alertStreamController.add(
      AppNotification(
        id: 'local_${DateTime.now().millisecondsSinceEpoch}',
        userId: userId,
        title: title,
        message: body,
        type: 'tool_availability',
        relatedToolId: tool.id,
        source: 'local',
        createdAt: DateTime.now(),
      ),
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
