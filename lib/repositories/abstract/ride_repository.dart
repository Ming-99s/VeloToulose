import 'package:velo_toulose/models/ride.dart';

/// Starting a ride charges the unlock fee and ending it charges overtime.
/// Both are done by the server (or the mock), never by the app.
abstract class RideRepository {
  Future<Ride> startRide({
    required String userId,
    required String bikeId,
    required String startStationId,
  });

  Future<Ride> endRide(String rideId, String endStationId);

  Future<Ride?> getActiveRide(String userId);

  Future<Ride?> getRideById(String rideId);
}
