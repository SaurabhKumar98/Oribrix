import 'package:equatable/equatable.dart';

class SiteNameModel extends Equatable {
  final String id;
  final String siteName;

  const SiteNameModel({required this.id, required this.siteName});

  factory SiteNameModel.fromJson(Map<String, dynamic> json) {
    return SiteNameModel(
      id: _siteId(json),
      siteName: json['siteName']?.toString() ?? '',
    );
  }

  static String _siteId(Map<String, dynamic> json) {
    for (final key in ['_id', 'id', 'siteId']) {
      final value = json[key]?.toString().trim() ?? '';
      if (value.isNotEmpty) return value;
    }
    return '';
  }

  @override
  List<Object?> get props => [id, siteName];
}
