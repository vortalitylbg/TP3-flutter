class Usr {
  final int? id;
  final String? email;
  final String? nom;
  final String? prenom;
  final String? role;

  const Usr({this.id, this.email, this.nom, this.prenom, this.role});

  factory Usr.fromJson(Map<String, dynamic> json) {
    return Usr(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      email: json['email']?.toString(),
      nom: json['nom']?.toString() ?? json['name']?.toString(),
      prenom: json['prenom']?.toString() ?? json['first_name']?.toString(),
      role: json['role']?.toString() ?? json['profil']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'nom': nom,
      'prenom': prenom,
      'role': role,
    };
  }
}
