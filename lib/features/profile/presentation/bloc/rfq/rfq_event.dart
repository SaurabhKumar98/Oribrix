import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_sub_category_response_model.dart';

abstract class RfqEvent extends Equatable {
  const RfqEvent();

  @override
  List<Object?> get props => [];
}

class LoadRfqCategories extends RfqEvent {
  const LoadRfqCategories();
}

class CategorySelected extends RfqEvent {
  final String categoryId;

  const CategorySelected(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class SearchRfqCategories extends RfqEvent {
  final String search;

  const SearchRfqCategories(this.search);

  @override
  List<Object?> get props => [search];
}

class SearchRfqProducts extends RfqEvent {
  final String search;

  const SearchRfqProducts(this.search);

  @override
  List<Object?> get props => [search];
}

class ProductSelected extends RfqEvent {
  final RFQSubCategory product;

  const ProductSelected(this.product);

  @override
  List<Object?> get props => [product];
}

class QuantityChanged extends RfqEvent {
  final String quantity;

  const QuantityChanged(this.quantity);

  @override
  List<Object?> get props => [quantity];
}

class AddRfqItem extends RfqEvent {
  final String quantity;

  const AddRfqItem(this.quantity);

  @override
  List<Object?> get props => [quantity];
}

class RemoveRfqItem extends RfqEvent {
  final int index;

  const RemoveRfqItem(this.index);

  @override
  List<Object?> get props => [index];
}

class NeedByChanged extends RfqEvent {
  final DateTime value;

  const NeedByChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class AddressSelected extends RfqEvent {
  final String addressId;

  const AddressSelected(this.addressId);

  @override
  List<Object?> get props => [addressId];
}

class SubmitRfqPressed extends RfqEvent {
  const SubmitRfqPressed();
}

class ResetRfqSubmitSuccess extends RfqEvent {
  const ResetRfqSubmitSuccess();
}

class PickRfqDocument extends RfqEvent {
  const PickRfqDocument();
}

class RemoveRfqDocument extends RfqEvent {
  const RemoveRfqDocument();
}

class LoadRfqHistory extends RfqEvent {
  const LoadRfqHistory();
}

class RfqHistoryLoadMore extends RfqEvent {
  const RfqHistoryLoadMore();
}

class RFQPlaceCODOrder extends RfqEvent {
  final String rfqId;
  const RFQPlaceCODOrder({required this.rfqId});

  @override
  List<Object?> get props => [rfqId];
}
