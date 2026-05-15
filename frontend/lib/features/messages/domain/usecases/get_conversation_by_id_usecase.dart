import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/conversation_entity.dart';
import '../repositories/message_repository.dart';

class GetConversationByIdUseCase
    implements UseCase<ConversationEntity, String> {
  final MessageRepository _repository;

  GetConversationByIdUseCase(this._repository);

  @override
  Future<Either<Failure, ConversationEntity>> call(String id) {
    return _repository.getConversationById(id);
  }
}
