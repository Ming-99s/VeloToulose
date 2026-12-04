import 'package:hive_flutter/hive_flutter.dart';
import 'package:velo_toulose/core/enum/notification_type.dart';
import 'package:velo_toulose/core/enum/payment_type.dart';
import 'package:velo_toulose/core/utils/id_generator.dart';
import 'package:velo_toulose/dtos/ride_dto.dart';
import 'package:velo_toulose/models/notification.dart';
import 'package:velo_toulose/models/payment.dart';
import 'package:velo_toulose/models/ride.dart';
import 'package:velo_toulose/repositories/abstract/ride_repository.dart';
import 'package:velo_toulose/repositories/mock/notification_repository_mock.dart';
import 'package:velo_toulose/repositories/mock/pass_repository_mock.dart';
import 'package:velo_toulose/repositories/mock/payment_repository_mock.dart';
import 'package:velo_toulose/repositories/mock/station_repository_mock.dart';

/// Offline stand-in for the backend's ride logic (backend/src/services/ride.service.js).
class RideRepositoryMock implements RideRepository {
  RideRepositoryMock(
    this._stationRepo,
    this._passRepo,
    this._paymentRepo,
    this._notificationRepo,
  );

  Box get _box => Hive.box('rides_box');

  final StationRepositoryMock _stationRepo;
  final PassRepositoryMock _passRepo;
  final PaymentRepositoryMock _paymentRepo;
  final NotificationRepositoryMock _notificationRepo;

  @override
  Future<Ride> startRide({
    required String userId,
    required String bikeId,
    required String startStationId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (await getActiveRide(userId) != null) {
      throw Exception('You already have a ride in progress');
    }
    final hasPass = (await _passRepo.getPassForUser(userId))?.isValid() ?? false;

    await _stationRepo.removeBikeFromStation(startStationId, bikeId);
    final ride = Ride(
      rideId: IdGenerator.ride(),
      userId: userId,
      bikeId: bikeId,
      startStationId: startStationId,
      startTime: DateTime.now(),
      hadPassAtStart: hasPass,
    );
    await _box.put(ride.rideId, RideDto().toJson(ride));

    if (!hasPass) {
      final payment = Payment(
        paymentId: IdGenerator.payment(),
        userId: userId,
        type: PaymentType.unlockFee,
        amount: Ride.unlockFee,
        createdAt: DateTime.now(),
        rideId: ride.rideId,
      );
      await _paymentRepo.savePayment(payment);
      await _notificationRepo.saveNotification(
        AppNotification(
          notificationId: IdGenerator.notification(),
          userId: userId,
          type: NotificationType.unlockFee,
          message: 'Unlock fee of €${payment.amount.toStringAsFixed(2)} charged. Enjoy your ride!',
          sentAt: DateTime.now(),
          rideId: ride.rideId,
          paymentId: payment.paymentId,
        ),
      );
    }
    return ride;
  }

  @override
  Future<Ride> endRide(String rideId, String endStationId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final raw = _box.get(rideId);
    if (raw == null) throw Exception('No active ride found');
    final map = Map<String, dynamic>.from(raw as Map);
    final ride = RideDto.fromJson(map[RideDto.rideId], map);
    if (!ride.isInProgress) throw Exception('This ride has already ended');

    await _stationRepo.addBikeToStation(endStationId, ride.bikeId);
    final ended = ride.copyWith(
      endStationId: endStationId,
      endTime: DateTime.now(),
    );
    await _box.put(rideId, RideDto().toJson(ended));

    // Overtime is charged with or without a pass.
    Payment? payment;
    if (ended.isOvertime()) {
      payment = Payment(
        paymentId: IdGenerator.payment(),
        userId: ended.userId,
        type: PaymentType.overtimeFee,
        amount: ended.overtimeCost,
        createdAt: DateTime.now(),
        rideId: ended.rideId,
      );
      await _paymentRepo.savePayment(payment);
    }

    final String message;
    if (ended.isOvertime()) {
      message =
          'Ride completed in ${ended.duration}min. Overtime: ${ended.overtimeMinutes}min x €0.05 = €${ended.overtimeCost.toStringAsFixed(2)}';
    } else if (ended.hadPassAtStart) {
      message = 'Ride completed in ${ended.duration}min. Covered by your pass!';
    } else {
      message = 'Ride completed in ${ended.duration}min. No overtime charge.';
    }
    await _notificationRepo.saveNotification(
      AppNotification(
        notificationId: IdGenerator.notification(),
        userId: ended.userId,
        type: NotificationType.rideReceipt,
        message: message,
        sentAt: DateTime.now(),
        rideId: ended.rideId,
        paymentId: payment?.paymentId,
      ),
    );

    return ended;
  }

  @override
  Future<Ride?> getRideById(String rideId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final raw = _box.get(rideId);
    if (raw == null) return null;

    final map = Map<String, dynamic>.from(raw as Map);
    return RideDto.fromJson(map[RideDto.rideId], map);
  }

  @override
  Future<Ride?> getActiveRide(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    for (final e in _box.values) {
      final map = Map<String, dynamic>.from(e as Map);
      if (map[RideDto.userIdKey] == userId && map[RideDto.endTimeKey] == null) {
        return RideDto.fromJson(map[RideDto.rideId], map);
      }
    }
    return null;
  }
}
