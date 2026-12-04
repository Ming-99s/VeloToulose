enum PassType {
  payAsYouGo,
  daily,
  monthly,
  annual;

  static PassType fromString(String value) {
    // Passes saved before the rename were stored as 'weekly'.
    if (value == 'weekly') return PassType.monthly;
    return PassType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => PassType.payAsYouGo,
    );
  }

  String toJson() => name;
}


