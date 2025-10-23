class Doctor {
  final int id;
  final String name;
  final String specialty;
  final String description;
  final String imageUrl;
  bool isFavorite;

  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.description,
    required this.imageUrl,
    this.isFavorite = false,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['id'],
      name: json['name'],
      specialty: json['specialty'],
      description: json['description'],
      imageUrl: json['imageUrl'] ?? '',
      isFavorite: json['isFavorite'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'specialty': specialty,
      'description': description,
      'imageUrl': imageUrl,
      'isFavorite': isFavorite,
    };
  }

  Doctor copyWith({
    int? id,
    String? name,
    String? specialty,
    String? description,
    String? imageUrl,
    bool? isFavorite,
  }) {
    return Doctor(
      id: id ?? this.id,
      name: name ?? this.name,
      specialty: specialty ?? this.specialty,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}