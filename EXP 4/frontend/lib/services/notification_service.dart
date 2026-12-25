import '../models/notification_model.dart';
import '../utils/api_config.dart';
import 'api_service.dart';

class NotificationService {
  static Future<List<AppNotification>> fetchNotifications(String userId) async {
    final uri = Uri.parse(ApiConfig.notificationsEndpoint)
        .replace(queryParameters: {'userId': userId});
    final res = await ApiService.get(uri.toString());
    final list = (res['data'] as List<dynamic>? ?? []);
    return list
        .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<AppNotification> createNotification({
    required String userId,
    required String title,
    required String message,
    required String type,
    String relatedBookingId = '',
    String relatedToolId = '',
    String source = 'backend',
  }) async {
    final res = await ApiService.post(ApiConfig.notificationsEndpoint, {
      'userId': userId,
      'title': title,
      'message': message,
      'type': type,
      'relatedBookingId': relatedBookingId,
      'relatedToolId': relatedToolId,
      'source': source,
    });
    return AppNotification.fromJson(res['data'] as Map<String, dynamic>);
  }

  static Future<AppNotification> markAsRead(String notificationId) async {
    final res = await ApiService.put(
      '${ApiConfig.notificationsEndpoint}/$notificationId/read',
      {},
    );
    return AppNotification.fromJson(res['data'] as Map<String, dynamic>);
  }

  static Future<void> markAllAsRead(String userId) async {
    await ApiService.put(
      '${ApiConfig.notificationsEndpoint}/user/$userId/read-all',
      {},
    );
  }

  static Future<void> deleteNotification(String notificationId) async {
    await ApiService.delete(
      '${ApiConfig.notificationsEndpoint}/$notificationId',
    );
  }
}
