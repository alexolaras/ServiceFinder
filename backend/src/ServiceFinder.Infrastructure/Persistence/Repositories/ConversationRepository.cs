using Microsoft.EntityFrameworkCore;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Infrastructure.Persistence.Repositories;

public class ConversationRepository : IConversationRepository
{
    private readonly AppDbContext _db;

    public ConversationRepository(AppDbContext db) => _db = db;

    public async Task<Conversation?> GetByIdAsync(Guid id, CancellationToken ct = default)
        => await _db.Conversations
            .Include(c => c.Provider)
            .Include(c => c.Messages)
            .FirstOrDefaultAsync(c => c.Id == id, ct);

    public async Task<List<Conversation>> GetByUserIdAsync(Guid userId, CancellationToken ct = default)
        => await _db.Conversations
            .Include(c => c.User)
            .Include(c => c.Provider)
            .Include(c => c.Messages)
            .Where(c => c.UserId == userId || c.Provider.UserId == userId)
            .ToListAsync(ct);

    public async Task<Conversation?> GetByParticipantsAsync(
        Guid userId, Guid providerId, CancellationToken ct = default)
        => await _db.Conversations
            .Include(c => c.Provider)
            .Include(c => c.Messages)
            .FirstOrDefaultAsync(c => c.UserId == userId && c.ProviderId == providerId, ct);

    public async Task AddAsync(Conversation conversation, CancellationToken ct = default)
        => await _db.Conversations.AddAsync(conversation, ct);
}
