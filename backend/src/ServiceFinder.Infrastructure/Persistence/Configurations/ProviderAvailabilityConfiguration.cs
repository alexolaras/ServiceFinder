using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Infrastructure.Persistence.Configurations;

public class ProviderAvailabilityConfiguration : IEntityTypeConfiguration<ProviderAvailability>
{
    public void Configure(EntityTypeBuilder<ProviderAvailability> builder)
    {
        builder.ToTable("provider_availabilities");

        builder.HasKey(a => a.Id);
        builder.Property(a => a.Id).HasColumnName("id");
        builder.Property(a => a.ProviderId).HasColumnName("provider_id");
        builder.Property(a => a.DayOfWeek).HasColumnName("day_of_week").HasMaxLength(20).IsRequired();
        builder.Property(a => a.TimeSlot).HasColumnName("time_slot").HasMaxLength(50).IsRequired();
        builder.Property(a => a.CreatedAt).HasColumnName("created_at");
        builder.Property(a => a.UpdatedAt).HasColumnName("updated_at");

        builder.HasOne(a => a.Provider)
            .WithMany(p => p.Availabilities)
            .HasForeignKey(a => a.ProviderId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.Ignore(a => a.DomainEvents);
    }
}
