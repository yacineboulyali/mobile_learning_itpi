class UserModel {
  final String id;
  final String? nom;
  final String? prenom;
  final String? email;
  final String? role;
  final DateTime? dateInscription;
  final String? avatarUrl;

  const UserModel({
    required this.id,
    this.nom,
    this.prenom,
    this.email,
    this.role,
    this.dateInscription,
    this.avatarUrl,
  });

  String get name => "${prenom ?? ''} ${nom ?? ''}".trim();

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      nom: json['nom'] as String?,
      prenom: json['prenom'] as String?,
      email: json['email'] as String?,
      role: json['role'] as String? ?? 'ETUDIANT',
      dateInscription: json['date_inscription'] != null
          ? DateTime.parse(json['date_inscription'] as String)
          : null,
      avatarUrl: json['avatar_url'] as String? ?? json['avatar'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      // 'email': email, // Email is typically managed by Auth, but allowed here if needed
      'role': role,
      'avatar': avatarUrl,
    };
  }

  UserModel copyWith({
    String? id,
    String? nom,
    String? prenom,
    String? email,
    String? role,
    DateTime? dateInscription,
    String? avatarUrl,
  }) {
    return UserModel(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      email: email ?? this.email,
      role: role ?? this.role,
      dateInscription: dateInscription ?? this.dateInscription,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
