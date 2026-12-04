import 'package:provider/provider.dart';
import 'package:velo_toulose/features/auth/viewmodel/auth_view_model.dart';
import 'package:velo_toulose/features/booking/viewmodel/pass_viewmode.dart';
import 'package:velo_toulose/features/booking/viewmodel/user_pass_viewmodel.dart';
import 'package:velo_toulose/features/map/viewmodel/map_view_model.dart';
import 'package:velo_toulose/features/notification/viewmodel/notification_view_model.dart';
import 'package:velo_toulose/features/ride/viewmodel/ride_view_model.dart';
import 'package:velo_toulose/repositories/abstract/notification_repository.dart';
import 'package:velo_toulose/repositories/abstract/pass_repository.dart';
import 'package:velo_toulose/repositories/abstract/payment_repository.dart';
import 'package:velo_toulose/repositories/abstract/ride_repository.dart';
import 'package:velo_toulose/repositories/abstract/station_repostiory.dart';
import 'package:velo_toulose/repositories/abstract/user_repository.dart';
import 'package:velo_toulose/repositories/local/pref_repository.dart';

/// The same providers for both entry points; only the repositories differ:
/// main_prod.dart passes the API (backend) ones, main_dev.dart the offline mocks.
///
/// Order matters: a ViewModel can only read the ones listed above it.
List<InheritedProvider> buildProviders({
  required UserRepository userRepository,
  required StationRepostiory stationRepository,
  required RideRepository rideRepository,
  required PassRepository passRepository,
  required PaymentRepository paymentRepository,
  required NotificationRepository notificationRepository,
  required PreferencesRepository preferencesRepository,
}) {
  return [
    Provider<PassRepository>(create: (_) => passRepository),
    Provider<StationRepostiory>(create: (_) => stationRepository),
    Provider<UserRepository>(create: (_) => userRepository),
    Provider<PreferencesRepository>(create: (_) => preferencesRepository),
    Provider<RideRepository>(create: (_) => rideRepository),
    Provider<NotificationRepository>(create: (_) => notificationRepository),
    Provider<PaymentRepository>(create: (_) => paymentRepository),

    ChangeNotifierProvider<UserPassViewModel>(
      create: (_) => UserPassViewModel(passRepository: passRepository),
    ),
    ChangeNotifierProvider<PassViewModel>(
      create: (_) => PassViewModel(passRepository: passRepository),
    ),
    ChangeNotifierProvider<NotificationViewModel>(
      create: (_) => NotificationViewModel(notificationRepository, paymentRepository),
    ),
    ChangeNotifierProvider<AuthViewModel>(
      create: (context) => AuthViewModel(
        userRepository: userRepository,
        userPassViewModel: context.read<UserPassViewModel>(),
        notificationViewModel: context.read<NotificationViewModel>(),
        preferencesRepository: preferencesRepository,
      ),
    ),
    ChangeNotifierProvider<MapViewModel>(
      create: (_) => MapViewModel(stationRepository),
    ),
    ChangeNotifierProvider<RideViewModel>(
      create: (context) => RideViewModel(
        rideRepository,
        context.read<MapViewModel>(),
        context.read<AuthViewModel>(),
      ),
    ),
  ];
}
