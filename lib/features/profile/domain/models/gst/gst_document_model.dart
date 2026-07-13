import 'package:equatable/equatable.dart';

class GstDocumentModel extends Equatable {
  final String title;
  final String subtitle;

  const GstDocumentModel({required this.title, required this.subtitle});

  @override
  List<Object?> get props => [title, subtitle];
}
