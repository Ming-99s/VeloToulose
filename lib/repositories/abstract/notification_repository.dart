import 'package:velo_toulose/models/notification.dart';

/// Notifications are created by the server (or the mock); the app reads and marks them.
abstract class NotificationRepository {
  Future<List<AppNotification>> getNotificationsByUser(String userId);
  Future<void> markAsRead(String notificationId);
  Future<void> markAllAsRead(String userId);
}
