import 'package:velo_toulose/models/bike.dart';
import 'package:velo_toulose/models/slot.dart';
import 'package:velo_toulose/models/station.dart';

/// Read-only for the app. Bikes are moved by the server when a ride starts or ends.
abstract class StationRepostiory {
  Future<List<Station>> loadStations();
  Future<List<Bike>> loadBikesByStation(String stationId);
  Future<List<Slot>> loadSlotsByStation(String stationId);
}
