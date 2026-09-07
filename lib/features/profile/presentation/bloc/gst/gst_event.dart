import 'package:equatable/equatable.dart';

abstract class GstEvent extends Equatable {
  const GstEvent();

  @override
  List<Object?> get props => [];
}

class GstInitialLoaded extends GstEvent {
  const GstInitialLoaded();
}

class AddGstDetails extends GstEvent {
  final String legalName;
  final String gstin;
  final String pan;
  final String state;
  final String billingAddress;
  final String gstDocument;
  final String panDocument;
  final String? tradeDocument;

  const AddGstDetails({
    required this.legalName,
    required this.gstin,
    required this.pan,
    required this.state,
    required this.billingAddress,
    required this.gstDocument,
    required this.panDocument,
    this.tradeDocument,
  });

  @override
  List<Object?> get props => [legalName, gstin, pan, state, billingAddress];
}
