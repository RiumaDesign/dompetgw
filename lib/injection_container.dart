import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/transactions/presentation/blocs/transaction_bloc.dart';
import 'features/transactions/domain/repositories/transaction_repository.dart';
import 'features/transactions/data/repositories/transaction_repository_impl.dart';
import 'features/transactions/data/data_sources/transaction_remote_data_source.dart';
import 'features/transactions/data/data_sources/transaction_remote_data_source_impl.dart';
import 'features/transactions/data/data_sources/wallet_remote_data_source.dart'; // Import
import 'features/transactions/data/data_sources/wallet_remote_data_source_impl.dart'; // New Import
import 'features/transactions/domain/repositories/wallet_repository.dart'; // Import
import 'features/transactions/data/repositories/wallet_repository_impl.dart'; // Import
import 'features/transactions/presentation/blocs/wallet_bloc.dart'; // Import
import 'features/transactions/domain/use_cases/get_transaction.dart';
import 'features/transactions/domain/use_cases/add_transaction.dart';
import 'features/transactions/domain/use_cases/delete_transaction.dart';
import 'features/transactions/domain/use_cases/update_transaction.dart';
import 'features/profile/domain/repositories/user_repository.dart';
import 'features/profile/data/repositories/user_repository_impl.dart';
import 'features/profile/data/data_sources/user_remote_data_source.dart';
import 'features/profile/data/data_sources/user_remote_data_source_impl.dart';
import 'features/profile/domain/use_cases/get_profile.dart';
import 'features/profile/domain/use_cases/update_profile.dart';
import 'features/profile/domain/use_cases/change_password.dart';
import 'features/profile/presentation/blocs/profile_bloc.dart';
import 'features/goals/data/data_sources/goal_remote_data_source.dart';
import 'features/goals/domain/repositories/goal_repository.dart';
import 'features/goals/data/repositories/goal_repository_impl.dart';
import 'features/goals/presentation/blocs/goal_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ! Data Source
  sl.registerLazySingleton<TransactionRemoteDataSource>(
    () => TransactionRemoteDataSourceImpl(supabase: sl()),
  );
  sl.registerLazySingleton<WalletRemoteDataSource>(
    () => WalletRemoteDataSourceImpl(supabase: sl()),
  );
  sl.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSourceImpl(supabase: sl()),
  );

  // ! Repository
  sl.registerLazySingleton<TransactionRepository>(
    () => TransactionRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<WalletRepository>(
    () => WalletRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<GoalRemoteDataSource>(
    () => GoalRemoteDataSourceImpl(supabase: sl()),
  );
  sl.registerLazySingleton<GoalRepository>(
    () => GoalRepositoryImpl(remoteDataSource: sl()),
  );

  // ! Use Case
  sl.registerLazySingleton(() => GetTransactionUseCase(repository: sl()));
  sl.registerLazySingleton(() => AddTransactionUseCase(repository: sl()));
  sl.registerLazySingleton(() => DeleteTransactionUseCase(repository: sl()));
  sl.registerLazySingleton(() => UpdateTransactionUseCase(repository: sl()));

  sl.registerLazySingleton(() => GetProfileUseCase(repository: sl()));
  sl.registerLazySingleton(() => UpdateProfileUseCase(repository: sl()));
  sl.registerLazySingleton(() => ChangePasswordUseCase(repository: sl()));

  // ! Bloc
  sl.registerFactory(
    () => TransactionBloc(
      getUseCase: sl(),
      addUseCase: sl(),
      deleteUseCase: sl(),
      updateUseCase: sl(),
    ),
  );
  sl.registerFactory(() => WalletBloc(repository: sl()));
  sl.registerFactory(() => GoalBloc(repository: sl()));
  sl.registerFactory(
    () => ProfileBloc(
      getProfile: sl(),
      updateProfile: sl(),
      changePassword: sl(),
    ),
  );

  // ! External
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => prefs);
  sl.registerLazySingleton(() => Supabase.instance.client);
}
