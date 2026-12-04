import 'package:hive_flutter/hive_flutter.dart';
import 'package:latlong2/latlong.dart';
import 'package:velo_toulose/dtos/slot_dto.dart';
import 'package:velo_toulose/dtos/station_dto.dart';
import 'package:velo_toulose/models/bike.dart';
import 'package:velo_toulose/models/station.dart';
import 'package:velo_toulose/models/slot.dart';
import 'package:velo_toulose/repositories/abstract/station_repostiory.dart';

/// Stations are persisted in Hive so bike positions stay consistent with the
/// rides stored in `rides_box` across app restarts.
class StationRepositoryMock implements StationRepostiory {
  static const _boxName = 'stations_box';

  // Always safe since box is opened in main() before this is used
  Box get _box => Hive.box(_boxName);

  late final List<Station> _stations;

  StationRepositoryMock() {
    if (_box.isEmpty) {
      // first launch: seed the default stations
      _stations = _seedStations();
      for (final station in _stations) {
        _saveStation(station);
      }
    } else {
      _stations = _loadFromBox();
    }
  }

  List<Station> _seedStations() {
    return [
      Station(
        stationId: '1',
        name: 'Central Station',
        location: const LatLng(11.492046, 104.943556),
        slots: _buildSlots(stationId: '1', total: 10, occupied: 5),
      ),
      Station(
        stationId: '2',
        name: 'River Park',
        location: const LatLng(11.5530, 104.9250),
        slots: _buildSlots(stationId: '2', total: 8, occupied: 2),
      ),
      Station(
        stationId: '3',
        name: 'Night Market',
        location: const LatLng(11.5580, 104.9350),
        slots: _buildSlots(stationId: '3', total: 6, occupied: 0),
      ),
    ];
  }

  List<Slot> _buildSlots({
    required String stationId,
    required int total,
    required int occupied,
  }) {
    return List.generate(total, (i) {
      final hasBike = i < occupied;
      final slotNumber = i + 1;
      return Slot(
        slotId: '${stationId}_slot_$slotNumber',
        stationId: stationId,
        bikeId: hasBike ? 'bike_${stationId}_$slotNumber' : null,
      );
    });
  }

  // Slots are stored as a list (not a map) to keep their order.
  Future<void> _saveStation(Station station) {
    return _box.put(station.stationId, {
      ...StationDto.toJson(station),
      'slots': [
        for (final slot in station.slots)
          {'slotId': slot.slotId, ...SlotDto.toJson(slot)},
      ],
    });
  }

  List<Station> _loadFromBox() {
    return _box.keys.map((key) {
      final map = Map<String, dynamic>.from(_box.get(key) as Map);
      final slots = (map['slots'] as List).map((raw) {
        final slotMap = Map<String, dynamic>.from(raw as Map);
        return SlotDto.fromJson(slotMap['slotId'] as String, slotMap);
      }).toList();
      return StationDto.fromJson(key as String, map, slots);
    }).toList();
  }

  Station _getStation(String stationId) =>
      _stations.firstWhere((s) => s.stationId == stationId);

  /// Mock-only: on the backend this happens on the server.
  Future<void> removeBikeFromStation(String stationId, String bikeId) async {
    final station = _getStation(stationId);
    final idx = _stations.indexOf(station);

    // update slot — free it
    final updatedSlots = station.slots.map((slot) {
      if (slot.bikeId == bikeId) {
        return slot.copyWith(clearBike: true);
      }
      return slot;
    }).toList();

    _stations[idx] = station.copyWith(slots: updatedSlots);
    await _saveStation(_stations[idx]);
  }

  /// Mock-only: on the backend this happens on the server.
  Future<void> addBikeToStation(String stationId, String bikeId) async {
    final station = _getStation(stationId);
    final idx = _stations.indexOf(station);
    bool placed = false;

    // occupy first free slot
    final updatedSlots = station.slots.map((slot) {
      if (!placed && slot.isEmpty) {
        placed = true;
        return slot.copyWith(bikeId: bikeId);
      }
      return slot;
    }).toList();

    _stations[idx] = station.copyWith(slots: updatedSlots);
    await _saveStation(_stations[idx]);
  }

  @override
  Future<List<Slot>> loadSlotsByStation(String stationId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _getStation(stationId).slots;
  }

  @override
  Future<List<Bike>> loadBikesByStation(String stationId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    // bikes are derived from occupied slots — no separate registry to sync
    return _getStation(stationId).slots
        .where((s) => s.isOccupied)
        .map((s) => Bike(bikeId: s.bikeId!, slotId: s.slotId))
        .toList();
  }

  @override
  Future<List<Station>> loadStations() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _stations;
  }
}
