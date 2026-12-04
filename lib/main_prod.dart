// Backend mode: all data and calculations come from the Node.js API in backend/.
//   1. cd backend && npm run dev
//   2. flutter run -t lib/main_prod.dart
// On a real phone, point it at your computer's IP:
//   flutter run -t lib/main_prod.dart --dart-define=API_BASE_URL=http://192.168.1.20:3000/api
import 'package:flutter/material.dart';
import 'package:velo_toulose/app_providers.dart';
import 'package:velo_toulose/core/network/api_client.dart';
import 'package:velo_toulose/main_common.dart';
import 'package:velo_toulose/repositories/api/notification_repository_api.dart';
import 'package:velo_toulose/repositories/api/pass_repository_api.dart';
import 'package:velo_toulose/repositories/api/payment_repository_api.dart';
import 'package:velo_toulose/repositories/api/ride_repository_api.dart';
import 'package:velo_toulose/repositories/api/station_repository_api.dart';
import 'package:velo_toulose/repositories/api/user_repository_api.dart';
import 'package:velo_toulose/repositories/local/pref_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefRepo = PreferencesRepository();
  final api = ApiClient(preferences: prefRepo);
  debugPrint('Using backend at ${api.baseUrl}');

  mainCommon(
    buildProviders(
      userRepository: UserRepositoryApi(api),
      stationRepository: StationRepositoryApi(api),
      rideRepository: RideRepositoryApi(api),
      passRepository: PassRepositoryApi(api),
      paymentRepository: PaymentRepositoryApi(api),
      notificationRepository: NotificationRepositoryApi(api),
      preferencesRepository: prefRepo,
    ),
    onboardingDone: await prefRepo.isOnboardingDone(),
  );
}
