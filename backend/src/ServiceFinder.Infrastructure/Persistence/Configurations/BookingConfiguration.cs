using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Enums;

namespace ServiceFinder.Infrastructure.Persistence.Configurations;

public class BookingConfiguration : IEntityTypeConfiguration<Booking>
{
    public void Configure(EntityTypeBuilder<Booking> builder)
    {
        builder.ToTable("bookings");

        builder.HasKey(b => b.Id);
        builder.Property(b => b.Id).HasColumnName("id");
        builder.Property(b => b.UserId).HasColumnName("user_id");
        builder.Property(b => b.ProviderId).HasColumnName("provider_id");
        builder.Property(b => b.ScheduledAt).HasColumnName("scheduled_at");
        builder.Property(b => b.Status).HasColumnName("status").HasConversion<string>()
            .HasDefaultValue(BookingStatus.Pending);
        builder.Property(b => b.Notes).HasColumnName("notes").HasMaxLength(1000);
        builder.Property(b => b.ServiceType).HasColumnName("service_type").HasMaxLength(200);
        builder.Property(b => b.Address).HasColumnName("address").HasMaxLength(500);
        builder.Property(b => b.Price).HasColumnName("price");
        builder.Property(b => b.TimeSlot).HasColumnName("time_slot").HasMaxLength(50);
        builder.Property(b => b.Latitude).HasColumnName("latitude");
        builder.Property(b => b.Longitude).HasColumnName("longitude");
        builder.Property(b => b.ReminderJobIds).HasColumnName("reminder_job_ids").HasMaxLength(500);
        builder.Property(b => b.CreatedAt).HasColumnName("created_at");
        builder.Property(b => b.UpdatedAt).HasColumnName("updated_at");

        builder.HasOne(b => b.User)
            .WithMany(u => u.Bookings)
            .HasForeignKey(b => b.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(b => b.Provider)
            .WithMany(p => p.Bookings)
            .HasForeignKey(b => b.ProviderId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(b => new { b.ProviderId, b.ScheduledAt });

        builder.Ignore(b => b.DomainEvents);
    }
}
