import 'package:equatable/equatable.dart';

class RfqRequestModel extends Equatable {
  final String item;
  final String quantity;
  final String needBy;
  final String deliverTo;

  const RfqRequestModel({
    required this.item,
    required this.quantity,
    required this.needBy,
    required this.deliverTo,
  });

  @override
  List<Object?> get props => [item, quantity, needBy, deliverTo];
}
