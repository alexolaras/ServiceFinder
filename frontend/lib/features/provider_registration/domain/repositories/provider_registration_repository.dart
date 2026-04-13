import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/create_provider_params.dart';
import '../entities/my_provider_entity.dart';
import '../entities/replace_availability_params.dart';
import '../entities/replace_services_params.dart';
import '../entities/update_provider_params.dart';

abstract class ProviderRegistrationRepository {
  Future<Either<Failure, ({MyProviderEntity provider, String accessToken, String refreshToken})>>
      createProvider(CreateProviderParams params);

  Future<Either<Failure, MyProviderEntity?>> getMyProvider();

  Future<Either<Failure, MyProviderEntity>> updateMyProvider(
      UpdateProviderParams params);

  Future<Either<Failure, MyProviderEntity>> replaceMyServices(
      ReplaceServicesParams params);

  Future<Either<Failure, MyProviderEntity>> replaceMyAvailability(
      ReplaceAvailabilityParams params);
}
