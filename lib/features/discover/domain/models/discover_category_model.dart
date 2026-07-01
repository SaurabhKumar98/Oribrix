class DiscoverCategoryModel {
  final String title;
  final String image;
  final bool isSelected;

  const DiscoverCategoryModel({
    required this.title,
    required this.image,
    this.isSelected = false,
  });

  factory DiscoverCategoryModel.fromJson(Map<String, dynamic> json) {
    return DiscoverCategoryModel(
      title: json['title'] ?? '',
      image: json['image'] ?? '',
      isSelected: json['isSelected'] ?? false,
    );
  }

  DiscoverCategoryModel copyWith({
    String? title,
    String? image,
    bool? isSelected,
  }) {
    return DiscoverCategoryModel(
      title: title ?? this.title,
      image: image ?? this.image,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}
