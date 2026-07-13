import 'package:equatable/equatable.dart';

class ReferStatsModel extends Equatable {
  final int invited;
  final int joined;
  final int earned;

  const ReferStatsModel({
    required this.invited,
    required this.joined,
    required this.earned,
  });

  @override
  List<Object?> get props => [invited, joined, earned];
}
