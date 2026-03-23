using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Infrastructure.Persistence.Configurations;

public class ServiceProviderConfiguration : IEntityTypeConfiguration<ServiceProvider>
{
    public void Configure(EntityTypeBuilder<ServiceProvider> builder)
    {
        builder.ToTable("service_providers");

        builder.HasKey(p => p.Id);
        builder.Property(p => p.Id).HasColumnName("id");
        builder.Property(p => p.UserId).HasColumnName("user_id");
        builder.Property(p => p.Name).HasColumnName("name").HasMaxLength(200).IsRequired();
        builder.Property(p => p.CategoryId).HasColumnName("category_id");
        builder.Property(p => p.Description).HasColumnName("description").HasMaxLength(1000);
        builder.Property(p => p.AvatarUrl).HasColumnName("avatar_url").HasMaxLength(500);
        builder.Property(p => p.CoverImageUrl).HasColumnName("cover_image_url").HasMaxLength(500);
        builder.Property(p => p.Phone).HasColumnName("phone").HasMaxLength(20);
        builder.Property(p => p.Bio).HasColumnName("bio").HasMaxLength(2000);
        builder.Property(p => p.Verified).HasColumnName("verified").HasDefaultValue(false);
        builder.Property(p => p.Specialty).HasColumnName("specialty").HasMaxLength(200);
        builder.Property(p => p.PriceMin).HasColumnName("price_min");
        builder.Property(p => p.PriceMax).HasColumnName("price_max");
        builder.Property(p => p.IsAvailable).HasColumnName("is_available").HasDefaultValue(true);
        builder.Property(p => p.CreatedAt).HasColumnName("created_at");
        builder.Property(p => p.UpdatedAt).HasColumnName("updated_at");

        // Location value object — owned entity
        builder.OwnsOne(p => p.Location, loc =>
        {
            loc.Property(l => l.Latitude).HasColumnName("latitude").IsRequired();
            loc.Property(l => l.Longitude).HasColumnName("longitude").IsRequired();
            loc.Property(l => l.Coordinates).HasColumnName("coordinates")
               .HasColumnType("geography(Point, 4326)").IsRequired();
        });

        // Relationships
        builder.HasOne(p => p.User)
            .WithMany()
            .HasForeignKey(p => p.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(p => p.Category)
            .WithMany(c => c.Providers)
            .HasForeignKey(p => p.CategoryId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.Ignore(p => p.DomainEvents);
    }
}
