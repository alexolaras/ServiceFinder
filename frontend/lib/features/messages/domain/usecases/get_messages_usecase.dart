import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/message_entity.dart';
import '../repositories/message_repository.dart';

class GetMessagesUseCase implements UseCase<List<MessageEntity>, GetMessagesParams> {
  final MessageRepository _repository;

  GetMessagesUseCase(this._repository);

  @override
  Future<Either<Failure, List<MessageEntity>>> call(GetMessagesParams params) {
    return _repository.getMessages(
      conversationId: params.conversationId,
      page: params.page,
      pageSize: params.pageSize,
    );
  }
}

class GetMessagesParams extends Equatable {
  final String conversationId;
  final int page;
  final int pageSize;

  const GetMessagesParams({
    required this.conversationId,
    this.page = 1,
    this.pageSize = 50,
  });

  @override
  List<Object?> get props => [conversationId, page, pageSize];
}
