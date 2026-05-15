import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  final String message;

  const Failure({required this.message});

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  final int? statusCode;
  final Map<String, List<String>>? validationErrors;

  const ServerFailure({
    required super.message,
    this.statusCode,
    this.validationErrors,
  });

  @override
  List<Object?> get props => [message, statusCode, validationErrors];
}

class CacheFailure extends Failure {
  const CacheFailure({required super.message});
}

class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'No internet connection'});
}

class LocationFailure extends Failure {
  const LocationFailure({required super.message});
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure({
    super.message = 'An unexpected error occurred. Please try again.',
  });
}

class NotFoundFailure extends Failure {
  const NotFoundFailure({super.message = 'Not found'});
}
