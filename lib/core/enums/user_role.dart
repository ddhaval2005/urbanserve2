enum UserRole {
  user,
  provider;

  String get displayName {
    switch (this) {
      case UserRole.user:
        return 'User';
      case UserRole.provider:
        return 'Service Provider';
    }
  }

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (e) => e.name == value,
      orElse: () => UserRole.user,
    );
  }
}
