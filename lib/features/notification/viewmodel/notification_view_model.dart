import 'package:flutter/material.dart';
import 'package:velo_toulose/models/notification.dart';
import 'package:velo_toulose/models/payment.dart';
import 'package:velo_toulose/repositories/abstract/notification_repository.dart';
import 'package:velo_toulose/repositories/abstract/payment_repository.dart';

/// Notifications are created by the server (unlock fee, pass purchase, ride
/// receipt). This ViewModel only loads them and marks them as read.
class NotificationViewModel extends ChangeNotifier {
final NotificationRepository _repository;
  final PaymentRepository _paymentRepository;

  NotificationViewModel(this._repository, this._paymentRepository);

  List<AppNotification> _notifications = [];
  List<AppNotification> get notifications => _notifications;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> loadNotifications(String userId) async {
    try {
      _notifications = await _repository.getNotificationsByUser(userId);
    } catch (e) {
      debugPrint('Could not load notifications: $e');
    }
    notifyListeners();
  }

  void clearNotifications() {
    _notifications = [];
    notifyListeners();
  }
String? getRideIdForNotification(String notificationId) {
    try {
      final notification = _notifications.firstWhere(
        (n) => n.notificationId == notificationId,
      );
      return notification.rideId;
    } catch (_) {
      return null;
    }
  }
  Future<Payment?> getPaymentForNotification(String notificationId) async {
    try {
      final notification = _notifications.firstWhere(
        (n) => n.notificationId == notificationId,
      );

      if (notification.paymentId == null) return null;

      return await _paymentRepository.getPaymentById(notification.paymentId!);
    } catch (_) {
      return null;
    }
  }

  Future<Payment?> getPassPaymentForNotification(String notificationId) async {
    try {
      final notification = _notifications.firstWhere(
        (n) => n.notificationId == notificationId,
      );

      if (notification.paymentId == null) return null;

      final payment = await _paymentRepository.getPaymentById(
        notification.paymentId!,
      );

      if (payment == null || payment.passId == null) return null;

      return payment;
    } catch (_) {
      return null;
    }
  }

  Future<void> markAsRead(String notificationId, String userId) async {
    await _repository.markAsRead(notificationId);
    await loadNotifications(userId);
  }

  Future<void> markAllAsRead(String userId) async {
    await _repository.markAllAsRead(userId);
    await loadNotifications(userId);
  }
}
