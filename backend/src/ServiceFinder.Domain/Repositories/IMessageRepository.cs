using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Domain.Repositories;

public interface IMessageRepository
{
    Task<List<Message>> GetByConversationIdAsync(Guid conversationId, int page = 1, int pageSize = 50, CancellationToken ct = default);
    Task AddAsync(Message message, CancellationToken ct = default);
    Task<int> GetUnreadCountAsync(Guid conversationId, Guid userId, CancellationToken ct = default);
    Task MarkConversationAsReadAsync(Guid conversationId, Guid userId, CancellationToken ct = default);
}
