import 'package:equatable/equatable.dart';

class LogoutState extends Equatable {
  final bool loading;
  final bool success;

  const LogoutState({this.loading = false, this.success = false});

  LogoutState copyWith({bool? loading, bool? success}) {
    return LogoutState(
      loading: loading ?? this.loading,
      success: success ?? this.success,
    );
  }

  @override
  List<Object?> get props => [loading, success];
}
