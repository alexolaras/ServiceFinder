import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/profile_entity.dart';
import '../repositories/profile_repository.dart';

class UpdateProfileUseCase
    implements UseCase<ProfileEntity, UpdateProfileParams> {
  final ProfileRepository _repository;

  UpdateProfileUseCase(this._repository);

  @override
  Future<Either<Failure, ProfileEntity>> call(UpdateProfileParams params) {
    return _repository.updateProfile(
      name: params.name,
      phone: params.phone,
      address: params.address,
    );
  }
}

class UpdateProfileParams extends Equatable {
  final String? name;
  final String? phone;
  final String? address;

  const UpdateProfileParams({this.name, this.phone, this.address});

  @override
  List<Object?> get props => [name, phone, address];
}
