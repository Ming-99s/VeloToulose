import 'package:velo_toulose/core/network/api_client.dart';
import 'package:velo_toulose/dtos/ride_dto.dart';
import 'package:velo_toulose/models/ride.dart';
import 'package:velo_toulose/repositories/abstract/ride_repository.dart';

class RideRepositoryApi implements RideRepository {
  RideRepositoryApi(this._api);
  final ApiClient _api;

  Ride _ride(dynamic json) {
    final map = json as Map<String, dynamic>;
    return RideDto.fromJson(map[RideDto.rideId] as String, map);
  }

  /// The server takes the bike, charges the unlock fee (unless the user has a
  /// pass) and creates the notification. [userId] comes from the login token.
  @override
  Future<Ride> startRide({
    required String userId,
    required String bikeId,
    required String startStationId,
  }) async {
    final res = await _api.post('/rides/start', {
      'bikeId': bikeId,
      'stationId': startStationId,
    }) as Map<String, dynamic>;
    return _ride(res['ride']);
  }

  /// The server returns the bike, calculates the cost and charges overtime.
  @override
  Future<Ride> endRide(String rideId, String endStationId) async {
    final res = await _api.post(
      '/rides/${Uri.encodeComponent(rideId)}/end',
      {'stationId': endStationId},
    ) as Map<String, dynamic>;
    return _ride(res['ride']);
  }

  @override
  Future<Ride?> getActiveRide(String userId) async {
    final json = await _api.get('/rides/active');
    return json == null ? null : _ride(json);
  }

  @override
  Future<Ride?> getRideById(String rideId) async {
    try {
      return _ride(await _api.get('/rides/${Uri.encodeComponent(rideId)}'));
    } on ApiException catch (e) {
      if (e.isNotFound) return null;
      rethrow;
    }
  }
}
