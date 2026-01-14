class User {
  final int? id;
  final String fullName;
  final String email;
  final String password;
  final int role; 
  final int? storeId;
  final String? profileImagePath; 

  User({
    this.id,
    required this.fullName,
    required this.email,
    required this.password,
    required this.role,
    this.storeId,
    this.profileImagePath,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      fullName: map['fullName'],
      email: map['email'],
      password: map['password'],
      role: map['role'],
      storeId: map['storeId'],
      profileImagePath: map['profileImagePath'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'password': password,
      'role': role,
      'storeId': storeId,
      'profileImagePath': profileImagePath,
    };
  }
  User copyWith({
    int? id,
    String? fullName,
    String? email,
    String? password,
    int? role,
    int? storeId,
    String? profileImagePath,
  }) {
    return User(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      storeId: storeId ?? this.storeId,
      profileImagePath: profileImagePath ?? this.profileImagePath,
    );
  }
}