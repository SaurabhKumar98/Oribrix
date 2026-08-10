class SplashVideoResponseModel {
  final bool success;
  final String message;
  final SplashVideoModel data;

  const SplashVideoResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory SplashVideoResponseModel.fromJson(Map<String, dynamic> json) {
    return SplashVideoResponseModel(
      success: json["success"] ?? false,
      message: json["message"] ?? "",
      data: SplashVideoModel.fromJson(json["data"] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {"success": success, "message": message, "data": data.toJson()};
  }
}

class SplashVideoModel {
  final String id;
  final String title;
  final String videoUrl;
  final String thumbnailUrl;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const SplashVideoModel({
    required this.id,
    required this.title,
    required this.videoUrl,
    required this.thumbnailUrl,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory SplashVideoModel.fromJson(Map<String, dynamic> json) {
    return SplashVideoModel(
      id: json["_id"] ?? "",
      title: json["title"] ?? "",
      videoUrl: json["videoUrl"] ?? "",
      thumbnailUrl: json["thumbnailUrl"] ?? "",
      isActive: json["isActive"] ?? false,
      createdAt: json["createdAt"] != null
          ? DateTime.tryParse(json["createdAt"])
          : null,
      updatedAt: json["updatedAt"] != null
          ? DateTime.tryParse(json["updatedAt"])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "title": title,
      "videoUrl": videoUrl,
      "thumbnailUrl": thumbnailUrl,
      "isActive": isActive,
      "createdAt": createdAt?.toIso8601String(),
      "updatedAt": updatedAt?.toIso8601String(),
    };
  }
}
