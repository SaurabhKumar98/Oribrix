import 'package:equatable/equatable.dart';

class MemberModel extends Equatable {
  final String name;
  final String role;
  final String email;
  final String permission;
  final String initials;

  const MemberModel({
    required this.name,
    required this.role,
    required this.email,
    required this.permission,
    required this.initials,
  });

  @override
  List<Object?> get props => [name, role, email, permission, initials];
}
