class OustazProfileModel {
  final int id;
  final String firstName;
  final String lastName;
  final String? address;
  final String? city;
  final String? description;
  final String? photoUrl;
  final String? phone;

  OustazProfileModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.address,
    this.city,
    this.description,
    this.photoUrl,
    this.phone,
  });

  factory OustazProfileModel.fromJson(Map<String, dynamic> json) {
    return OustazProfileModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      address: json['address'] as String?,
      city: json['city'] as String?,
      description: json['description'] as String?,
      photoUrl: json['photo_url'] as String?,
      phone: json['phone'] as String?,
    );
  }
}
