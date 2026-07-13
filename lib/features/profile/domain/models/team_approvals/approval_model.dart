import 'package:equatable/equatable.dart';

class ApprovalModel extends Equatable {
  final String id;
  final String title;
  final String raisedBy;
  final String time;
  final String amount;

  const ApprovalModel({
    required this.id,
    required this.title,
    required this.raisedBy,
    required this.time,
    required this.amount,
  });

  @override
  List<Object?> get props => [id, title, raisedBy, time, amount];
}
