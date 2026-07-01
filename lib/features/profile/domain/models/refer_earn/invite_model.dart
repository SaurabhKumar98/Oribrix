import 'package:equatable/equatable.dart';

class InviteModel extends Equatable {
  final String name;
  final String subtitle;
  final String amount;
  final String initials;
  final int color;

  const InviteModel({
    required this.name,
    required this.subtitle,
    required this.amount,
    required this.initials,
    required this.color,
  });

  @override
  List<Object?> get props => [name, subtitle, amount, initials, color];
}
