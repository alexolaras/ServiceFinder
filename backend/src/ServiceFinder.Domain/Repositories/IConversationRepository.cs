using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Domain.Repositories;

public interface IConversationRepository
{
    Task<Conversation?> GetByIdAsync(Guid id, CancellationToken ct = default);
    Task<List<Conversation>> GetByUserIdAsync(Guid userId, CancellationToken ct = default);
    Task<Conversation?> GetByParticipantsAsync(Guid userId, Guid providerId, CancellationToken ct = default);
    Task AddAsync(Conversation conversation, CancellationToken ct = default);
}
