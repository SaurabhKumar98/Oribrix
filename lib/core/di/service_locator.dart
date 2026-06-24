import 'package:get_it/get_it.dart';
import 'package:housizy/core/network/network_client.dart';
import 'package:housizy/core/session/session_manager.dart';
import 'package:housizy/features/auth/domain/datasource/auth_remote_datasource.dart';
import 'package:housizy/features/auth/domain/datasource/auth_remote_datasource_impl.dart';
import 'package:housizy/features/auth/domain/repository/auth_repository.dart';
import 'package:housizy/features/auth/domain/repository/auth_repository_impl.dart';
import 'package:housizy/features/auth/presentation/bloc/login_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  await _registerCore();
  await _registerAuth();
}

Future<void> _registerCore() async {
  sl.registerLazySingleton<SessionManager>(() => SessionManager());
  sl.registerLazySingleton<NetworkClient>(
    () => NetworkClient(sl<SessionManager>()),
  );
  sl.registerLazySingleton(() => sl<NetworkClient>().dio);
}

Future<void> _registerAuth() async {
  sl.registerLazySingleton<AuthRemoteDatasource>(
    () => AuthRemoteDatasourceImpl(
      sl(),
    ),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      sl<AuthRemoteDatasource>(),
    ),
  );
  sl.registerFactory<LoginBloc>(
    () => LoginBloc(
      sl<AuthRepository>(),
    ),
  );
}