import 'package:equatable/equatable.dart';

class SiteNameModel extends Equatable {
  final String id;
  final String siteName;

  const SiteNameModel({required this.id, required this.siteName});

  factory SiteNameModel.fromJson(Map<String, dynamic> json) {
    return SiteNameModel(
      id: json['_id'] ?? '',
      siteName: json['siteName'] ?? '',
    );
  }

  @override
  List<Object?> get props => [id, siteName];
}
