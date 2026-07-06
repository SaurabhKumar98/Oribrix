import 'package:equatable/equatable.dart';

class HomeState extends Equatable {
  final List<HomeCategoryModel> categories;

  const HomeState({this.categories = const []});

  HomeState copyWith({List<HomeCategoryModel>? categories}) {
    return HomeState(categories: categories ?? this.categories);
  }

  @override
  List<Object?> get props => [categories];
}

class HomeCategoryModel extends Equatable {
  final String title;
  final int brands;
  final String image;
  final String selectedImage;

  const HomeCategoryModel({
    required this.title,
    required this.brands,
    required this.image,
    required this.selectedImage,
  });

  @override
  List<Object?> get props => [title, brands, image, selectedImage];
}
