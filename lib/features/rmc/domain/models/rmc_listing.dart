import 'package:equatable/equatable.dart';
import 'package:housizy/features/rmc/domain/models/rmc_pagination.dart';
import 'package:housizy/features/rmc/domain/rmc_json.dart';
import 'package:housizy/features/rmc/domain/rmc_rules.dart';

class RmcOption extends Equatable {
  final String label;
  final Object submitted;

  const RmcOption({required this.label, required this.submitted});

  String get key {
    if (submitted is String || submitted is num || submitted is bool) {
      return submitted.toString();
    }
    return label;
  }

  @override
  List<Object?> get props => [label, key];
}

class RmcListing extends Equatable {
  final String id;
  final String name;
  final String category;
  final String description;
  final String location;
  final String logoUrl;
  final List<RmcOption> gradeOptions;
  final List<RmcOption> pumpOptions;
  final String quantityUnit;
  final DateTime? earliestPourDate;

  const RmcListing({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.location,
    required this.logoUrl,
    required this.gradeOptions,
    required this.pumpOptions,
    required this.quantityUnit,
    required this.earliestPourDate,
  });

  factory RmcListing.fromJson(Map<String, dynamic> json) {
    final pourRaw = json['pourDate'];
    final earliestRaw = pourRaw is Map
        ? (pourRaw['earliestDate'] ?? pourRaw['min'] ?? pourRaw['minimum'])
        : pourRaw;

    return RmcListing(
      id: _firstText([json['_id'], json['id']]),
      name: rmcString(json['name']),
      category: rmcCategoryText(json['category']),
      description: rmcString(json['description']),
      location: rmcLocationText(json['location']),
      logoUrl: rmcMediaUrl(
        _firstText([
          json['logoUrl'],
          json['logo'],
          json['imageUrl'],
          json['image'],
        ]),
      ),
      gradeOptions: _parseChoiceField(json['grade'] ?? json['gradeOptions']),
      pumpOptions: _parseChoiceField(json['pump'] ?? json['pumpOptions']),
      quantityUnit: _parseUnit(json['quantity'] ?? json['quantityUnit']),
      earliestPourDate: parseIndiaCalendarDate(earliestRaw?.toString()),
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    category,
    description,
    location,
    logoUrl,
    gradeOptions,
    pumpOptions,
    quantityUnit,
    earliestPourDate,
  ];
}

class RmcListingsPage extends Equatable {
  final List<RmcListing> listings;
  final List<String> categories;
  final RmcPagination pagination;

  const RmcListingsPage({
    required this.listings,
    required this.categories,
    required this.pagination,
  });

  static const empty = RmcListingsPage(
    listings: [],
    categories: [],
    pagination: RmcPagination(),
  );

  factory RmcListingsPage.fromJson(Map<String, dynamic> json) {
    ensureRmcSuccess(json);
    return RmcListingsPage.fromData(rmcMap(json['data']));
  }

  /// Parses the `rmcListings` object nested in home and search responses.
  factory RmcListingsPage.fromData(Map<String, dynamic> data) {
    final listings = rmcList(data['listings'])
        .whereType<Map>()
        .map((item) => RmcListing.fromJson(rmcMap(item)))
        .where((listing) => listing.id.isNotEmpty)
        .toList();

    return RmcListingsPage(
      listings: listings,
      categories: _parseCategories(data['categories']),
      pagination: RmcPagination.fromJson(rmcMap(data['pagination'])),
    );
  }

  RmcListingsPage copyWith({
    List<RmcListing>? listings,
    List<String>? categories,
    RmcPagination? pagination,
  }) {
    return RmcListingsPage(
      listings: listings ?? this.listings,
      categories: categories ?? this.categories,
      pagination: pagination ?? this.pagination,
    );
  }

  @override
  List<Object?> get props => [listings, categories, pagination];
}

RmcListing parseRmcListingEnvelope(Map<String, dynamic> json) {
  ensureRmcSuccess(json);
  final data = rmcMap(json['data']);
  final nested = data['listing'];
  final source = nested is Map ? rmcMap(nested) : data;
  if (source.isEmpty) return RmcListing.fromJson(json);
  return RmcListing.fromJson(source);
}

List<RmcOption> _parseChoiceField(dynamic field) {
  if (field is List) return _parseOptions(field);
  if (field is Map) {
    final options = field['options'] ?? field['values'] ?? field['choices'];
    if (options is List) return _parseOptions(options);
  }
  return const [];
}

List<RmcOption> _parseOptions(List<dynamic> raw) {
  final options = <RmcOption>[];
  for (final item in raw) {
    final option = _parseOption(item);
    if (option != null) options.add(option);
  }
  return options;
}

RmcOption? _parseOption(dynamic item) {
  if (item == null) return null;
  if (item is String) {
    if (item.trim().isEmpty) return null;
    return RmcOption(label: item.trim(), submitted: item);
  }
  if (item is num || item is bool) {
    return RmcOption(label: item.toString(), submitted: item);
  }
  if (item is Map) {
    final submitted =
        item['value'] ?? item['option'] ?? item['name'] ?? item['label'];
    if (submitted == null) return null;
    if (submitted is String && submitted.trim().isEmpty) return null;
    final label = rmcString(item['label'] ?? item['name'] ?? item['title']);
    final fallback = submitted is String
        ? submitted.trim()
        : submitted.toString();
    return RmcOption(
      label: label.isEmpty ? fallback : label,
      submitted: submitted is String ? submitted : submitted,
    );
  }
  return null;
}

String _parseUnit(dynamic quantity) {
  if (quantity is Map) {
    return rmcString(quantity['unit'] ?? quantity['label']);
  }
  return rmcString(quantity);
}

List<String> _parseCategories(dynamic raw) {
  final categories = <String>[];
  for (final item in rmcList(raw)) {
    final text = rmcCategoryText(item);
    if (text.isNotEmpty && !categories.contains(text)) categories.add(text);
  }
  return categories;
}

String _firstText(List<dynamic> values) {
  for (final value in values) {
    final text = rmcString(value);
    if (text.isNotEmpty) return text;
  }
  return '';
}
