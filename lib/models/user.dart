class User {
  final String id;
  final String email;
  final String displayName;
  final String photoUrl;
  final bool emailVerified;
  final DateTime createdAt;
  final Map<String, dynamic> preferences;

  User({
    required this.id,
    required this.email,
    this.displayName = '',
    this.photoUrl = '',
    this.emailVerified = false,
    DateTime? createdAt,
    Map<String, dynamic>? preferences,
  }) : this.createdAt = createdAt ?? DateTime.now(),
       this.preferences = preferences ?? {};

  factory User.fromFirebase(dynamic firebaseUser) {
    return User(
      id: firebaseUser.uid ?? '',
      email: firebaseUser.email ?? '',
      displayName: firebaseUser.displayName ?? '',
      photoUrl: firebaseUser.photoURL ?? '',
      emailVerified: firebaseUser.emailVerified ?? false,
      createdAt: DateTime.now(),
    );
  }

  User copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    bool? emailVerified,
    DateTime? createdAt,
    Map<String, dynamic>? preferences,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      emailVerified: emailVerified ?? this.emailVerified,
      createdAt: createdAt ?? this.createdAt,
      preferences: preferences ?? Map.from(this.preferences),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'emailVerified': emailVerified,
      'createdAt': createdAt.toIso8601String(),
      'preferences': preferences,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      displayName: json['displayName'] ?? '',
      photoUrl: json['photoUrl'] ?? '',
      emailVerified: json['emailVerified'] ?? false,
      createdAt:
          json['createdAt'] != null
              ? DateTime.parse(json['createdAt'])
              : DateTime.now(),
      preferences: json['preferences'] ?? {},
    );
  }
}
