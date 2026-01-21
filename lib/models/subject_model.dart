class Subject {
  final int id;
  final String code;
  final String name;
  final String? description;

  const Subject({
    required this.id,
    required this.code,
    required this.name,
    this.description,
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'] as int,
      code: json['code_matiere'] as String,
      name: json['nom_matiere'] as String,
      description: json['description'] as String?,
    );
  }
}
