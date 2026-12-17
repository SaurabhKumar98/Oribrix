import 'package:equatable/equatable.dart';
import 'package:housizy/features/rmc/domain/models/rmc_lead.dart';
import 'package:housizy/features/rmc/domain/models/rmc_listing.dart';

const _unset = Object();

class RmcQuoteState extends Equatable {
  final String listingId;
  final bool isLoading;
  final bool isSubmitting;
  final bool submitted;
  final bool unavailable;
  final RmcListing? listing;
  final String? gradeKey;
  final String? pumpKey;
  final DateTime? pourDate;
  final String contactName;
  final String contactMobile;
  final String? submissionId;
  final String loadError;
  final String errorMessage;
  final int errorTick;
  final String optionsMessage;
  final RmcLead? lead;

  const RmcQuoteState({
    this.listingId = '',
    this.isLoading = false,
    this.isSubmitting = false,
    this.submitted = false,
    this.unavailable = false,
    this.listing,
    this.gradeKey,
    this.pumpKey,
    this.pourDate,
    this.contactName = '',
    this.contactMobile = '',
    this.submissionId,
    this.loadError = '',
    this.errorMessage = '',
    this.errorTick = 0,
    this.optionsMessage = '',
    this.lead,
  });

  RmcQuoteState copyWith({
    String? listingId,
    bool? isLoading,
    bool? isSubmitting,
    bool? submitted,
    bool? unavailable,
    RmcListing? listing,
    Object? gradeKey = _unset,
    Object? pumpKey = _unset,
    Object? pourDate = _unset,
    String? contactName,
    String? contactMobile,
    Object? submissionId = _unset,
    String? loadError,
    String? errorMessage,
    int? errorTick,
    String? optionsMessage,
    Object? lead = _unset,
    bool clearError = false,
  }) {
    return RmcQuoteState(
      listingId: listingId ?? this.listingId,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submitted: submitted ?? this.submitted,
      unavailable: unavailable ?? this.unavailable,
      listing: listing ?? this.listing,
      gradeKey: identical(gradeKey, _unset)
          ? this.gradeKey
          : gradeKey as String?,
      pumpKey: identical(pumpKey, _unset) ? this.pumpKey : pumpKey as String?,
      pourDate: identical(pourDate, _unset)
          ? this.pourDate
          : pourDate as DateTime?,
      contactName: contactName ?? this.contactName,
      contactMobile: contactMobile ?? this.contactMobile,
      submissionId: identical(submissionId, _unset)
          ? this.submissionId
          : submissionId as String?,
      loadError: loadError ?? this.loadError,
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
      errorTick: errorTick ?? this.errorTick,
      optionsMessage: optionsMessage ?? this.optionsMessage,
      lead: identical(lead, _unset) ? this.lead : lead as RmcLead?,
    );
  }

  @override
  List<Object?> get props => [
    listingId,
    isLoading,
    isSubmitting,
    submitted,
    unavailable,
    listing,
    gradeKey,
    pumpKey,
    pourDate,
    contactName,
    contactMobile,
    submissionId,
    loadError,
    errorMessage,
    errorTick,
    optionsMessage,
    lead,
  ];
}
