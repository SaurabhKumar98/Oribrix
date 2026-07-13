import 'package:equatable/equatable.dart';

class AddressModel extends Equatable {
  final String type;
  final String title;
  final String address;
  final String tag;
  final bool isDefault;
  const AddressModel({
    required this.type,
    required this.title,
    required this.address,
    required this.tag,
    required this.isDefault,
  });
  @override
  List<Object?> get props => [type, title, address, tag, isDefault];
}
