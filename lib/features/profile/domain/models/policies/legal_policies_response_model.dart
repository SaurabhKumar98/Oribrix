class LegalAndPoliciesResponseModel {
  final bool success;
  final String message;
  final LegalAndPoliciesData? data;

  const LegalAndPoliciesResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory LegalAndPoliciesResponseModel.fromJson(Map<String, dynamic> json) {
    return LegalAndPoliciesResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? LegalAndPoliciesData.fromJson(json['data'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'message': message, 'data': data?.toJson()};
  }
}

class LegalAndPoliciesData {
  final String id;
  final String slug;
  final String title;
  final String lastUpdated;
  final List<LegalAndPoliciesSectionModel> sections;
  final bool isActive;
  final String updatedAt;

  const LegalAndPoliciesData({
    required this.id,
    required this.slug,
    required this.title,
    required this.lastUpdated,
    required this.sections,
    required this.isActive,
    required this.updatedAt,
  });

  factory LegalAndPoliciesData.fromJson(Map<String, dynamic> json) {
    return LegalAndPoliciesData(
      id: json['_id'] ?? '',
      slug: json['slug'] ?? '',
      title: json['title'] ?? '',
      lastUpdated: json['lastUpdated'] ?? '',
      sections:
          (json['sections'] as List<dynamic>?)
              ?.map(
                (e) => LegalAndPoliciesSectionModel.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
      isActive: json['isActive'] ?? false,
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'slug': slug,
      'title': title,
      'lastUpdated': lastUpdated,
      'sections': sections.map((e) => e.toJson()).toList(),
      'isActive': isActive,
      'updatedAt': updatedAt,
    };
  }
}

class LegalAndPoliciesSectionModel {
  final String heading;
  final String content;
  final String? email;
  final String? phone;

  const LegalAndPoliciesSectionModel({
    required this.heading,
    required this.content,
    this.email,
    this.phone,
  });

  factory LegalAndPoliciesSectionModel.fromJson(Map<String, dynamic> json) {
    return LegalAndPoliciesSectionModel(
      heading: json['heading'] ?? '',
      content: json['content'] ?? '',
      email: json['email'],
      phone: json['phone'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'heading': heading,
      'content': content,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
    };
  }
}
