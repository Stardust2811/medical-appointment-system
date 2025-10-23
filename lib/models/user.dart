class User {
  final String username;
  final String password;
  final String role;
  final List<int> favoritesDoctorIds;
  final Map<String, dynamic> settings;

  User({
    required this.username,
    required this.password,
    required this.role,
    this.favoritesDoctorIds = const [],
    this.settings = const {},
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      username: json['username'],
      password: json['password'],
      role: json['role'],
      favoritesDoctorIds: List<int>.from(json['favoritesDoctorIds'] ?? []),
      settings: Map<String, dynamic>.from(json['settings'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
      'role': role,
      'favoritesDoctorIds': favoritesDoctorIds,
      'settings': settings,
    };
  }

  User copyWith({
    String? username,
    String? password,
    String? role,
    List<int>? favoritesDoctorIds,
    Map<String, dynamic>? settings,
  }) {
    return User(
      username: username ?? this.username,
      password: password ?? this.password,
      role: role ?? this.role,
      favoritesDoctorIds: favoritesDoctorIds ?? this.favoritesDoctorIds,
      settings: settings ?? this.settings,
    );
  }
}