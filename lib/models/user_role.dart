enum UserRole { customer, rider, car, truck }

extension UserRoleX on UserRole {
  String get label => switch (this) {
        UserRole.customer => 'Customer',
        UserRole.rider => 'Rider (Bike)',
        UserRole.car => 'Car Driver',
        UserRole.truck => 'Truck Driver',
      };

  /// Stored in AppController.acctType (the dashboard reads this).
  String get apiValue => name;

  bool get isDriver => this != UserRole.customer;

  /// Backend `role`: 'customer' | 'driver'
  String get backendRole => isDriver ? 'driver' : 'customer';

  /// Backend `vehicleType`: 'rider' | 'car' | 'truck' (null for customers)
  String? get backendVehicleType => switch (this) {
        UserRole.customer => null,
        UserRole.rider => 'rider',
        UserRole.car => 'car',
        UserRole.truck => 'truck',
      };

  static UserRole fromApi(String? v) {
    for (final r in UserRole.values) {
      if (r.apiValue == v) return r;
    }
    return UserRole.customer;
  }

  /// Maps the login response (role + vehicleType) to the app role.
  static UserRole fromBackend(String? role, String? vehicleType) {
    if (role != 'driver') return UserRole.customer;
    return switch (vehicleType) {
      'truck' => UserRole.truck,
      'car' => UserRole.car,
      _ => UserRole.rider,
    };
  }
}