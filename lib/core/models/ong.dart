class Ong {
  const Ong({
    required this.id,
    required this.name,
    required this.description,
    required this.causes,
    this.imageAsset = 'assets/image.png',
    this.verified = true,
    this.featured = false,
  });

  factory Ong.fromJson(Map<String, dynamic> json) {
    return Ong(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      causes: List<String>.from(json['causes'] as List),
      imageAsset: json['imageAsset'] as String? ?? 'assets/image.png',
      verified: json['verified'] as bool? ?? true,
      featured: json['featured'] as bool? ?? false,
    );
  }

  final String id;
  final String name;
  final String description;
  final List<String> causes;
  final String imageAsset;
  final bool verified;
  final bool featured;
}
