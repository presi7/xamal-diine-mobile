class ServiceModel {
  final int id;
  final String name;
  final String slug;

  ServiceModel({required this.id, required this.name, required this.slug});

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
    );
  }
}
