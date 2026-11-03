class GeneralModel{
  final bool success;
  final String message;
  final dynamic data;

  const GeneralModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory GeneralModel.fromJson(
    Map<String, dynamic> json, {
    dynamic Function(dynamic json)? fromJsonT,
  }) {
    final raw = json['data'];
    return GeneralModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: raw == null
          ? null
          : (fromJsonT != null ? fromJsonT(raw) : raw),
    );
  }
}