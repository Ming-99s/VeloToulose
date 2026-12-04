class Ride {
  final String rideId;
  final String userId;
  final String bikeId;
  final String startStationId;
  final String? endStationId; // null = ride still in progress
  final DateTime startTime;
  final DateTime? endTime; // null = ride still in progress

  /// True if the unlock fee was waived because the user had a valid pass.
  final bool hadPassAtStart;

  /// Total cost as calculated by the server. Null for rides from the offline mock.
  final double? serverCost;

  static const int freeMinutes = 30;
  static const double unlockFee = 2.50;
  static const double overtimeRatePerMinute = 0.05;

  const Ride({
    required this.rideId,
    required this.userId,
    required this.bikeId,
    required this.startStationId,
    this.endStationId,
    required this.startTime,
    this.endTime,
    this.hadPassAtStart = false,
    this.serverCost,
  });

  // Derived — duration in minute
  int get duration {
    final end = endTime ?? DateTime.now();
    return end.difference(startTime).inMinutes;
  }

  bool isOvertime() => duration > freeMinutes;

  int get overtimeMinutes => isOvertime() ? duration - freeMinutes : 0;

  // Overtime charge only (€0.05/min after 30 min). Applies with or without a pass.
  double get overtimeCost => calculateCost(hasPass: true);

  /// What the ride costs in total: the server's figure when there is one.
  double get totalCost => serverCost ?? calculateCost(hasPass: hadPassAtStart);

  /// Local version of the server's pricing, used by the offline mock and for
  /// the live timer display.
  double calculateCost({bool hasPass = false}) {
    double total = hasPass ? 0.0 : unlockFee;
    total += overtimeMinutes * overtimeRatePerMinute;
    return (total * 100).roundToDouble() / 100;
  }

  bool get isInProgress => endTime == null;

  Ride copyWith({
    String? rideId,
    String? userId,
    String? bikeId,
    String? startStationId,
    String? endStationId,
    DateTime? startTime,
    DateTime? endTime,
    bool? hadPassAtStart,
    double? serverCost,
  }) {
    return Ride(
      rideId: rideId ?? this.rideId,
      userId: userId ?? this.userId,
      bikeId: bikeId ?? this.bikeId,
      startStationId: startStationId ?? this.startStationId,
      endStationId: endStationId ?? this.endStationId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      hadPassAtStart: hadPassAtStart ?? this.hadPassAtStart,
      serverCost: serverCost ?? this.serverCost,
    );
  }
}
