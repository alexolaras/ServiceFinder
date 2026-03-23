using Microsoft.EntityFrameworkCore;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Infrastructure.Persistence.Repositories;

public class MessageRepository : IMessageRepository
{
    private readonly AppDbContext _db;

    public MessageRepository(AppDbContext db) => _db = db;

    public async Task<List<Message>> GetByConversationIdAsync(
        Guid conversationId, int page = 1, int pageSize = 50, CancellationToken ct = default)
        => await _db.Messages
            .Where(m => m.ConversationId == conversationId)
            .OrderBy(m => m.CreatedAt)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync(ct);

    public async Task AddAsync(Message message, CancellationToken ct = default)
        => await _db.Messages.AddAsync(message, ct);

    public async Task<int> GetUnreadCountAsync(
        Guid conversationId, Guid userId, CancellationToken ct = default)
    {
        // Count messages in the conversation that were NOT sent by this user
        // and were created after the user's last sent message (simple heuristic)
        var lastUserMessageTime = await _db.Messages
            .Where(m => m.ConversationId == conversationId && m.SenderId == userId)
            .OrderByDescending(m => m.CreatedAt)
            .Select(m => m.CreatedAt)
            .FirstOrDefaultAsync(ct);

        return await _db.Messages
            .Where(m => m.ConversationId == conversationId
                && m.SenderId != userId
                && m.CreatedAt > lastUserMessageTime)
            .CountAsync(ct);
    }
}
