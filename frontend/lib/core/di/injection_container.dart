import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/api_client.dart';
import '../network/api_interceptor.dart';
import '../network/network_info.dart';
import '../notifications/push_notification_service.dart';
import '../services/directions_service.dart';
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
import '../../features/auth/domain/usecases/forgot_password_usecase.dart';
import '../../features/auth/domain/usecases/reset_password_usecase.dart';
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
import '../../features/providers/presentation/bloc/provider_detail_cubit.dart';

// Feature imports – Map
import '../../features/map/data/datasources/location_datasource.dart';
import '../../features/map/data/datasources/location_signalr_service.dart';
import '../../features/map/data/repositories/location_repository_impl.dart';
import '../../features/map/domain/repositories/location_repository.dart';
import '../../features/map/domain/usecases/get_current_location_usecase.dart';
import '../../features/map/domain/usecases/get_providers_on_map_usecase.dart';
import '../../features/map/domain/usecases/send_provider_location_usecase.dart';
import '../../features/map/domain/usecases/subscribe_provider_locations_usecase.dart';
import '../../features/map/presentation/bloc/map_bloc.dart';
import '../../features/map/services/provider_location_broadcast_service.dart';

// Feature imports – Bookings
import '../../features/bookings/data/datasources/booking_remote_datasource.dart';
import '../../features/bookings/data/datasources/booking_signalr_service.dart';
import '../../features/bookings/data/repositories/booking_repository_impl.dart';
import '../../features/bookings/domain/repositories/booking_repository.dart';
import '../../features/bookings/domain/usecases/create_booking_usecase.dart';
import '../../features/bookings/domain/usecases/get_booked_slots_usecase.dart';
import '../../features/bookings/domain/usecases/get_user_bookings_usecase.dart';
import '../../features/bookings/domain/usecases/cancel_booking_usecase.dart';
import '../../features/bookings/domain/usecases/complete_booking_usecase.dart';
import '../../features/bookings/domain/usecases/confirm_booking_usecase.dart';
import '../../features/bookings/domain/usecases/get_provider_bookings_usecase.dart';
import '../../features/bookings/domain/usecases/mark_booking_in_progress_usecase.dart';
import '../../features/bookings/domain/usecases/provider_cancel_booking_usecase.dart';
import '../../features/bookings/presentation/bloc/active_booking_tracking_cubit.dart';
import '../../features/bookings/presentation/bloc/booking_bloc.dart';
import '../../features/bookings/presentation/bloc/booking_tracking_cubit.dart';
import '../../features/bookings/presentation/bloc/provider_booking_bloc.dart';

// Feature imports – Profile
import '../../features/profile/data/datasources/profile_remote_datasource.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/domain/usecases/get_profile_usecase.dart';
import '../../features/profile/domain/usecases/update_profile_usecase.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';

// Feature imports – Provider Registration
import '../../features/provider_registration/data/datasources/provider_registration_remote_datasource.dart';
import '../../features/provider_registration/data/repositories/provider_registration_repository_impl.dart';
import '../../features/provider_registration/domain/repositories/provider_registration_repository.dart';
import '../../features/provider_registration/domain/usecases/create_provider_usecase.dart';
import '../../features/provider_registration/domain/usecases/get_my_provider_usecase.dart';
import '../../features/provider_registration/domain/usecases/replace_my_availability_usecase.dart';
import '../../features/provider_registration/domain/usecases/replace_my_services_usecase.dart';
import '../../features/provider_registration/domain/usecases/update_my_provider_usecase.dart';
import '../../features/provider_registration/presentation/bloc/provider_registration_cubit.dart';
import '../../features/provider_registration/presentation/bloc/my_provider_cubit.dart';

// Feature imports – Reviews
import '../../features/reviews/data/datasources/review_remote_datasource.dart';
import '../../features/reviews/data/repositories/review_repository_impl.dart';
import '../../features/reviews/domain/repositories/review_repository.dart';
import '../../features/reviews/domain/usecases/create_review_usecase.dart';
import '../../features/reviews/presentation/bloc/create_review_cubit.dart';

// Feature imports – Messages
import '../../features/messages/data/datasources/message_remote_datasource.dart';
import '../../features/messages/data/datasources/chat_signalr_service.dart';
import '../../features/messages/data/repositories/message_repository_impl.dart';
import '../../features/messages/domain/repositories/message_repository.dart';
import '../../features/messages/domain/usecases/get_conversation_by_id_usecase.dart';
import '../../features/messages/domain/usecases/get_conversations_usecase.dart';
import '../../features/messages/domain/usecases/get_messages_usecase.dart';
import '../../features/messages/domain/usecases/send_message_usecase.dart';
import '../../features/messages/domain/usecases/create_conversation_usecase.dart';
import '../../features/messages/domain/usecases/mark_as_read_usecase.dart';
import '../../features/messages/presentation/bloc/conversations_bloc.dart';
import '../../features/messages/presentation/bloc/chat_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  
  final sharedPrefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPrefs);
  sl.registerLazySingleton(() => Connectivity());

  sl.registerLazySingleton(() => SecureStorage());
  sl.registerLazySingleton(() => LocalStorage(prefs: sl()));
  sl.registerLazySingleton(() => ApiInterceptor(secureStorage: sl()));
  sl.registerLazySingleton(() => ApiClient(interceptor: sl()));
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(connectivity: sl()),
  );
  sl.registerLazySingleton(() => PushNotificationService(apiClient: sl()));
  sl.registerLazySingleton(() => DirectionsService());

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
  sl.registerLazySingleton(() => ForgotPasswordUseCase(sl()));
  sl.registerLazySingleton(() => ResetPasswordUseCase(sl()));
  sl.registerFactory(() => AuthBloc(
        loginUseCase: sl(),
        registerUseCase: sl(),
        logoutUseCase: sl(),
        getCachedUserUseCase: sl(),
        forgotPasswordUseCase: sl(),
        resetPasswordUseCase: sl(),
      ));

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
  sl.registerFactory(() => ProviderDetailCubit(getProviderDetailUseCase: sl()));

  sl.registerLazySingleton<LocationDataSource>(
    () => LocationDataSourceImpl(localStorage: sl()),
  );
  sl.registerLazySingleton(
    () => LocationSignalRService(secureStorage: sl()),
  );
  sl.registerLazySingleton<LocationRepository>(
    () => LocationRepositoryImpl(
      locationDataSource: sl(),
      providerRemoteDataSource: sl(),
      locationSignalRService: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetCurrentLocationUseCase(sl()));
  sl.registerLazySingleton(() => GetProvidersOnMapUseCase(providerRepository: sl()));
  sl.registerLazySingleton(() => SendProviderLocationUseCase(sl()));
  sl.registerLazySingleton(() => SubscribeProviderLocationsUseCase(sl()));
  sl.registerFactory(() => MapBloc(
        getCurrentLocationUseCase: sl(),
        getProvidersOnMapUseCase: sl(),
        getProvidersUseCase: sl(),
        sendProviderLocationUseCase: sl(),
        subscribeProviderLocationsUseCase: sl(),
        locationRepository: sl(),
      ));

  sl.registerLazySingleton<BookingRemoteDataSource>(
    () => BookingRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<BookingRepository>(
    () => BookingRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton(
    () => BookingSignalRService(secureStorage: sl()),
  );
  sl.registerLazySingleton(() => CreateBookingUseCase(sl()));
  sl.registerLazySingleton(() => GetBookedSlotsUseCase(sl()));
  sl.registerLazySingleton(() => GetUserBookingsUseCase(sl()));
  sl.registerLazySingleton(() => CancelBookingUseCase(sl()));
  sl.registerFactory(() => ActiveBookingTrackingCubit(
        getUserBookingsUseCase: sl(),
        signalRService: sl(),
      ));
  sl.registerFactory(() => BookingTrackingCubit(
        locationRepository: sl(),
        directionsService: sl(),
      ));
  sl.registerFactory(() => BookingBloc(
        createBookingUseCase: sl(),
        getUserBookingsUseCase: sl(),
        cancelBookingUseCase: sl(),
        getBookedSlotsUseCase: sl(),
        signalRService: sl(),
      ));
  sl.registerLazySingleton(() => GetProviderBookingsUseCase(sl()));
  sl.registerLazySingleton(() => ConfirmBookingUseCase(sl()));
  sl.registerLazySingleton(() => MarkBookingInProgressUseCase(sl()));
  sl.registerLazySingleton(() => CompleteBookingUseCase(sl()));
  sl.registerLazySingleton(() => ProviderCancelBookingUseCase(sl()));
  sl.registerFactory(() => ProviderBookingBloc(
        getProviderBookingsUseCase: sl(),
        confirmBookingUseCase: sl(),
        markBookingInProgressUseCase: sl(),
        completeBookingUseCase: sl(),
        providerCancelBookingUseCase: sl(),
        signalRService: sl(),
      ));
  sl.registerLazySingleton(() => ProviderLocationBroadcastService(
        getProviderBookingsUseCase: sl(),
        locationSignalRService: sl(),
        bookingSignalRService: sl(),
        sendProviderLocationUseCase: sl(),
      ));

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
  sl.registerFactory(() => ProfileBloc(
        getProfileUseCase: sl(),
        updateProfileUseCase: sl(),
      ));

  // ── Provider Registration ──
  sl.registerLazySingleton<ProviderRegistrationRemoteDataSource>(
    () => ProviderRegistrationRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<ProviderRegistrationRepository>(
    () => ProviderRegistrationRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton(() => CreateProviderUseCase(sl()));
  sl.registerLazySingleton(() => GetMyProviderUseCase(sl()));
  sl.registerLazySingleton(() => UpdateMyProviderUseCase(sl()));
  sl.registerLazySingleton(() => ReplaceMyServicesUseCase(sl()));
  sl.registerLazySingleton(() => ReplaceMyAvailabilityUseCase(sl()));
  sl.registerFactory(() => ProviderRegistrationCubit(
        createProviderUseCase: sl(),
        secureStorage: sl(),
        authLocalDataSource: sl(),
      ));
  sl.registerFactory(() => MyProviderCubit(getMyProviderUseCase: sl()));

  // ── Reviews ──
  sl.registerLazySingleton<ReviewRemoteDataSource>(
    () => ReviewRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<ReviewRepository>(
    () => ReviewRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton(() => CreateReviewUseCase(sl()));
  sl.registerFactory(() => CreateReviewCubit(createReviewUseCase: sl()));

  // ── Messages ──
  sl.registerLazySingleton<MessageRemoteDataSource>(
    () => MessageRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton(
    () => ChatSignalRService(secureStorage: sl()),
  );
  sl.registerLazySingleton<MessageRepository>(
    () => MessageRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetConversationsUseCase(sl()));
  sl.registerLazySingleton(() => GetConversationByIdUseCase(sl()));
  sl.registerLazySingleton(() => GetMessagesUseCase(sl()));
  sl.registerLazySingleton(() => SendMessageUseCase(sl()));
  sl.registerLazySingleton(() => CreateConversationUseCase(sl()));
  sl.registerLazySingleton(() => MarkAsReadUseCase(sl()));
  sl.registerFactory(() => ConversationsBloc(
        getConversationsUseCase: sl(),
        createConversationUseCase: sl(),
      ));
  sl.registerFactory(() => ChatBloc(
        getMessagesUseCase: sl(),
        sendMessageUseCase: sl(),
        signalRService: sl(),
        markAsReadUseCase: sl(),
        getConversationByIdUseCase: sl(),
      ));
}
