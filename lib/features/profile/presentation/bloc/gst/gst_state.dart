import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/gst/gst_document_model.dart';
import 'package:housizy/features/profile/domain/models/gst/gst_profile_model.dart';

class GstState extends Equatable {
  final bool isLoading;
  final GstProfileModel? profile;
  final List<GstDocumentModel> documents;

  const GstState({
    this.isLoading = false,
    this.profile,
    this.documents = const [],
  });

  GstState copyWith({
    bool? isLoading,
    GstProfileModel? profile,
    List<GstDocumentModel>? documents,
  }) {
    return GstState(
      isLoading: isLoading ?? this.isLoading,
      profile: profile ?? this.profile,
      documents: documents ?? this.documents,
    );
  }

  @override
  List<Object?> get props => [isLoading, profile, documents];
}
