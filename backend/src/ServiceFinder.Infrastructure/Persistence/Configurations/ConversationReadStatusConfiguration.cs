using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Infrastructure.Persistence.Configurations;

public class ConversationReadStatusConfiguration : IEntityTypeConfiguration<ConversationReadStatus>
{
    public void Configure(EntityTypeBuilder<ConversationReadStatus> builder)
    {
        builder.ToTable("conversation_read_statuses");

        builder.HasKey(r => new { r.ConversationId, r.UserId });
        builder.Property(r => r.ConversationId).HasColumnName("conversation_id");
        builder.Property(r => r.UserId).HasColumnName("user_id");
        builder.Property(r => r.LastReadAt).HasColumnName("last_read_at");
    }
}
