import 'package:equatable/equatable.dart';

abstract class RmcQuoteEvent extends Equatable {
  const RmcQuoteEvent();

  @override
  List<Object?> get props => [];
}

class RmcQuoteStarted extends RmcQuoteEvent {
  final String listingId;

  const RmcQuoteStarted(this.listingId);

  @override
  List<Object?> get props => [listingId];
}

class RmcGradeSelected extends RmcQuoteEvent {
  final String gradeKey;

  const RmcGradeSelected(this.gradeKey);

  @override
  List<Object?> get props => [gradeKey];
}

class RmcPumpSelected extends RmcQuoteEvent {
  final String pumpKey;

  const RmcPumpSelected(this.pumpKey);

  @override
  List<Object?> get props => [pumpKey];
}

class RmcPourDateSelected extends RmcQuoteEvent {
  final DateTime pourDate;

  const RmcPourDateSelected(this.pourDate);

  @override
  List<Object?> get props => [pourDate];
}

class RmcQuoteSubmitted extends RmcQuoteEvent {
  final String quantityText;
  final String name;
  final String mobile;
  final String siteAddress;

  const RmcQuoteSubmitted({
    required this.quantityText,
    required this.name,
    required this.mobile,
    required this.siteAddress,
  });

  @override
  List<Object?> get props => [quantityText, name, mobile, siteAddress];
}
