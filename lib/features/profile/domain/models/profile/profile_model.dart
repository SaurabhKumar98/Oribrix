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
    final Map<String, dynamic> data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return ProfileModel(
      name: data['name']?.toString() ?? '',
      photo: data['photo']?.toString() ?? '',
      email: data['email']?.toString() ?? '',
      mobile: data['mobile']?.toString() ?? '',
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
