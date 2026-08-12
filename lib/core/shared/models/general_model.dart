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
    return GeneralModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : null,
    );
  }
}