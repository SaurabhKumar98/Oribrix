import 'package:equatable/equatable.dart';
import 'package:housizy/features/rmc/domain/models/rmc_pagination.dart';
import 'package:housizy/features/rmc/domain/rmc_json.dart';

class RmcLead extends Equatable {
  final String id;
  final String listingId;
  final String listingName;
  final String status;
  final String grade;
  final num? quantity;
  final String quantityUnit;
  final String pump;
  final String pourDate;
  final String contactName;
  final String contactMobile;
  final String siteAddress;
  final String createdAt;

  const RmcLead({
    required this.id,
    required this.listingId,
    required this.listingName,
    required this.status,
    required this.grade,
    required this.quantity,
    required this.quantityUnit,
    required this.pump,
    required this.pourDate,
    required this.contactName,
    required this.contactMobile,
    required this.siteAddress,
    required this.createdAt,
  });

  factory RmcLead.fromJson(Map<String, dynamic> json) {
    final listing = rmcMap(json['listing']);
    final contact = rmcMap(json['contact']);
    final quantityField = json['quantity'];
    num? quantity;
    var unit = '';
    if (quantityField is Map) {
      quantity = rmcNum(quantityField['value'] ?? quantityField['quantity']);
      unit = rmcString(quantityField['unit']);
    } else {
      quantity = rmcNum(quantityField);
      unit = rmcString(json['quantityUnit'] ?? json['unit']);
    }

    final pourField = json['pourDate'];
    final pourDate = pourField is Map
        ? rmcString(
            pourField['date'] ?? pourField['value'] ?? pourField['pourDate'],
          )
        : rmcString(pourField);

    return RmcLead(
      id: _first([json['_id'], json['id']]),
      listingId: _first([json['listingId'], listing['_id'], listing['id']]),
      listingName: _first([
        json['listingName'],
        listing['name'],
        json['providerName'],
      ]),
      status: rmcString(json['status']).isEmpty
          ? 'PENDING'
          : rmcString(json['status']),
      grade: _choiceText(json['grade']),
      quantity: quantity,
      quantityUnit: unit,
      pump: _choiceText(json['pump']),
      pourDate: pourDate,
      contactName: _first([
        contact['name'],
        json['customerName'],
        json['name'],
      ]),
      contactMobile: _first([contact['mobile'], json['mobile']]),
      siteAddress: _first([
        contact['siteAddress'],
        contact['address'],
        json['siteAddress'],
      ]),
      createdAt: rmcString(json['createdAt']),
    );
  }

  factory RmcLead.submitted({String message = ''}) {
    return RmcLead(
      id: '',
      listingId: '',
      listingName: message,
      status: 'PENDING',
      grade: '',
      quantity: null,
      quantityUnit: '',
      pump: '',
      pourDate: '',
      contactName: '',
      contactMobile: '',
      siteAddress: '',
      createdAt: '',
    );
  }

  @override
  List<Object?> get props => [
    id,
    listingId,
    listingName,
    status,
    grade,
    quantity,
    quantityUnit,
    pump,
    pourDate,
    contactName,
    contactMobile,
    siteAddress,
    createdAt,
  ];
}

class RmcLeadsPage extends Equatable {
  final List<RmcLead> leads;
  final RmcPagination pagination;

  const RmcLeadsPage({required this.leads, required this.pagination});

  factory RmcLeadsPage.fromJson(Map<String, dynamic> json) {
    ensureRmcSuccess(json);
    final data = rmcMap(json['data']);
    final leads = rmcList(
      data['leads'],
    ).whereType<Map>().map((item) => RmcLead.fromJson(rmcMap(item))).toList();
    return RmcLeadsPage(
      leads: leads,
      pagination: RmcPagination.fromJson(rmcMap(data['pagination'])),
    );
  }

  @override
  List<Object?> get props => [leads, pagination];
}

RmcLead parseRmcLeadEnvelope(Map<String, dynamic> json) {
  ensureRmcSuccess(json);
  final data = rmcMap(json['data']);
  final nested = data['lead'];
  final source = nested is Map ? rmcMap(nested) : data;
  if (source.containsKey('_id') ||
      source.containsKey('status') ||
      source.containsKey('listingId') ||
      source.containsKey('submissionId')) {
    return RmcLead.fromJson(source);
  }
  return RmcLead.submitted(message: rmcString(json['message']));
}

String _choiceText(dynamic value) {
  if (value is Map) {
    return rmcString(value['label'] ?? value['name'] ?? value['value']);
  }
  return rmcString(value);
}

String _first(List<dynamic> values) {
  for (final value in values) {
    final text = rmcString(value);
    if (text.isNotEmpty) return text;
  }
  return '';
}
