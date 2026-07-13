class DiscoverCategoryModel {
  final String title;
  final String image;
  final String selectedImage;
  final bool isSelected;

  const DiscoverCategoryModel({
    required this.title,
    required this.image,
    this.isSelected = false,
    required this.selectedImage,
  });

  factory DiscoverCategoryModel.fromJson(Map<String, dynamic> json) {
    return DiscoverCategoryModel(
      title: json['title'] ?? '',
      image: json['image'] ?? '',
      selectedImage: json['selectedImage'] ?? '',
      isSelected: json['isSelected'] ?? false,
    );
  }

  DiscoverCategoryModel copyWith({
    String? title,
    String? image,
    String? selectedImage,
    bool? isSelected,
  }) {
    return DiscoverCategoryModel(
      title: title ?? this.title,
      image: image ?? this.image,
      selectedImage: selectedImage ?? this.selectedImage,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}
