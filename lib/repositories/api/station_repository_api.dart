import 'package:velo_toulose/core/network/api_client.dart';
import 'package:velo_toulose/dtos/bike_dto.dart';
import 'package:velo_toulose/dtos/slot_dto.dart';
import 'package:velo_toulose/dtos/station_dto.dart';
import 'package:velo_toulose/models/bike.dart';
import 'package:velo_toulose/models/slot.dart';
import 'package:velo_toulose/models/station.dart';
import 'package:velo_toulose/repositories/abstract/station_repostiory.dart';

class StationRepositoryApi implements StationRepostiory {
  StationRepositoryApi(this._api);
  final ApiClient _api;

  Slot _slot(dynamic json) {
    final map = json as Map<String, dynamic>;
    return SlotDto.fromJson(map['slotId'] as String, map);
  }

  @override
  Future<List<Station>> loadStations() async {
    final list = await _api.get('/stations') as List;
    return list.map((json) {
      final map = json as Map<String, dynamic>;
      final slots = (map['slots'] as List).map(_slot).toList();
      return StationDto.fromJson(map['stationId'] as String, map, slots);
    }).toList();
  }

  @override
  Future<List<Bike>> loadBikesByStation(String stationId) async {
    final list = await _api.get('/stations/${Uri.encodeComponent(stationId)}/bikes') as List;
    return list.map((json) {
      final map = json as Map<String, dynamic>;
      return BikeDto.fromJson(map['bikeId'] as String, map);
    }).toList();
  }

  @override
  Future<List<Slot>> loadSlotsByStation(String stationId) async {
    final list = await _api.get('/stations/${Uri.encodeComponent(stationId)}/slots') as List;
    return list.map(_slot).toList();
  }
}
