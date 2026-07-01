import 'package:equatable/equatable.dart';

class SiteModel extends Equatable {
  final String siteName;
  final String location;
  final String pincode;

  const SiteModel({this.siteName = '', this.location = '', this.pincode = ''});

  SiteModel copyWith({String? siteName, String? location, String? pincode}) {
    return SiteModel(
      siteName: siteName ?? this.siteName,
      location: location ?? this.location,
      pincode: pincode ?? this.pincode,
    );
  }

  Map<String, dynamic> toJson() {
    return {'site_name': siteName, 'location': location, 'pincode': pincode};
  }

  @override
  List<Object?> get props => [siteName, location, pincode];
}
