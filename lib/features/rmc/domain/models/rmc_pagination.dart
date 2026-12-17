import 'package:equatable/equatable.dart';

class RmcPagination extends Equatable {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const RmcPagination({
    this.page = 1,
    this.limit = 10,
    this.total = 0,
    this.totalPages = 0,
  });

  RmcPagination copyWith({int? page, int? limit, int? total, int? totalPages}) {
    return RmcPagination(
      page: page ?? this.page,
      limit: limit ?? this.limit,
      total: total ?? this.total,
      totalPages: totalPages ?? this.totalPages,
    );
  }

  factory RmcPagination.fromJson(Map<String, dynamic>? json) {
    final data = json ?? const <String, dynamic>{};
    return RmcPagination(
      page: _asInt(data['page'], fallback: 1),
      limit: _asInt(data['limit'], fallback: 10),
      total: _asInt(data['total']),
      totalPages: _asInt(data['totalPages']),
    );
  }

  @override
  List<Object?> get props => [page, limit, total, totalPages];
}

int _asInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}
