class ProjectSiteModel {
  final String siteId;
  final String siteName;
  final String siteAddress;
  final String pincode;
  final int members;

  const ProjectSiteModel({
    required this.siteId,
    required this.siteName,
    required this.siteAddress,
    required this.pincode,
    required this.members,
  });

  factory ProjectSiteModel.fromJson(Map<String, dynamic> json) {
    return ProjectSiteModel(
      siteId: json['siteId']?.toString() ?? '',
      siteName: json['siteName']?.toString() ?? '',
      siteAddress: json['siteAddress']?.toString() ?? '',
      pincode: json['pincode']?.toString() ?? '',
      members: json['members'] is int
          ? json['members']
          : int.tryParse(json['members'].toString()) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'siteId': siteId,
      'siteName': siteName,
      'siteAddress': siteAddress,
      'pincode': pincode,
      'members': members,
    };
  }

  ProjectSiteModel copyWith({
    String? siteId,
    String? siteName,
    String? siteAddress,
    String? pincode,
    int? members,
  }) {
    return ProjectSiteModel(
      siteId: siteId ?? this.siteId,
      siteName: siteName ?? this.siteName,
      siteAddress: siteAddress ?? this.siteAddress,
      pincode: pincode ?? this.pincode,
      members: members ?? this.members,
    );
  }
}
