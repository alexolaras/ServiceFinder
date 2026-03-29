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
        var lastReadAt = await _db.ConversationReadStatuses
            .Where(r => r.ConversationId == conversationId && r.UserId == userId)
            .Select(r => (DateTime?)r.LastReadAt)
            .FirstOrDefaultAsync(ct);

        // If the user has never read the conversation, count all messages from others
        var cutoff = lastReadAt ?? DateTime.MinValue;

        return await _db.Messages
            .Where(m => m.ConversationId == conversationId
                && m.SenderId != userId
                && m.CreatedAt > cutoff)
            .CountAsync(ct);
    }

    public async Task MarkConversationAsReadAsync(
        Guid conversationId, Guid userId, CancellationToken ct = default)
    {
        var readStatus = await _db.ConversationReadStatuses
            .FirstOrDefaultAsync(r => r.ConversationId == conversationId && r.UserId == userId, ct);

        if (readStatus is null)
        {
            readStatus = ConversationReadStatus.Create(conversationId, userId);
            await _db.ConversationReadStatuses.AddAsync(readStatus, ct);
        }
        else
        {
            readStatus.MarkAsRead();
        }
    }
}
