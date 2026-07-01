import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/refer_earn/refer_earn_model.dart';

class ReferEarnState extends Equatable {
  final bool isLoading;
  final ReferEarnModel? data;
  final bool copied;

  const ReferEarnState({
    this.isLoading = false,
    this.data,
    this.copied = false,
  });

  ReferEarnState copyWith({
    bool? isLoading,
    ReferEarnModel? data,
    bool? copied,
  }) {
    return ReferEarnState(
      isLoading: isLoading ?? this.isLoading,
      data: data ?? this.data,
      copied: copied ?? this.copied,
    );
  }

  @override
  List<Object?> get props => [isLoading, data, copied];
}
