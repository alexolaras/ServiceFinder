using MediatR;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using ServiceFinder.Domain.Common;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Repositories;

using DomainServiceProvider = ServiceFinder.Domain.Entities.ServiceProvider;

namespace ServiceFinder.Infrastructure.Persistence;

public class AppDbContext : DbContext, IUnitOfWork
{
    private readonly System.IServiceProvider _serviceProvider;

    public DbSet<User> Users => Set<User>();
    public DbSet<ServiceCategory> ServiceCategories => Set<ServiceCategory>();
    public DbSet<DomainServiceProvider> ServiceProviders => Set<DomainServiceProvider>();
    public DbSet<ProviderService> ProviderServices => Set<ProviderService>();
    public DbSet<ProviderAvailability> ProviderAvailabilities => Set<ProviderAvailability>();
    public DbSet<Booking> Bookings => Set<Booking>();
    public DbSet<Review> Reviews => Set<Review>();
    public DbSet<Conversation> Conversations => Set<Conversation>();
    public DbSet<Message> Messages => Set<Message>();
    public DbSet<ConversationReadStatus> ConversationReadStatuses => Set<ConversationReadStatus>();
    public DbSet<DeviceToken> DeviceTokens => Set<DeviceToken>();

    public AppDbContext(DbContextOptions<AppDbContext> options, System.IServiceProvider serviceProvider)
        : base(options)
    {
        _serviceProvider = serviceProvider;
    }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.HasPostgresExtension("postgis");
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(AppDbContext).Assembly);
        base.OnModelCreating(modelBuilder);
    }

    public override async Task<int> SaveChangesAsync(CancellationToken ct = default)
    {
        var result = await base.SaveChangesAsync(ct);

        var entities = ChangeTracker.Entries<BaseEntity>()
            .Where(e => e.Entity.DomainEvents.Any())
            .Select(e => e.Entity)
            .ToList();

        var domainEvents = entities.SelectMany(e => e.DomainEvents).ToList();
        entities.ForEach(e => e.ClearDomainEvents());

        var mediator = _serviceProvider.GetService<IMediator>();
        if (mediator is not null)
        {
            foreach (var domainEvent in domainEvents)
            {
                await mediator.Publish(domainEvent, ct);
            }
        }

        return result;
    }
}
