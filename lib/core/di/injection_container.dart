import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/api_client.dart';
import '../network/api_interceptor.dart';
import '../network/network_info.dart';
import '../storage/local_storage.dart';
import '../storage/secure_storage.dart';

// Feature imports – Auth
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/get_cached_user_usecase.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';

// Feature imports – Service Categories
import '../../features/service_categories/data/datasources/category_remote_datasource.dart';
import '../../features/service_categories/data/repositories/category_repository_impl.dart';
import '../../features/service_categories/domain/repositories/category_repository.dart';
import '../../features/service_categories/domain/usecases/get_categories_usecase.dart';
import '../../features/service_categories/presentation/bloc/category_bloc.dart';

// Feature imports – Providers
import '../../features/providers/data/datasources/provider_remote_datasource.dart';
import '../../features/providers/data/datasources/provider_local_datasource.dart';
import '../../features/providers/data/repositories/provider_repository_impl.dart';
import '../../features/providers/domain/repositories/provider_repository.dart';
import '../../features/providers/domain/usecases/get_providers_usecase.dart';
import '../../features/providers/domain/usecases/get_provider_detail_usecase.dart';
import '../../features/providers/domain/usecases/get_nearby_providers_usecase.dart';
import '../../features/providers/presentation/bloc/provider_list_bloc.dart';
import '../../features/providers/presentation/bloc/provider_filter_cubit.dart';

// Feature imports – Map
import '../../features/map/data/datasources/location_datasource.dart';
import '../../features/map/data/repositories/location_repository_impl.dart';
import '../../features/map/domain/repositories/location_repository.dart';
import '../../features/map/domain/usecases/get_current_location_usecase.dart';
import '../../features/map/domain/usecases/get_providers_on_map_usecase.dart';
import '../../features/map/presentation/bloc/map_bloc.dart';

// Feature imports – Bookings
import '../../features/bookings/data/datasources/booking_remote_datasource.dart';
import '../../features/bookings/data/repositories/booking_repository_impl.dart';
import '../../features/bookings/domain/repositories/booking_repository.dart';
import '../../features/bookings/domain/usecases/create_booking_usecase.dart';
import '../../features/bookings/domain/usecases/get_user_bookings_usecase.dart';
import '../../features/bookings/domain/usecases/cancel_booking_usecase.dart';
import '../../features/bookings/presentation/bloc/booking_bloc.dart';

// Feature imports – Profile
import '../../features/profile/data/datasources/profile_remote_datasource.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/domain/usecases/get_profile_usecase.dart';
import '../../features/profile/domain/usecases/update_profile_usecase.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // ════════════════════════════════════════════════
  //  External
  // ════════════════════════════════════════════════
  final sharedPrefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPrefs);
  sl.registerLazySingleton(() => Connectivity());

  // ════════════════════════════════════════════════
  //  Core
  // ════════════════════════════════════════════════
  sl.registerLazySingleton(() => SecureStorage());
  sl.registerLazySingleton(() => LocalStorage(prefs: sl()));
  sl.registerLazySingleton(() => ApiInterceptor(secureStorage: sl()));
  sl.registerLazySingleton(() => ApiClient(interceptor: sl()));
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(connectivity: sl()),
  );

  // ════════════════════════════════════════════════
  //  Auth
  // ════════════════════════════════════════════════
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(localStorage: sl(), secureStorage: sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => GetCachedUserUseCase(sl()));
  sl.registerFactory(() => AuthBloc(
        loginUseCase: sl(),
        registerUseCase: sl(),
        logoutUseCase: sl(),
        getCachedUserUseCase: sl(),
      ));

  // ════════════════════════════════════════════════
  //  Service Categories
  // ════════════════════════════════════════════════
  sl.registerLazySingleton<CategoryRemoteDataSource>(
    () => CategoryRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<CategoryRepository>(
    () => CategoryRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetCategoriesUseCase(sl()));
  sl.registerFactory(() => CategoryBloc(getCategoriesUseCase: sl()));

  // ════════════════════════════════════════════════
  //  Providers
  // ════════════════════════════════════════════════
  sl.registerLazySingleton<ProviderRemoteDataSource>(
    () => ProviderRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<ProviderLocalDataSource>(
    () => ProviderLocalDataSourceImpl(localStorage: sl()),
  );
  sl.registerLazySingleton<ProviderRepository>(
    () => ProviderRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetProvidersUseCase(sl()));
  sl.registerLazySingleton(() => GetProviderDetailUseCase(sl()));
  sl.registerLazySingleton(() => GetNearbyProvidersUseCase(sl()));
  sl.registerFactory(() => ProviderListBloc(
        getProvidersUseCase: sl(),
        getNearbyProvidersUseCase: sl(),
      ));
  sl.registerFactory(() => ProviderFilterCubit());

  // ════════════════════════════════════════════════
  //  Map
  // ════════════════════════════════════════════════
  sl.registerLazySingleton<LocationDataSource>(
    () => LocationDataSourceImpl(),
  );
  sl.registerLazySingleton<LocationRepository>(
    () => LocationRepositoryImpl(locationDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetCurrentLocationUseCase(sl()));
  sl.registerLazySingleton(() => GetProvidersOnMapUseCase(providerRepository: sl()));
  sl.registerFactory(() => MapBloc(
        getCurrentLocationUseCase: sl(),
        getProvidersOnMapUseCase: sl(),
      ));

  // ════════════════════════════════════════════════
  //  Bookings
  // ════════════════════════════════════════════════
  sl.registerLazySingleton<BookingRemoteDataSource>(
    () => BookingRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<BookingRepository>(
    () => BookingRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton(() => CreateBookingUseCase(sl()));
  sl.registerLazySingleton(() => GetUserBookingsUseCase(sl()));
  sl.registerLazySingleton(() => CancelBookingUseCase(sl()));
  sl.registerFactory(() => BookingBloc(
        createBookingUseCase: sl(),
        getUserBookingsUseCase: sl(),
        cancelBookingUseCase: sl(),
      ));

  // ════════════════════════════════════════════════
  //  Profile
  // ════════════════════════════════════════════════
  sl.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetProfileUseCase(sl()));
  sl.registerLazySingleton(() => UpdateProfileUseCase(sl()));
}
