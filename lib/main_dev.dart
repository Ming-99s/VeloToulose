// Offline mode: everything is stored on the device (Hive), no backend needed.
//   flutter run -t lib/main_dev.dart
// To use the real backend instead, run lib/main_prod.dart.
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:velo_toulose/app_providers.dart';
import 'package:velo_toulose/main_common.dart';
import 'package:velo_toulose/repositories/local/pref_repository.dart';
import 'package:velo_toulose/repositories/mock/notification_repository_mock.dart';
import 'package:velo_toulose/repositories/mock/pass_repository_mock.dart';
import 'package:velo_toulose/repositories/mock/payment_repository_mock.dart';
import 'package:velo_toulose/repositories/mock/ride_repository_mock.dart';
import 'package:velo_toulose/repositories/mock/station_repository_mock.dart';
import 'package:velo_toulose/repositories/mock/user_repository_mock.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('users_box');
  await Hive.openBox('user_passes_box');
  await Hive.openBox('rides_box');
  await Hive.openBox('notifications_box');
  await Hive.openBox('payments_box');
  await Hive.openBox('stations_box');

  final prefRepo = PreferencesRepository();
  final stationRepo = StationRepositoryMock();
  final paymentRepo = PaymentRepositoryMock();
  final notifRepo = NotificationRepositoryMock();
  final passRepo = PassRepositoryMock(paymentRepo, notifRepo);
  final rideRepo = RideRepositoryMock(stationRepo, passRepo, paymentRepo, notifRepo);

  mainCommon(
    buildProviders(
      userRepository: UserRepositoryMock(),
      stationRepository: stationRepo,
      rideRepository: rideRepo,
      passRepository: passRepo,
      paymentRepository: paymentRepo,
      notificationRepository: notifRepo,
      preferencesRepository: prefRepo,
    ),
    onboardingDone: await prefRepo.isOnboardingDone(),
  );
}
