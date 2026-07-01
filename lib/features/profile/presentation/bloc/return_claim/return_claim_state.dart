import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/return_claim/return_claim_order_model.dart';

class ReturnClaimState extends Equatable {
  final List<ReturnClaimOrderModel> orders;
  final String selectedClaimType;
  final String description;
  final bool loading;

  const ReturnClaimState({
    this.orders = const [],
    this.selectedClaimType = 'Shortage',
    this.description = '',
    this.loading = false,
  });

  ReturnClaimState copyWith({
    List<ReturnClaimOrderModel>? orders,
    String? selectedClaimType,
    String? description,
    bool? loading,
  }) {
    return ReturnClaimState(
      orders: orders ?? this.orders,
      selectedClaimType: selectedClaimType ?? this.selectedClaimType,
      description: description ?? this.description,
      loading: loading ?? this.loading,
    );
  }

  @override
  List<Object?> get props => [orders, selectedClaimType, description, loading];
}
