import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/conversation_entity.dart';
import '../repositories/message_repository.dart';

class GetConversationsUseCase
    implements UseCase<List<ConversationEntity>, NoParams> {
  final MessageRepository _repository;

  GetConversationsUseCase(this._repository);

  @override
  Future<Either<Failure, List<ConversationEntity>>> call(NoParams params) {
    return _repository.getConversations();
  }
}
