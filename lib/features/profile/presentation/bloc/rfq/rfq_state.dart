import 'package:equatable/equatable.dart';

class RfqState extends Equatable {
  final String item;
  final String quantity;
  final String needBy;
  final String deliverTo;
  final bool loading;

  const RfqState({
    this.item = '',
    this.quantity = '',
    this.needBy = '',
    this.deliverTo = 'Site B-12 · Whitefield · 560066',
    this.loading = false,
  });

  RfqState copyWith({
    String? item,
    String? quantity,
    String? needBy,
    String? deliverTo,
    bool? loading,
  }) {
    return RfqState(
      item: item ?? this.item,
      quantity: quantity ?? this.quantity,
      needBy: needBy ?? this.needBy,
      deliverTo: deliverTo ?? this.deliverTo,
      loading: loading ?? this.loading,
    );
  }

  @override
  List<Object?> get props => [item, quantity, needBy, deliverTo, loading];
}
