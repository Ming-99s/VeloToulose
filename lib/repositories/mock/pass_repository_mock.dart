import 'package:hive_flutter/hive_flutter.dart';
import 'package:velo_toulose/core/enum/notification_type.dart';
import 'package:velo_toulose/core/enum/pass_plans.dart';
import 'package:velo_toulose/core/enum/pass_type.dart';
import 'package:velo_toulose/core/enum/payment_type.dart';
import 'package:velo_toulose/core/utils/id_generator.dart';
import 'package:velo_toulose/dtos/pass_dto.dart';
import 'package:velo_toulose/models/notification.dart';
import 'package:velo_toulose/models/payment.dart';
import 'package:velo_toulose/repositories/mock/notification_repository_mock.dart';
import 'package:velo_toulose/repositories/mock/payment_repository_mock.dart';
import '../../models/pass.dart';
import '../abstract/pass_repository.dart';

/// Offline stand-in for the backend's pass logic (backend/src/services/pass.service.js).
class PassRepositoryMock implements PassRepository {
  PassRepositoryMock(this._paymentRepo, this._notificationRepo);

  static const _boxName = 'user_passes_box';
  final PaymentRepositoryMock _paymentRepo;
  final NotificationRepositoryMock _notificationRepo;

  Box get _box => Hive.box(_boxName);

  @override
  Future<List<PassPlan>> fetchPlans() async => kPassPlans;

  @override
  Future<Pass> purchasePass({required String userId, required PassType type}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final plan = kPassPlans.firstWhere(
      (p) => p.type == type,
      orElse: () => throw Exception('Unknown pass type: ${type.name}'),
    );

    final validity = switch (type) {
      PassType.daily => const Duration(hours: 24),
      PassType.monthly => const Duration(days: 30),
      PassType.annual => const Duration(days: 365),
      PassType.payAsYouGo => throw Exception('Pay-as-you-go is not a pass'),
    };

    final now = DateTime.now();
    final pass = Pass(
      passId: IdGenerator.pass(type.name),
      userId: userId,
      type: type,
      startDate: now,
      endDate: now.add(validity),
      price: plan.price,
      isActive: true,
    );

    // one pass per user: overwrite any existing one
    final existing = await getPassForUser(userId);
    if (existing != null) await _box.delete(existing.passId);
    await _box.put(pass.passId, PassDto().toJson(pass));

    final payment = Payment(
      paymentId: IdGenerator.payment(),
      userId: userId,
      type: PaymentType.passPurchase,
      amount: plan.price,
      createdAt: now,
      passId: pass.passId,
    );
    await _paymentRepo.savePayment(payment);

    await _notificationRepo.saveNotification(
      AppNotification(
        notificationId: IdGenerator.notification(),
        userId: userId,
        type: NotificationType.passPurchase,
        message: 'You purchased a ${type.name} pass for €${plan.price.toStringAsFixed(2)}.',
        sentAt: now,
        paymentId: payment.paymentId,
      ),
    );

    return pass;
  }

  @override
  Future<Pass?> getPassById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final raw = _box.get(id);
    if (raw == null) return null;
    return PassDto.fromJson(id, Map<String, dynamic>.from(raw as Map));
  }

  @override
  Future<Pass?> getPassForUser(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    for (final e in _box.values) {
      final map = Map<String, dynamic>.from(e as Map);
      if (map[PassDto.userIdKey] == userId) {
        return PassDto.fromJson(map[PassDto.passIdKey], map);
      }
    }
    return null;
  }
}
