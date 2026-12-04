import 'package:velo_toulose/core/network/api_client.dart';
import 'package:velo_toulose/dtos/notification_dto.dart';
import 'package:velo_toulose/models/notification.dart';
import 'package:velo_toulose/repositories/abstract/notification_repository.dart';

class NotificationRepositoryApi implements NotificationRepository {
  NotificationRepositoryApi(this._api);
  final ApiClient _api;

  @override
  Future<List<AppNotification>> getNotificationsByUser(String userId) async {
    final list = await _api.get('/notifications') as List;
    return list.map((json) {
      final map = json as Map<String, dynamic>;
      return NotificationDto.fromJson(map[NotificationDto.notificationIdKey] as String, map);
    }).toList();
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    await _api.patch('/notifications/${Uri.encodeComponent(notificationId)}/read');
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    await _api.patch('/notifications/read-all');
  }
}
