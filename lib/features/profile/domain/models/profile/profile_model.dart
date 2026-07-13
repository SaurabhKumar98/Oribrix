class ProfileModel {
  final String name;
  final String photo;
  final String email;
  final String mobile;

  const ProfileModel({
    required this.name,
    required this.photo,
    required this.email,
    required this.mobile,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      name: json['name'] ?? '',
      photo: json['photo'] ?? '',
      email: json['email'] ?? '',
      mobile: json['mobile'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'photo': photo, 'email': email, 'mobile': mobile};
  }

  ProfileModel copyWith({
    String? name,
    String? photo,
    String? email,
    String? mobile,
  }) {
    return ProfileModel(
      name: name ?? this.name,
      photo: photo ?? this.photo,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
    );
  }
}
