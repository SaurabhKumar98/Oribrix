import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';

abstract class ReturnClaimEvent extends Equatable {
  const ReturnClaimEvent();

  @override
  List<Object?> get props => [];
}

class ClaimTypeChanged extends ReturnClaimEvent {
  final String claimType;

  const ClaimTypeChanged(this.claimType);

  @override
  List<Object?> get props => [claimType];
}

class DescriptionChanged extends ReturnClaimEvent {
  final String description;

  const DescriptionChanged(this.description);

  @override
  List<Object?> get props => [description];
}

class ReturnQuantityChanged extends ReturnClaimEvent {
  final int quantity;

  const ReturnQuantityChanged(this.quantity);

  @override
  List<Object?> get props => [quantity];
}

class AddEvidenceImagePressed extends ReturnClaimEvent {
  final ImageSource source;

  const AddEvidenceImagePressed(this.source);

  @override
  List<Object?> get props => [source];
}

class RemoveEvidenceImage extends ReturnClaimEvent {
  final int index;

  const RemoveEvidenceImage(this.index);

  @override
  List<Object?> get props => [index];
}

class SubmitClaimPressed extends ReturnClaimEvent {
  const SubmitClaimPressed();
}

class ReturnHistoryRequested extends ReturnClaimEvent {
  const ReturnHistoryRequested();
}