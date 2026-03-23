# ServiceFinder Backend — Full Implementation Guide

> ASP.NET Core 10 | Domain-Driven Design | CQRS + MediatR | PostgreSQL + PostGIS | SignalR

This document is a complete, step-by-step implementation guide for the ServiceFinder backend API. It is written to be followed sequentially — each step builds on the previous one. Every file, class, and configuration is specified so that the resulting backend is fully compatible with the existing Flutter frontend.

---

## Table of Contents

1. [Prerequisites and Environment Setup](#1-prerequisites-and-environment-setup)
2. [Solution Structure and Project Scaffolding](#2-solution-structure-and-project-scaffolding)
3. [Domain Layer — ServiceFinder.Domain](#3-domain-layer--servicefinderdomain)
4. [Application Layer — ServiceFinder.Application](#4-application-layer--servicefinderapplication)
5. [Infrastructure Layer — ServiceFinder.Infrastructure](#5-infrastructure-layer--servicefinderinfrastructure)
6. [API Layer — ServiceFinder.API](#6-api-layer--servicefinderapi)
7. [Database Migrations and Seeding](#7-database-migrations-and-seeding)
8. [SignalR Real-Time Integration](#8-signalr-real-time-integration)
9. [Testing Strategy](#9-testing-strategy)
10. [Running the Full Stack](#10-running-the-full-stack)

---

## 1. Prerequisites and Environment Setup

### 1.1 Required Software

| Tool | Version | Purpose |
|------|---------|---------|
| .NET SDK | 10.0+ | Backend runtime and CLI |
| PostgreSQL | 15+ | Primary database |
| PostGIS extension | 3.x | Geospatial queries |
| Docker (optional) | Latest | Containerized PostgreSQL |
| Visual Studio 2022 / Rider / VS Code | Latest | IDE |

### 1.2 PostgreSQL Setup

**Option A — Docker (recommended for development):**

```bash
docker run -d \
  --name servicefinder-db \
  -e POSTGRES_USER=servicefinder \
  -e POSTGRES_PASSWORD=YourStrongPassword123! \
  -e POSTGRES_DB=servicefinder \
  -p 5432:5432 \
  postgis/postgis:15-3.4
```

**Option B — Manual install:**

1. Install PostgreSQL 15+.
2. Create the database and enable PostGIS:

```sql
CREATE DATABASE servicefinder;
\c servicefinder
CREATE EXTENSION postgis;
```

### 1.3 Verify PostGIS

```sql
SELECT PostGIS_Version();
-- Expected: 3.x.x
```

---

## 2. Solution Structure and Project Scaffolding

### 2.1 Create the Solution

Run these commands from inside the repository root (`servicefinder/`):

```bash
mkdir backend && cd backend

dotnet new sln -n ServiceFinder

# Create projects
dotnet new classlib -n ServiceFinder.Domain -o src/ServiceFinder.Domain
dotnet new classlib -n ServiceFinder.Application -o src/ServiceFinder.Application
dotnet new classlib -n ServiceFinder.Infrastructure -o src/ServiceFinder.Infrastructure
dotnet new webapi -n ServiceFinder.API -o src/ServiceFinder.API

# Create test projects
dotnet new xunit -n ServiceFinder.Domain.Tests -o tests/ServiceFinder.Domain.Tests
dotnet new xunit -n ServiceFinder.Application.Tests -o tests/ServiceFinder.Application.Tests
dotnet new xunit -n ServiceFinder.API.Tests -o tests/ServiceFinder.API.Tests

# Add projects to solution
dotnet sln add src/ServiceFinder.Domain/ServiceFinder.Domain.csproj
dotnet sln add src/ServiceFinder.Application/ServiceFinder.Application.csproj
dotnet sln add src/ServiceFinder.Infrastructure/ServiceFinder.Infrastructure.csproj
dotnet sln add src/ServiceFinder.API/ServiceFinder.API.csproj
dotnet sln add tests/ServiceFinder.Domain.Tests/ServiceFinder.Domain.Tests.csproj
dotnet sln add tests/ServiceFinder.Application.Tests/ServiceFinder.Application.Tests.csproj
dotnet sln add tests/ServiceFinder.API.Tests/ServiceFinder.API.Tests.csproj
```

### 2.2 Set Up Project References

The dependency rule is: **outer layers reference inner layers, never the reverse.**

```
API → Application, Infrastructure
Infrastructure → Application, Domain
Application → Domain
Domain → (nothing)
```

```bash
# Application references Domain
dotnet add src/ServiceFinder.Application reference src/ServiceFinder.Domain

# Infrastructure references Domain + Application
dotnet add src/ServiceFinder.Infrastructure reference src/ServiceFinder.Domain
dotnet add src/ServiceFinder.Infrastructure reference src/ServiceFinder.Application

# API references Application + Infrastructure
dotnet add src/ServiceFinder.API reference src/ServiceFinder.Application
dotnet add src/ServiceFinder.API reference src/ServiceFinder.Infrastructure

# Test project references
dotnet add tests/ServiceFinder.Domain.Tests reference src/ServiceFinder.Domain
dotnet add tests/ServiceFinder.Application.Tests reference src/ServiceFinder.Application
dotnet add tests/ServiceFinder.API.Tests reference src/ServiceFinder.API
```

### 2.3 Install NuGet Packages

**ServiceFinder.Domain:**

```bash
cd src/ServiceFinder.Domain
dotnet add package NetTopologySuite --version 2.5.0
```

**ServiceFinder.Application:**

```bash
cd src/ServiceFinder.Application
dotnet add package MediatR --version 12.4.1
dotnet add package FluentValidation --version 11.11.0
dotnet add package FluentValidation.DependencyInjectionExtensions --version 11.11.0
dotnet add package Mapster --version 7.4.0
```

**ServiceFinder.Infrastructure:**

```bash
cd src/ServiceFinder.Infrastructure
dotnet add package Npgsql.EntityFrameworkCore.PostgreSQL --version 10.0.1
dotnet add package Npgsql.EntityFrameworkCore.PostgreSQL.NetTopologySuite --version 10.0.1
dotnet add package Microsoft.EntityFrameworkCore --version 10.0.4
dotnet add package Microsoft.EntityFrameworkCore.Design --version 10.0.4
dotnet add package Microsoft.AspNetCore.Authentication.JwtBearer --version 10.0.3
dotnet add package BCrypt.Net-Next --version 4.0.3
```

**ServiceFinder.API:**

```bash
cd src/ServiceFinder.API
dotnet add package Serilog.AspNetCore --version 8.0.3
dotnet add package Serilog.Sinks.Console --version 6.0.0
dotnet add package Microsoft.EntityFrameworkCore.Design --version 10.0.4
```

**Test projects:**

```bash
cd tests/ServiceFinder.Application.Tests
dotnet add package Moq --version 4.20.72
dotnet add package FluentAssertions --version 7.0.0

cd tests/ServiceFinder.API.Tests
dotnet add package Microsoft.AspNetCore.Mvc.Testing --version 10.0.3
dotnet add package FluentAssertions --version 7.0.0
```

### 2.4 Final Directory Tree

```
backend/
├── ServiceFinder.sln
├── src/
│   ├── ServiceFinder.Domain/
│   │   ├── Common/
│   │   ├── Entities/
│   │   ├── Enums/
│   │   ├── Events/
│   │   ├── Exceptions/
│   │   ├── Repositories/
│   │   └── ValueObjects/
│   ├── ServiceFinder.Application/
│   │   ├── Common/
│   │   │   ├── Behaviors/
│   │   │   ├── DTOs/
│   │   │   ├── Interfaces/
│   │   │   └── Mappings/
│   │   ├── Auth/
│   │   │   ├── Commands/
│   │   │   └── DTOs/
│   │   ├── Categories/
│   │   │   ├── Queries/
│   │   │   └── DTOs/
│   │   ├── Providers/
│   │   │   ├── Commands/
│   │   │   ├── Queries/
│   │   │   └── DTOs/
│   │   ├── Bookings/
│   │   │   ├── Commands/
│   │   │   ├── Queries/
│   │   │   └── DTOs/
│   │   ├── Profile/
│   │   │   ├── Commands/
│   │   │   ├── Queries/
│   │   │   └── DTOs/
│   │   ├── Reviews/
│   │   │   ├── Commands/
│   │   │   ├── Queries/
│   │   │   └── DTOs/
│   │   └── Messages/
│   │       ├── Commands/
│   │       ├── Queries/
│   │       └── DTOs/
│   ├── ServiceFinder.Infrastructure/
│   │   ├── Persistence/
│   │   │   ├── Configurations/
│   │   │   ├── Migrations/
│   │   │   └── Repositories/
│   │   ├── Services/
│   │   └── DependencyInjection.cs
│   └── ServiceFinder.API/
│       ├── Controllers/
│       ├── EventHandlers/
│       ├── Hubs/
│       ├── Middleware/
│       └── Program.cs

```

---

## 3. Domain Layer — ServiceFinder.Domain

The Domain layer contains **zero dependencies on external frameworks** (except NetTopologySuite for the `Point` geometry type). It defines the core business rules, entities, value objects, repository contracts, and domain events.

### 3.1 Common Base Classes

#### `Common/BaseEntity.cs`

```csharp
namespace ServiceFinder.Domain.Common;

public abstract class BaseEntity
{
    public Guid Id { get; protected set; } = Guid.NewGuid();
    public DateTime CreatedAt { get; protected set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; protected set; }

    private readonly List<IDomainEvent> _domainEvents = [];
    public IReadOnlyList<IDomainEvent> DomainEvents => _domainEvents.AsReadOnly();

    public void AddDomainEvent(IDomainEvent domainEvent) => _domainEvents.Add(domainEvent);
    public void ClearDomainEvents() => _domainEvents.Clear();
}
```

#### `Common/IDomainEvent.cs`

```csharp
using MediatR;

namespace ServiceFinder.Domain.Common;

public interface IDomainEvent : INotification { }
```

> **Note:** This is the single exception where the Domain references MediatR — only for the `INotification` marker interface. If you want to be strictly pure, define your own marker interface and map it in the Application layer.

### 3.2 Enums

#### `Enums/BookingStatus.cs`

```csharp
namespace ServiceFinder.Domain.Enums;

public enum BookingStatus
{
    Pending = 0,
    Confirmed = 1,
    InProgress = 2,
    Completed = 3,
    Cancelled = 4
}
```

#### `Enums/UserRole.cs`

```csharp
namespace ServiceFinder.Domain.Enums;

public enum UserRole
{
    Customer = 0,
    Provider = 1,
    Admin = 2
}
```

### 3.3 Value Objects

#### `ValueObjects/Location.cs`

```csharp
using NetTopologySuite.Geometries;

namespace ServiceFinder.Domain.ValueObjects;

public class Location
{
    public double Latitude { get; }
    public double Longitude { get; }
    public Point Coordinates { get; }

    private Location() { } // EF Core

    public Location(double latitude, double longitude)
    {
        if (latitude < -90 || latitude > 90)
            throw new ArgumentOutOfRangeException(nameof(latitude), "Latitude must be between -90 and 90.");
        if (longitude < -180 || longitude > 180)
            throw new ArgumentOutOfRangeException(nameof(longitude), "Longitude must be between -180 and 180.");

        Latitude = latitude;
        Longitude = longitude;
        // SRID 4326 = WGS 84 (GPS coordinate system)
        Coordinates = new Point(longitude, latitude) { SRID = 4326 };
    }
}
```

#### `ValueObjects/TimeSlot.cs`

```csharp
namespace ServiceFinder.Domain.ValueObjects;

public class TimeSlot
{
    public TimeOnly Start { get; }
    public TimeOnly End { get; }

    private TimeSlot() { }

    public TimeSlot(TimeOnly start, TimeOnly end)
    {
        if (end <= start)
            throw new ArgumentException("End time must be after start time.");
        Start = start;
        End = end;
    }

    public bool OverlapsWith(TimeSlot other)
        => Start < other.End && other.Start < End;
}
```

### 3.4 Entities

#### `Entities/User.cs`

```csharp
using ServiceFinder.Domain.Common;
using ServiceFinder.Domain.Enums;

namespace ServiceFinder.Domain.Entities;

public class User : BaseEntity
{
    public string Name { get; private set; } = string.Empty;
    public string Email { get; private set; } = string.Empty;
    public string PasswordHash { get; private set; } = string.Empty;
    public string? Phone { get; private set; }
    public string? AvatarUrl { get; private set; }
    public string? Address { get; private set; }
    public UserRole Role { get; private set; } = UserRole.Customer;
    public string? RefreshToken { get; private set; }
    public DateTime? RefreshTokenExpiryTime { get; private set; }

    // Navigation properties
    public ICollection<Booking> Bookings { get; private set; } = [];
    public ICollection<Review> Reviews { get; private set; } = [];

    private User() { } // EF Core

    public static User Create(string name, string email, string passwordHash, string? phone = null)
    {
        return new User
        {
            Name = name,
            Email = email.ToLowerInvariant(),
            PasswordHash = passwordHash,
            Phone = phone,
        };
    }

    public void UpdateProfile(string? name, string? phone, string? address)
    {
        if (name is not null) Name = name;
        if (phone is not null) Phone = phone;
        if (address is not null) Address = address;
        UpdatedAt = DateTime.UtcNow;
    }

    public void SetRefreshToken(string token, DateTime expiryTime)
    {
        RefreshToken = token;
        RefreshTokenExpiryTime = expiryTime;
    }

    public void RevokeRefreshToken()
    {
        RefreshToken = null;
        RefreshTokenExpiryTime = null;
    }
}
```

#### `Entities/ServiceCategory.cs`

```csharp
using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Entities;

public class ServiceCategory : BaseEntity
{
    public string Name { get; private set; } = string.Empty;
    public string? Description { get; private set; }
    public string? IconUrl { get; private set; }
    public string? Emoji { get; private set; }
    public int? ColorValue { get; private set; }

    // Navigation
    public ICollection<ServiceProvider> Providers { get; private set; } = [];

    private ServiceCategory() { }

    public static ServiceCategory Create(
        string name,
        string? description = null,
        string? iconUrl = null,
        string? emoji = null,
        int? colorValue = null)
    {
        return new ServiceCategory
        {
            Name = name,
            Description = description,
            IconUrl = iconUrl,
            Emoji = emoji,
            ColorValue = colorValue,
        };
    }
}
```

#### `Entities/ServiceProvider.cs`

```csharp
using ServiceFinder.Domain.Common;
using ServiceFinder.Domain.Events;
using ServiceFinder.Domain.ValueObjects;

namespace ServiceFinder.Domain.Entities;

public class ServiceProvider : BaseEntity
{
    public Guid UserId { get; private set; }
    public string Name { get; private set; } = string.Empty;
    public Guid CategoryId { get; private set; }
    public string? Description { get; private set; }
    public string? AvatarUrl { get; private set; }
    public string? CoverImageUrl { get; private set; }
    public string? Phone { get; private set; }
    public string? Bio { get; private set; }
    public bool Verified { get; private set; }
    public string? Specialty { get; private set; }
    public double? PriceMin { get; private set; }
    public double? PriceMax { get; private set; }
    public bool IsAvailable { get; private set; } = true;
    public Location Location { get; private set; } = null!;

    // Navigation
    public User User { get; private set; } = null!;
    public ServiceCategory Category { get; private set; } = null!;
    public ICollection<ProviderService> Services { get; private set; } = [];
    public ICollection<Review> Reviews { get; private set; } = [];
    public ICollection<Booking> Bookings { get; private set; } = [];
    public ICollection<ProviderAvailability> Availabilities { get; private set; } = [];

    private ServiceProvider() { }

    public static ServiceProvider Create(
        Guid userId,
        string name,
        Guid categoryId,
        Location location,
        string? description = null,
        string? phone = null,
        string? bio = null,
        string? specialty = null)
    {
        return new ServiceProvider
        {
            UserId = userId,
            Name = name,
            CategoryId = categoryId,
            Location = location,
            Description = description,
            Phone = phone,
            Bio = bio,
            Specialty = specialty,
        };
    }

    public void UpdateLocation(Location newLocation)
    {
        Location = newLocation;
        UpdatedAt = DateTime.UtcNow;
        AddDomainEvent(new ProviderLocationUpdatedEvent(Id, newLocation.Latitude, newLocation.Longitude));
    }

    public void SetAvailability(bool isAvailable)
    {
        IsAvailable = isAvailable;
        UpdatedAt = DateTime.UtcNow;
    }

    public double CalculateAverageRating()
    {
        if (Reviews.Count == 0) return 0;
        return Math.Round(Reviews.Average(r => r.Rating), 1);
    }
}
```

#### `Entities/ProviderService.cs`

```csharp
using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Entities;

public class ProviderService : BaseEntity
{
    public Guid ProviderId { get; private set; }
    public string Name { get; private set; } = string.Empty;
    public double BasePrice { get; private set; }

    // Navigation
    public ServiceProvider Provider { get; private set; } = null!;

    private ProviderService() { }

    public static ProviderService Create(Guid providerId, string name, double basePrice)
    {
        return new ProviderService
        {
            ProviderId = providerId,
            Name = name,
            BasePrice = basePrice,
        };
    }
}
```

#### `Entities/ProviderAvailability.cs`

```csharp
using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Entities;

public class ProviderAvailability : BaseEntity
{
    public Guid ProviderId { get; private set; }
    public string DayOfWeek { get; private set; } = string.Empty; // "Monday", "Tuesday", etc.
    public string TimeSlot { get; private set; } = string.Empty;  // "09:00-12:00", "13:00-17:00"

    // Navigation
    public ServiceProvider Provider { get; private set; } = null!;

    private ProviderAvailability() { }

    public static ProviderAvailability Create(Guid providerId, string dayOfWeek, string timeSlot)
    {
        return new ProviderAvailability
        {
            ProviderId = providerId,
            DayOfWeek = dayOfWeek,
            TimeSlot = timeSlot,
        };
    }
}
```

#### `Entities/Booking.cs`

```csharp
using ServiceFinder.Domain.Common;
using ServiceFinder.Domain.Enums;
using ServiceFinder.Domain.Events;
using ServiceFinder.Domain.Exceptions;

namespace ServiceFinder.Domain.Entities;

public class Booking : BaseEntity
{
    public Guid UserId { get; private set; }
    public Guid ProviderId { get; private set; }
    public DateTime ScheduledAt { get; private set; }
    public BookingStatus Status { get; private set; } = BookingStatus.Pending;
    public string? Notes { get; private set; }
    public string? ServiceType { get; private set; }
    public string? Address { get; private set; }
    public double? Price { get; private set; }
    public string? TimeSlot { get; private set; }

    // Navigation
    public User User { get; private set; } = null!;
    public ServiceProvider Provider { get; private set; } = null!;

    private Booking() { }

    public static Booking Create(
        Guid userId,
        Guid providerId,
        DateTime scheduledAt,
        string? notes = null,
        string? serviceType = null,
        string? address = null,
        double? price = null,
        string? timeSlot = null)
    {
        if (scheduledAt <= DateTime.UtcNow)
            throw new DomainException("Booking must be scheduled in the future.");

        var booking = new Booking
        {
            UserId = userId,
            ProviderId = providerId,
            ScheduledAt = scheduledAt,
            Notes = notes,
            ServiceType = serviceType,
            Address = address,
            Price = price,
            TimeSlot = timeSlot,
        };

        booking.AddDomainEvent(new BookingCreatedEvent(booking.Id, userId, providerId));
        return booking;
    }

    public void Cancel(Guid requestingUserId)
    {
        if (Status == BookingStatus.Cancelled)
            throw new DomainException("Booking is already cancelled.");

        if (Status == BookingStatus.Completed)
            throw new DomainException("Cannot cancel a completed booking.");

        if (UserId != requestingUserId)
            throw new DomainException("Only the booking owner can cancel.");

        Status = BookingStatus.Cancelled;
        UpdatedAt = DateTime.UtcNow;
    }

    public void Confirm()
    {
        if (Status != BookingStatus.Pending)
            throw new DomainException("Only pending bookings can be confirmed.");
        Status = BookingStatus.Confirmed;
        UpdatedAt = DateTime.UtcNow;
    }

    public bool ConflictsWith(DateTime otherScheduledAt, TimeSpan duration)
    {
        var thisEnd = ScheduledAt.Add(duration);
        var otherEnd = otherScheduledAt.Add(duration);
        return ScheduledAt < otherEnd && otherScheduledAt < thisEnd;
    }
}
```

#### `Entities/Review.cs`

```csharp
using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Entities;

public class Review : BaseEntity
{
    public Guid UserId { get; private set; }
    public Guid ProviderId { get; private set; }
    public double Rating { get; private set; }
    public string Comment { get; private set; } = string.Empty;

    // Navigation
    public User User { get; private set; } = null!;
    public ServiceProvider Provider { get; private set; } = null!;

    private Review() { }

    public static Review Create(Guid userId, Guid providerId, double rating, string comment)
    {
        if (rating < 1 || rating > 5)
            throw new ArgumentOutOfRangeException(nameof(rating), "Rating must be between 1 and 5.");

        return new Review
        {
            UserId = userId,
            ProviderId = providerId,
            Rating = rating,
            Comment = comment,
        };
    }
}
```

#### `Entities/Conversation.cs`

```csharp
using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Entities;

public class Conversation : BaseEntity
{
    public Guid UserId { get; private set; }
    public Guid ProviderId { get; private set; }

    // Navigation
    public User User { get; private set; } = null!;
    public ServiceProvider Provider { get; private set; } = null!;
    public ICollection<Message> Messages { get; private set; } = [];

    private Conversation() { }

    public static Conversation Create(Guid userId, Guid providerId)
    {
        return new Conversation
        {
            UserId = userId,
            ProviderId = providerId,
        };
    }
}
```

#### `Entities/Message.cs`

```csharp
using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Entities;

public class Message : BaseEntity
{
    public Guid ConversationId { get; private set; }
    public Guid SenderId { get; private set; }
    public string Text { get; private set; } = string.Empty;

    // Navigation
    public Conversation Conversation { get; private set; } = null!;

    private Message() { }

    public static Message Create(Guid conversationId, Guid senderId, string text)
    {
        if (string.IsNullOrWhiteSpace(text))
            throw new ArgumentException("Message text cannot be empty.");

        var message = new Message
        {
            ConversationId = conversationId,
            SenderId = senderId,
            Text = text,
        };

        message.AddDomainEvent(new Events.MessageSentEvent(
            message.Id, conversationId, senderId, text, message.CreatedAt));

        return message;
    }
}
```

### 3.5 Domain Events

#### `Events/BookingCreatedEvent.cs`

```csharp
using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Events;

public sealed record BookingCreatedEvent(
    Guid BookingId,
    Guid UserId,
    Guid ProviderId) : IDomainEvent;
```

#### `Events/ProviderLocationUpdatedEvent.cs`

```csharp
using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Events;

public sealed record ProviderLocationUpdatedEvent(
    Guid ProviderId,
    double Latitude,
    double Longitude) : IDomainEvent;
```

#### `Events/MessageSentEvent.cs`

```csharp
using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Events;

public sealed record MessageSentEvent(
    Guid MessageId,
    Guid ConversationId,
    Guid SenderId,
    string Text,
    DateTime Timestamp) : IDomainEvent;
```

### 3.6 Domain Exceptions

#### `Exceptions/DomainException.cs`

```csharp
namespace ServiceFinder.Domain.Exceptions;

public class DomainException : Exception
{
    public DomainException(string message) : base(message) { }
}
```

#### `Exceptions/NotFoundException.cs`

```csharp
namespace ServiceFinder.Domain.Exceptions;

public class NotFoundException : Exception
{
    public NotFoundException(string entityName, object key)
        : base($"{entityName} with key '{key}' was not found.") { }
}
```

#### `Exceptions/BookingConflictException.cs`

```csharp
namespace ServiceFinder.Domain.Exceptions;

public class BookingConflictException : DomainException
{
    public BookingConflictException()
        : base("The requested time slot conflicts with an existing booking.") { }
}
```

### 3.7 Repository Contracts (Interfaces)

#### `Repositories/IUserRepository.cs`

```csharp
using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Domain.Repositories;

public interface IUserRepository
{
    Task<User?> GetByIdAsync(Guid id, CancellationToken ct = default);
    Task<User?> GetByEmailAsync(string email, CancellationToken ct = default);
    Task AddAsync(User user, CancellationToken ct = default);
    Task UpdateAsync(User user, CancellationToken ct = default);
}
```

#### `Repositories/ICategoryRepository.cs`

```csharp
using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Domain.Repositories;

public interface ICategoryRepository
{
    Task<List<ServiceCategory>> GetAllAsync(CancellationToken ct = default);
    Task<ServiceCategory?> GetByIdAsync(Guid id, CancellationToken ct = default);
}
```

#### `Repositories/IProviderRepository.cs`

```csharp
using ServiceFinder.Domain.Entities;
using NetTopologySuite.Geometries;

namespace ServiceFinder.Domain.Repositories;

public interface IProviderRepository
{
    Task<ServiceProvider?> GetByIdAsync(Guid id, CancellationToken ct = default);
    Task<ServiceProvider?> GetByUserIdAsync(Guid userId, CancellationToken ct = default);

    Task<List<ServiceProvider>> GetFilteredAsync(
        Guid? categoryId = null,
        double? maxDistanceKm = null,
        Point? fromPoint = null,
        double? minRating = null,
        bool? availableOnly = null,
        string? searchQuery = null,
        int page = 1,
        int pageSize = 20,
        CancellationToken ct = default);

    Task<List<ServiceProvider>> GetNearbyAsync(
        Point fromPoint,
        double radiusKm,
        Guid? categoryId = null,
        CancellationToken ct = default);

    Task AddAsync(ServiceProvider provider, CancellationToken ct = default);
    Task UpdateAsync(ServiceProvider provider, CancellationToken ct = default);
}
```

#### `Repositories/IBookingRepository.cs`

```csharp
using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Domain.Repositories;

public interface IBookingRepository
{
    Task<Booking?> GetByIdAsync(Guid id, CancellationToken ct = default);
    Task<List<Booking>> GetByUserIdAsync(Guid userId, CancellationToken ct = default);
    Task<bool> HasConflictAsync(Guid providerId, DateTime scheduledAt, TimeSpan duration, CancellationToken ct = default);
    Task AddAsync(Booking booking, CancellationToken ct = default);
    Task UpdateAsync(Booking booking, CancellationToken ct = default);
}
```

#### `Repositories/IReviewRepository.cs`

```csharp
using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Domain.Repositories;

public interface IReviewRepository
{
    Task<List<Review>> GetByProviderIdAsync(Guid providerId, CancellationToken ct = default);
    Task AddAsync(Review review, CancellationToken ct = default);
    Task<bool> HasUserReviewedProviderAsync(Guid userId, Guid providerId, CancellationToken ct = default);
}
```

#### `Repositories/IConversationRepository.cs`

```csharp
using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Domain.Repositories;

public interface IConversationRepository
{
    Task<Conversation?> GetByIdAsync(Guid id, CancellationToken ct = default);
    Task<List<Conversation>> GetByUserIdAsync(Guid userId, CancellationToken ct = default);
    Task<Conversation?> GetByParticipantsAsync(Guid userId, Guid providerId, CancellationToken ct = default);
    Task AddAsync(Conversation conversation, CancellationToken ct = default);
}
```

#### `Repositories/IMessageRepository.cs`

```csharp
using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Domain.Repositories;

public interface IMessageRepository
{
    Task<List<Message>> GetByConversationIdAsync(Guid conversationId, int page = 1, int pageSize = 50, CancellationToken ct = default);
    Task AddAsync(Message message, CancellationToken ct = default);
    Task<int> GetUnreadCountAsync(Guid conversationId, Guid userId, CancellationToken ct = default);
}
```

#### `Repositories/IUnitOfWork.cs`

```csharp
namespace ServiceFinder.Domain.Repositories;

public interface IUnitOfWork
{
    Task<int> SaveChangesAsync(CancellationToken ct = default);
}
```

---

## 4. Application Layer — ServiceFinder.Application

The Application layer contains use cases expressed as Commands (writes) and Queries (reads), validation, DTOs, and MediatR pipeline behaviors.

### 4.1 Common Infrastructure

#### `Common/Interfaces/IJwtService.cs`

```csharp
using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Application.Common.Interfaces;

public interface IJwtService
{
    string GenerateAccessToken(User user);
    string GenerateRefreshToken();
    Guid? ValidateAccessToken(string token);
}
```

#### `Common/Interfaces/ICurrentUserService.cs`

```csharp
namespace ServiceFinder.Application.Common.Interfaces;

public interface ICurrentUserService
{
    Guid? UserId { get; }
    bool IsAuthenticated { get; }
}
```

#### `Common/Behaviors/ValidationBehavior.cs`

```csharp
using FluentValidation;
using MediatR;

namespace ServiceFinder.Application.Common.Behaviors;

public sealed class ValidationBehavior<TRequest, TResponse>
    : IPipelineBehavior<TRequest, TResponse>
    where TRequest : IRequest<TResponse>
{
    private readonly IEnumerable<IValidator<TRequest>> _validators;

    public ValidationBehavior(IEnumerable<IValidator<TRequest>> validators)
        => _validators = validators;

    public async Task<TResponse> Handle(
        TRequest request,
        RequestHandlerDelegate<TResponse> next,
        CancellationToken ct)
    {
        if (!_validators.Any())
            return await next(ct);

        var context = new ValidationContext<TRequest>(request);
        var failures = (await Task.WhenAll(
                _validators.Select(v => v.ValidateAsync(context, ct))))
            .SelectMany(result => result.Errors)
            .Where(f => f is not null)
            .ToList();

        if (failures.Count != 0)
            throw new ValidationException(failures);

        return await next(ct);
    }
}
```

#### `Common/Behaviors/LoggingBehavior.cs`

```csharp
using System.Diagnostics;
using MediatR;
using Microsoft.Extensions.Logging;

namespace ServiceFinder.Application.Common.Behaviors;

public sealed class LoggingBehavior<TRequest, TResponse>
    : IPipelineBehavior<TRequest, TResponse>
    where TRequest : IRequest<TResponse>
{
    private readonly ILogger<LoggingBehavior<TRequest, TResponse>> _logger;

    public LoggingBehavior(ILogger<LoggingBehavior<TRequest, TResponse>> logger)
        => _logger = logger;

    public async Task<TResponse> Handle(
        TRequest request,
        RequestHandlerDelegate<TResponse> next,
        CancellationToken ct)
    {
        var requestName = typeof(TRequest).Name;
        _logger.LogInformation("Handling {RequestName}", requestName);

        var sw = Stopwatch.StartNew();
        var response = await next(ct);
        sw.Stop();

        _logger.LogInformation("Handled {RequestName} in {ElapsedMs}ms",
            requestName, sw.ElapsedMilliseconds);

        return response;
    }
}
```

### 4.2 Auth Feature

#### `Auth/DTOs/AuthResponseDto.cs`

This DTO must match the Flutter `auth_remote_datasource.dart` expectation: `response.data['user']` and `response.data['tokens']`.

```csharp
namespace ServiceFinder.Application.Auth.DTOs;

public sealed record AuthResponseDto(
    UserDto User,
    TokenDto Tokens);

public sealed record UserDto(
    string Id,
    string Name,
    string Email,
    string? Phone,
    string? AvatarUrl);

public sealed record TokenDto(
    string AccessToken,
    string RefreshToken);
```

#### `Auth/Commands/LoginCommand.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Auth.DTOs;

namespace ServiceFinder.Application.Auth.Commands;

public sealed record LoginCommand(
    string Email,
    string Password) : IRequest<AuthResponseDto>;
```

#### `Auth/Commands/LoginCommandValidator.cs`

```csharp
using FluentValidation;

namespace ServiceFinder.Application.Auth.Commands;

public sealed class LoginCommandValidator : AbstractValidator<LoginCommand>
{
    public LoginCommandValidator()
    {
        RuleFor(x => x.Email).NotEmpty().EmailAddress();
        RuleFor(x => x.Password).NotEmpty().MinimumLength(6);
    }
}
```

#### `Auth/Commands/LoginCommandHandler.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Auth.DTOs;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;
using BCrypt.Net;

namespace ServiceFinder.Application.Auth.Commands;

public sealed class LoginCommandHandler : IRequestHandler<LoginCommand, AuthResponseDto>
{
    private readonly IUserRepository _userRepo;
    private readonly IJwtService _jwtService;
    private readonly IUnitOfWork _unitOfWork;

    public LoginCommandHandler(
        IUserRepository userRepo,
        IJwtService jwtService,
        IUnitOfWork unitOfWork)
    {
        _userRepo = userRepo;
        _jwtService = jwtService;
        _unitOfWork = unitOfWork;
    }

    public async Task<AuthResponseDto> Handle(LoginCommand request, CancellationToken ct)
    {
        var user = await _userRepo.GetByEmailAsync(request.Email, ct)
            ?? throw new DomainException("Invalid email or password.");

        if (!BCrypt.Net.BCrypt.Verify(request.Password, user.PasswordHash))
            throw new DomainException("Invalid email or password.");

        var accessToken = _jwtService.GenerateAccessToken(user);
        var refreshToken = _jwtService.GenerateRefreshToken();

        user.SetRefreshToken(refreshToken, DateTime.UtcNow.AddDays(7));
        await _userRepo.UpdateAsync(user, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return new AuthResponseDto(
            new UserDto(user.Id.ToString(), user.Name, user.Email, user.Phone, user.AvatarUrl),
            new TokenDto(accessToken, refreshToken));
    }
}
```

#### `Auth/Commands/RegisterCommand.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Auth.DTOs;

namespace ServiceFinder.Application.Auth.Commands;

public sealed record RegisterCommand(
    string Name,
    string Email,
    string Password) : IRequest<AuthResponseDto>;
```

#### `Auth/Commands/RegisterCommandValidator.cs`

```csharp
using FluentValidation;

namespace ServiceFinder.Application.Auth.Commands;

public sealed class RegisterCommandValidator : AbstractValidator<RegisterCommand>
{
    public RegisterCommandValidator()
    {
        RuleFor(x => x.Name).NotEmpty().MaximumLength(100);
        RuleFor(x => x.Email).NotEmpty().EmailAddress();
        RuleFor(x => x.Password).NotEmpty().MinimumLength(6).MaximumLength(128);
    }
}
```

#### `Auth/Commands/RegisterCommandHandler.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Auth.DTOs;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Auth.Commands;

public sealed class RegisterCommandHandler : IRequestHandler<RegisterCommand, AuthResponseDto>
{
    private readonly IUserRepository _userRepo;
    private readonly IJwtService _jwtService;
    private readonly IUnitOfWork _unitOfWork;

    public RegisterCommandHandler(
        IUserRepository userRepo,
        IJwtService jwtService,
        IUnitOfWork unitOfWork)
    {
        _userRepo = userRepo;
        _jwtService = jwtService;
        _unitOfWork = unitOfWork;
    }

    public async Task<AuthResponseDto> Handle(RegisterCommand request, CancellationToken ct)
    {
        var existing = await _userRepo.GetByEmailAsync(request.Email, ct);
        if (existing is not null)
            throw new DomainException("An account with this email already exists.");

        var passwordHash = BCrypt.Net.BCrypt.HashPassword(request.Password);
        var user = User.Create(request.Name, request.Email, passwordHash);

        var accessToken = _jwtService.GenerateAccessToken(user);
        var refreshToken = _jwtService.GenerateRefreshToken();
        user.SetRefreshToken(refreshToken, DateTime.UtcNow.AddDays(7));

        await _userRepo.AddAsync(user, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return new AuthResponseDto(
            new UserDto(user.Id.ToString(), user.Name, user.Email, user.Phone, user.AvatarUrl),
            new TokenDto(accessToken, refreshToken));
    }
}
```

#### `Auth/Commands/RefreshTokenCommand.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Auth.DTOs;

namespace ServiceFinder.Application.Auth.Commands;

public sealed record RefreshTokenCommand(
    string AccessToken,
    string RefreshToken) : IRequest<TokenDto>;
```

#### `Auth/Commands/RefreshTokenCommandHandler.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Auth.DTOs;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Auth.Commands;

public sealed class RefreshTokenCommandHandler : IRequestHandler<RefreshTokenCommand, TokenDto>
{
    private readonly IUserRepository _userRepo;
    private readonly IJwtService _jwtService;
    private readonly IUnitOfWork _unitOfWork;

    public RefreshTokenCommandHandler(
        IUserRepository userRepo,
        IJwtService jwtService,
        IUnitOfWork unitOfWork)
    {
        _userRepo = userRepo;
        _jwtService = jwtService;
        _unitOfWork = unitOfWork;
    }

    public async Task<TokenDto> Handle(RefreshTokenCommand request, CancellationToken ct)
    {
        var userId = _jwtService.ValidateAccessToken(request.AccessToken)
            ?? throw new DomainException("Invalid access token.");

        var user = await _userRepo.GetByIdAsync(userId, ct)
            ?? throw new NotFoundException("User", userId);

        if (user.RefreshToken != request.RefreshToken || user.RefreshTokenExpiryTime <= DateTime.UtcNow)
            throw new DomainException("Invalid or expired refresh token.");

        var newAccessToken = _jwtService.GenerateAccessToken(user);
        var newRefreshToken = _jwtService.GenerateRefreshToken();

        user.SetRefreshToken(newRefreshToken, DateTime.UtcNow.AddDays(7));
        await _userRepo.UpdateAsync(user, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return new TokenDto(newAccessToken, newRefreshToken);
    }
}
```

### 4.3 Categories Feature

#### `Categories/DTOs/CategoryDto.cs`

Must match Flutter's `CategoryModel.fromJson` — uses **snake_case** keys.

```csharp
using System.Text.Json.Serialization;

namespace ServiceFinder.Application.Categories.DTOs;

public sealed class CategoryDto
{
    [JsonPropertyName("id")]
    public string Id { get; init; } = string.Empty;

    [JsonPropertyName("name")]
    public string Name { get; init; } = string.Empty;

    [JsonPropertyName("description")]
    public string? Description { get; init; }

    [JsonPropertyName("icon_url")]
    public string? IconUrl { get; init; }

    [JsonPropertyName("emoji")]
    public string? Emoji { get; init; }

    [JsonPropertyName("color_value")]
    public int? ColorValue { get; init; }

    [JsonPropertyName("provider_count")]
    public int ProviderCount { get; init; }
}
```

#### `Categories/Queries/GetCategoriesQuery.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Categories.DTOs;

namespace ServiceFinder.Application.Categories.Queries;

public sealed record GetCategoriesQuery : IRequest<List<CategoryDto>>;
```

#### `Categories/Queries/GetCategoriesQueryHandler.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Categories.DTOs;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Categories.Queries;

public sealed class GetCategoriesQueryHandler
    : IRequestHandler<GetCategoriesQuery, List<CategoryDto>>
{
    private readonly ICategoryRepository _repo;

    public GetCategoriesQueryHandler(ICategoryRepository repo) => _repo = repo;

    public async Task<List<CategoryDto>> Handle(GetCategoriesQuery request, CancellationToken ct)
    {
        var categories = await _repo.GetAllAsync(ct);

        return categories.Select(c => new CategoryDto
        {
            Id = c.Id.ToString(),
            Name = c.Name,
            Description = c.Description,
            IconUrl = c.IconUrl,
            Emoji = c.Emoji,
            ColorValue = c.ColorValue,
            ProviderCount = c.Providers.Count,
        }).ToList();
    }
}
```

### 4.4 Providers Feature

#### `Providers/DTOs/ProviderSummaryDto.cs`

Must match Flutter's `ProviderModel.fromJson` — all fields, **snake_case**.

```csharp
using System.Text.Json.Serialization;

namespace ServiceFinder.Application.Providers.DTOs;

public sealed class ProviderSummaryDto
{
    [JsonPropertyName("id")]
    public string Id { get; init; } = string.Empty;

    [JsonPropertyName("name")]
    public string Name { get; init; } = string.Empty;

    [JsonPropertyName("category_id")]
    public string CategoryId { get; init; } = string.Empty;

    [JsonPropertyName("description")]
    public string? Description { get; init; }

    [JsonPropertyName("avatar_url")]
    public string? AvatarUrl { get; init; }

    [JsonPropertyName("phone")]
    public string? Phone { get; init; }

    [JsonPropertyName("latitude")]
    public double Latitude { get; init; }

    [JsonPropertyName("longitude")]
    public double Longitude { get; init; }

    [JsonPropertyName("rating")]
    public double Rating { get; init; }

    [JsonPropertyName("review_count")]
    public int ReviewCount { get; init; }

    [JsonPropertyName("is_available")]
    public bool IsAvailable { get; init; }

    [JsonPropertyName("distance_km")]
    public double? DistanceKm { get; init; }

    [JsonPropertyName("cover_image_url")]
    public string? CoverImageUrl { get; init; }

    [JsonPropertyName("bio")]
    public string? Bio { get; init; }

    [JsonPropertyName("verified")]
    public bool Verified { get; init; }

    [JsonPropertyName("specialty")]
    public string? Specialty { get; init; }

    [JsonPropertyName("price_min")]
    public double? PriceMin { get; init; }

    [JsonPropertyName("price_max")]
    public double? PriceMax { get; init; }

    [JsonPropertyName("services")]
    public List<ProviderServiceDto> Services { get; init; } = [];

    [JsonPropertyName("reviews")]
    public List<ReviewDto> Reviews { get; init; } = [];

    [JsonPropertyName("availability")]
    public Dictionary<string, List<string>> Availability { get; init; } = new();
}

public sealed class ProviderServiceDto
{
    [JsonPropertyName("id")]
    public string Id { get; init; } = string.Empty;

    [JsonPropertyName("name")]
    public string Name { get; init; } = string.Empty;

    [JsonPropertyName("base_price")]
    public double BasePrice { get; init; }
}

public sealed class ReviewDto
{
    [JsonPropertyName("id")]
    public string Id { get; init; } = string.Empty;

    [JsonPropertyName("user_name")]
    public string UserName { get; init; } = string.Empty;

    [JsonPropertyName("user_avatar")]
    public string? UserAvatar { get; init; }

    [JsonPropertyName("rating")]
    public double Rating { get; init; }

    [JsonPropertyName("date")]
    public DateTime Date { get; init; }

    [JsonPropertyName("comment")]
    public string Comment { get; init; } = string.Empty;
}
```

#### `Providers/Queries/GetProvidersQuery.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Providers.DTOs;

namespace ServiceFinder.Application.Providers.Queries;

public sealed record GetProvidersQuery(
    string? CategoryId,
    double? MaxDistanceKm,
    double? MinRating,
    bool? AvailableOnly,
    string? SearchQuery,
    int Page = 1,
    int PageSize = 20,
    double? UserLatitude = null,
    double? UserLongitude = null) : IRequest<List<ProviderSummaryDto>>;
```

#### `Providers/Queries/GetProvidersQueryHandler.cs`

```csharp
using MediatR;
using NetTopologySuite.Geometries;
using ServiceFinder.Application.Providers.DTOs;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Providers.Queries;

public sealed class GetProvidersQueryHandler
    : IRequestHandler<GetProvidersQuery, List<ProviderSummaryDto>>
{
    private readonly IProviderRepository _repo;

    public GetProvidersQueryHandler(IProviderRepository repo) => _repo = repo;

    public async Task<List<ProviderSummaryDto>> Handle(GetProvidersQuery request, CancellationToken ct)
    {
        Point? fromPoint = null;
        if (request.UserLatitude.HasValue && request.UserLongitude.HasValue)
        {
            fromPoint = new Point(request.UserLongitude.Value, request.UserLatitude.Value) { SRID = 4326 };
        }

        Guid? categoryId = request.CategoryId is not null ? Guid.Parse(request.CategoryId) : null;

        var providers = await _repo.GetFilteredAsync(
            categoryId: categoryId,
            maxDistanceKm: request.MaxDistanceKm,
            fromPoint: fromPoint,
            minRating: request.MinRating,
            availableOnly: request.AvailableOnly,
            searchQuery: request.SearchQuery,
            page: request.Page,
            pageSize: request.PageSize,
            ct: ct);

        return providers.Select(p => MapToDto(p, fromPoint)).ToList();
    }

    internal static ProviderSummaryDto MapToDto(Domain.Entities.ServiceProvider p, Point? fromPoint)
    {
        double? distanceKm = null;
        if (fromPoint is not null)
        {
            // Distance in meters (Geography), convert to km
            distanceKm = Math.Round(p.Location.Coordinates.Distance(fromPoint) / 1000.0, 1);
        }

        return new ProviderSummaryDto
        {
            Id = p.Id.ToString(),
            Name = p.Name,
            CategoryId = p.CategoryId.ToString(),
            Description = p.Description,
            AvatarUrl = p.AvatarUrl,
            Phone = p.Phone,
            Latitude = p.Location.Latitude,
            Longitude = p.Location.Longitude,
            Rating = p.CalculateAverageRating(),
            ReviewCount = p.Reviews.Count,
            IsAvailable = p.IsAvailable,
            DistanceKm = distanceKm,
            CoverImageUrl = p.CoverImageUrl,
            Bio = p.Bio,
            Verified = p.Verified,
            Specialty = p.Specialty,
            PriceMin = p.PriceMin,
            PriceMax = p.PriceMax,
            Services = p.Services.Select(s => new ProviderServiceDto
            {
                Id = s.Id.ToString(),
                Name = s.Name,
                BasePrice = s.BasePrice,
            }).ToList(),
            Reviews = p.Reviews.Select(r => new ReviewDto
            {
                Id = r.Id.ToString(),
                UserName = r.User?.Name ?? "Anonymous",
                UserAvatar = r.User?.AvatarUrl,
                Rating = r.Rating,
                Date = r.CreatedAt,
                Comment = r.Comment,
            }).ToList(),
            Availability = p.Availabilities
                .GroupBy(a => a.DayOfWeek)
                .ToDictionary(g => g.Key, g => g.Select(a => a.TimeSlot).ToList()),
        };
    }
}
```

#### `Providers/Queries/GetProviderDetailQuery.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Providers.DTOs;

namespace ServiceFinder.Application.Providers.Queries;

public sealed record GetProviderDetailQuery(string ProviderId) : IRequest<ProviderSummaryDto>;
```

#### `Providers/Queries/GetProviderDetailQueryHandler.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Providers.DTOs;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Providers.Queries;

public sealed class GetProviderDetailQueryHandler
    : IRequestHandler<GetProviderDetailQuery, ProviderSummaryDto>
{
    private readonly IProviderRepository _repo;

    public GetProviderDetailQueryHandler(IProviderRepository repo) => _repo = repo;

    public async Task<ProviderSummaryDto> Handle(GetProviderDetailQuery request, CancellationToken ct)
    {
        var provider = await _repo.GetByIdAsync(Guid.Parse(request.ProviderId), ct)
            ?? throw new NotFoundException("Provider", request.ProviderId);

        return GetProvidersQueryHandler.MapToDto(provider, null);
    }
}
```

#### `Providers/Queries/GetNearbyProvidersQuery.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Providers.DTOs;

namespace ServiceFinder.Application.Providers.Queries;

public sealed record GetNearbyProvidersQuery(
    double Latitude,
    double Longitude,
    double RadiusKm,
    string? CategoryId = null) : IRequest<List<ProviderSummaryDto>>;
```

#### `Providers/Queries/GetNearbyProvidersQueryHandler.cs`

```csharp
using MediatR;
using NetTopologySuite.Geometries;
using ServiceFinder.Application.Providers.DTOs;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Providers.Queries;

public sealed class GetNearbyProvidersQueryHandler
    : IRequestHandler<GetNearbyProvidersQuery, List<ProviderSummaryDto>>
{
    private readonly IProviderRepository _repo;

    public GetNearbyProvidersQueryHandler(IProviderRepository repo) => _repo = repo;

    public async Task<List<ProviderSummaryDto>> Handle(GetNearbyProvidersQuery request, CancellationToken ct)
    {
        var fromPoint = new Point(request.Longitude, request.Latitude) { SRID = 4326 };
        Guid? categoryId = request.CategoryId is not null ? Guid.Parse(request.CategoryId) : null;

        var providers = await _repo.GetNearbyAsync(fromPoint, request.RadiusKm, categoryId, ct);

        return providers
            .Select(p => GetProvidersQueryHandler.MapToDto(p, fromPoint))
            .OrderBy(p => p.DistanceKm)
            .ToList();
    }
}
```

#### `Providers/Commands/UpdateProviderLocationCommand.cs`

```csharp
using MediatR;

namespace ServiceFinder.Application.Providers.Commands;

public sealed record UpdateProviderLocationCommand(
    double Latitude,
    double Longitude) : IRequest<Unit>;
```

#### `Providers/Commands/UpdateProviderLocationCommandHandler.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;
using ServiceFinder.Domain.ValueObjects;

namespace ServiceFinder.Application.Providers.Commands;

public sealed class UpdateProviderLocationCommandHandler
    : IRequestHandler<UpdateProviderLocationCommand, Unit>
{
    private readonly IProviderRepository _providerRepo;
    private readonly ICurrentUserService _currentUser;
    private readonly IUnitOfWork _unitOfWork;

    public UpdateProviderLocationCommandHandler(
        IProviderRepository providerRepo,
        ICurrentUserService currentUser,
        IUnitOfWork unitOfWork)
    {
        _providerRepo = providerRepo;
        _currentUser = currentUser;
        _unitOfWork = unitOfWork;
    }

    public async Task<Unit> Handle(UpdateProviderLocationCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var provider = await _providerRepo.GetByUserIdAsync(userId, ct)
            ?? throw new NotFoundException("Provider", userId);

        provider.UpdateLocation(new Location(request.Latitude, request.Longitude));
        await _providerRepo.UpdateAsync(provider, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return Unit.Value;
    }
}
```

### 4.5 Bookings Feature

#### `Bookings/DTOs/BookingDto.cs`

Must match Flutter's `BookingModel.fromJson` — **snake_case**.

```csharp
using System.Text.Json.Serialization;

namespace ServiceFinder.Application.Bookings.DTOs;

public sealed class BookingDto
{
    [JsonPropertyName("id")]
    public string Id { get; init; } = string.Empty;

    [JsonPropertyName("user_id")]
    public string UserId { get; init; } = string.Empty;

    [JsonPropertyName("provider_id")]
    public string ProviderId { get; init; } = string.Empty;

    [JsonPropertyName("provider_name")]
    public string ProviderName { get; init; } = string.Empty;

    [JsonPropertyName("category_name")]
    public string CategoryName { get; init; } = string.Empty;

    [JsonPropertyName("scheduled_at")]
    public DateTime ScheduledAt { get; init; }

    [JsonPropertyName("status")]
    public string Status { get; init; } = string.Empty;

    [JsonPropertyName("notes")]
    public string? Notes { get; init; }

    [JsonPropertyName("created_at")]
    public DateTime CreatedAt { get; init; }

    [JsonPropertyName("provider_avatar_url")]
    public string? ProviderAvatarUrl { get; init; }

    [JsonPropertyName("service_type")]
    public string? ServiceType { get; init; }

    [JsonPropertyName("address")]
    public string? Address { get; init; }

    [JsonPropertyName("price")]
    public double? Price { get; init; }

    [JsonPropertyName("time_slot")]
    public string? TimeSlot { get; init; }
}
```

#### `Bookings/Commands/CreateBookingCommand.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Bookings.DTOs;

namespace ServiceFinder.Application.Bookings.Commands;

public sealed record CreateBookingCommand(
    string ProviderId,
    DateTime ScheduledAt,
    string? Notes = null) : IRequest<BookingDto>;
```

#### `Bookings/Commands/CreateBookingCommandValidator.cs`

```csharp
using FluentValidation;

namespace ServiceFinder.Application.Bookings.Commands;

public sealed class CreateBookingCommandValidator : AbstractValidator<CreateBookingCommand>
{
    public CreateBookingCommandValidator()
    {
        RuleFor(x => x.ProviderId).NotEmpty();
        RuleFor(x => x.ScheduledAt).GreaterThan(DateTime.UtcNow)
            .WithMessage("Booking must be scheduled in the future.");
    }
}
```

#### `Bookings/Commands/CreateBookingCommandHandler.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Bookings.DTOs;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Bookings.Commands;

public sealed class CreateBookingCommandHandler
    : IRequestHandler<CreateBookingCommand, BookingDto>
{
    private readonly IBookingRepository _bookingRepo;
    private readonly IProviderRepository _providerRepo;
    private readonly ICurrentUserService _currentUser;
    private readonly IUnitOfWork _unitOfWork;

    public CreateBookingCommandHandler(
        IBookingRepository bookingRepo,
        IProviderRepository providerRepo,
        ICurrentUserService currentUser,
        IUnitOfWork unitOfWork)
    {
        _bookingRepo = bookingRepo;
        _providerRepo = providerRepo;
        _currentUser = currentUser;
        _unitOfWork = unitOfWork;
    }

    public async Task<BookingDto> Handle(CreateBookingCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var providerId = Guid.Parse(request.ProviderId);
        var provider = await _providerRepo.GetByIdAsync(providerId, ct)
            ?? throw new NotFoundException("Provider", request.ProviderId);

        // Check for time conflicts (1-hour default booking duration)
        var hasConflict = await _bookingRepo.HasConflictAsync(
            providerId, request.ScheduledAt, TimeSpan.FromHours(1), ct);

        if (hasConflict)
            throw new BookingConflictException();

        var booking = Booking.Create(userId, providerId, request.ScheduledAt, request.Notes);

        await _bookingRepo.AddAsync(booking, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return new BookingDto
        {
            Id = booking.Id.ToString(),
            UserId = userId.ToString(),
            ProviderId = provider.Id.ToString(),
            ProviderName = provider.Name,
            CategoryName = provider.Category?.Name ?? "",
            ScheduledAt = booking.ScheduledAt,
            Status = booking.Status.ToString().ToLowerInvariant(),
            Notes = booking.Notes,
            CreatedAt = booking.CreatedAt,
            ProviderAvatarUrl = provider.AvatarUrl,
            ServiceType = booking.ServiceType,
            Address = booking.Address,
            Price = booking.Price,
            TimeSlot = booking.TimeSlot,
        };
    }
}
```

#### `Bookings/Queries/GetUserBookingsQuery.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Bookings.DTOs;

namespace ServiceFinder.Application.Bookings.Queries;

public sealed record GetUserBookingsQuery : IRequest<List<BookingDto>>;
```

#### `Bookings/Queries/GetUserBookingsQueryHandler.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Bookings.DTOs;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Bookings.Queries;

public sealed class GetUserBookingsQueryHandler
    : IRequestHandler<GetUserBookingsQuery, List<BookingDto>>
{
    private readonly IBookingRepository _repo;
    private readonly ICurrentUserService _currentUser;

    public GetUserBookingsQueryHandler(IBookingRepository repo, ICurrentUserService currentUser)
    {
        _repo = repo;
        _currentUser = currentUser;
    }

    public async Task<List<BookingDto>> Handle(GetUserBookingsQuery request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var bookings = await _repo.GetByUserIdAsync(userId, ct);

        return bookings.Select(b => new BookingDto
        {
            Id = b.Id.ToString(),
            UserId = b.UserId.ToString(),
            ProviderId = b.ProviderId.ToString(),
            ProviderName = b.Provider?.Name ?? "",
            CategoryName = b.Provider?.Category?.Name ?? "",
            ScheduledAt = b.ScheduledAt,
            Status = b.Status.ToString().ToLowerInvariant(),
            Notes = b.Notes,
            CreatedAt = b.CreatedAt,
            ProviderAvatarUrl = b.Provider?.AvatarUrl,
            ServiceType = b.ServiceType,
            Address = b.Address,
            Price = b.Price,
            TimeSlot = b.TimeSlot,
        }).ToList();
    }
}
```

#### `Bookings/Commands/CancelBookingCommand.cs`

```csharp
using MediatR;

namespace ServiceFinder.Application.Bookings.Commands;

public sealed record CancelBookingCommand(string BookingId) : IRequest<Unit>;
```

#### `Bookings/Commands/CancelBookingCommandHandler.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Bookings.Commands;

public sealed class CancelBookingCommandHandler : IRequestHandler<CancelBookingCommand, Unit>
{
    private readonly IBookingRepository _repo;
    private readonly ICurrentUserService _currentUser;
    private readonly IUnitOfWork _unitOfWork;

    public CancelBookingCommandHandler(
        IBookingRepository repo,
        ICurrentUserService currentUser,
        IUnitOfWork unitOfWork)
    {
        _repo = repo;
        _currentUser = currentUser;
        _unitOfWork = unitOfWork;
    }

    public async Task<Unit> Handle(CancelBookingCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var booking = await _repo.GetByIdAsync(Guid.Parse(request.BookingId), ct)
            ?? throw new NotFoundException("Booking", request.BookingId);

        booking.Cancel(userId);
        await _repo.UpdateAsync(booking, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return Unit.Value;
    }
}
```

### 4.6 Reviews Feature

#### `Reviews/Commands/CreateReviewCommand.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Providers.DTOs;

namespace ServiceFinder.Application.Reviews.Commands;

public sealed record CreateReviewCommand(
    string ProviderId,
    double Rating,
    string Comment) : IRequest<ReviewDto>;
```

#### `Reviews/Commands/CreateReviewCommandValidator.cs`

```csharp
using FluentValidation;

namespace ServiceFinder.Application.Reviews.Commands;

public sealed class CreateReviewCommandValidator : AbstractValidator<CreateReviewCommand>
{
    public CreateReviewCommandValidator()
    {
        RuleFor(x => x.ProviderId).NotEmpty();
        RuleFor(x => x.Rating).InclusiveBetween(1, 5);
        RuleFor(x => x.Comment).NotEmpty().MaximumLength(1000);
    }
}
```

#### `Reviews/Commands/CreateReviewCommandHandler.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Application.Providers.DTOs;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Reviews.Commands;

public sealed class CreateReviewCommandHandler : IRequestHandler<CreateReviewCommand, ReviewDto>
{
    private readonly IReviewRepository _reviewRepo;
    private readonly IUserRepository _userRepo;
    private readonly ICurrentUserService _currentUser;
    private readonly IUnitOfWork _unitOfWork;

    public CreateReviewCommandHandler(
        IReviewRepository reviewRepo,
        IUserRepository userRepo,
        ICurrentUserService currentUser,
        IUnitOfWork unitOfWork)
    {
        _reviewRepo = reviewRepo;
        _userRepo = userRepo;
        _currentUser = currentUser;
        _unitOfWork = unitOfWork;
    }

    public async Task<ReviewDto> Handle(CreateReviewCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var providerId = Guid.Parse(request.ProviderId);

        var alreadyReviewed = await _reviewRepo.HasUserReviewedProviderAsync(userId, providerId, ct);
        if (alreadyReviewed)
            throw new DomainException("You have already reviewed this provider.");

        var user = await _userRepo.GetByIdAsync(userId, ct)
            ?? throw new NotFoundException("User", userId);

        var review = Review.Create(userId, providerId, request.Rating, request.Comment);

        await _reviewRepo.AddAsync(review, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return new ReviewDto
        {
            Id = review.Id.ToString(),
            UserName = user.Name,
            UserAvatar = user.AvatarUrl,
            Rating = review.Rating,
            Date = review.CreatedAt,
            Comment = review.Comment,
        };
    }
}
```

#### `Reviews/Queries/GetProviderReviewsQuery.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Providers.DTOs;

namespace ServiceFinder.Application.Reviews.Queries;

public sealed record GetProviderReviewsQuery(string ProviderId) : IRequest<List<ReviewDto>>;
```

#### `Reviews/Queries/GetProviderReviewsQueryHandler.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Providers.DTOs;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Reviews.Queries;

public sealed class GetProviderReviewsQueryHandler
    : IRequestHandler<GetProviderReviewsQuery, List<ReviewDto>>
{
    private readonly IReviewRepository _repo;

    public GetProviderReviewsQueryHandler(IReviewRepository repo) => _repo = repo;

    public async Task<List<ReviewDto>> Handle(GetProviderReviewsQuery request, CancellationToken ct)
    {
        var reviews = await _repo.GetByProviderIdAsync(Guid.Parse(request.ProviderId), ct);

        return reviews.Select(r => new ReviewDto
        {
            Id = r.Id.ToString(),
            UserName = r.User?.Name ?? "Anonymous",
            UserAvatar = r.User?.AvatarUrl,
            Rating = r.Rating,
            Date = r.CreatedAt,
            Comment = r.Comment,
        }).ToList();
    }
}
```

### 4.7 Profile Feature

#### `Profile/DTOs/ProfileDto.cs`

Must match Flutter's `ProfileModel.fromJson` — **snake_case**.

```csharp
using System.Text.Json.Serialization;

namespace ServiceFinder.Application.Profile.DTOs;

public sealed class ProfileDto
{
    [JsonPropertyName("id")]
    public string Id { get; init; } = string.Empty;

    [JsonPropertyName("name")]
    public string Name { get; init; } = string.Empty;

    [JsonPropertyName("email")]
    public string Email { get; init; } = string.Empty;

    [JsonPropertyName("phone")]
    public string? Phone { get; init; }

    [JsonPropertyName("avatar_url")]
    public string? AvatarUrl { get; init; }

    [JsonPropertyName("address")]
    public string? Address { get; init; }

    [JsonPropertyName("location")]
    public string? Location { get; init; }

    [JsonPropertyName("total_bookings")]
    public int TotalBookings { get; init; }

    [JsonPropertyName("providers_saved")]
    public int ProvidersSaved { get; init; }

    [JsonPropertyName("reviews_given")]
    public int ReviewsGiven { get; init; }
}
```

#### `Profile/Queries/GetProfileQuery.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Profile.DTOs;

namespace ServiceFinder.Application.Profile.Queries;

public sealed record GetProfileQuery : IRequest<ProfileDto>;
```

#### `Profile/Queries/GetProfileQueryHandler.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Application.Profile.DTOs;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Profile.Queries;

public sealed class GetProfileQueryHandler : IRequestHandler<GetProfileQuery, ProfileDto>
{
    private readonly IUserRepository _userRepo;
    private readonly ICurrentUserService _currentUser;

    public GetProfileQueryHandler(IUserRepository userRepo, ICurrentUserService currentUser)
    {
        _userRepo = userRepo;
        _currentUser = currentUser;
    }

    public async Task<ProfileDto> Handle(GetProfileQuery request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var user = await _userRepo.GetByIdAsync(userId, ct)
            ?? throw new NotFoundException("User", userId);

        return new ProfileDto
        {
            Id = user.Id.ToString(),
            Name = user.Name,
            Email = user.Email,
            Phone = user.Phone,
            AvatarUrl = user.AvatarUrl,
            Address = user.Address,
            TotalBookings = user.Bookings.Count,
            ReviewsGiven = user.Reviews.Count,
        };
    }
}
```

#### `Profile/Commands/UpdateProfileCommand.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Profile.DTOs;

namespace ServiceFinder.Application.Profile.Commands;

public sealed record UpdateProfileCommand(
    string? Name,
    string? Phone,
    string? Address) : IRequest<ProfileDto>;
```

#### `Profile/Commands/UpdateProfileCommandHandler.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Application.Profile.DTOs;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Profile.Commands;

public sealed class UpdateProfileCommandHandler : IRequestHandler<UpdateProfileCommand, ProfileDto>
{
    private readonly IUserRepository _userRepo;
    private readonly ICurrentUserService _currentUser;
    private readonly IUnitOfWork _unitOfWork;

    public UpdateProfileCommandHandler(
        IUserRepository userRepo,
        ICurrentUserService currentUser,
        IUnitOfWork unitOfWork)
    {
        _userRepo = userRepo;
        _currentUser = currentUser;
        _unitOfWork = unitOfWork;
    }

    public async Task<ProfileDto> Handle(UpdateProfileCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var user = await _userRepo.GetByIdAsync(userId, ct)
            ?? throw new NotFoundException("User", userId);

        user.UpdateProfile(request.Name, request.Phone, request.Address);
        await _userRepo.UpdateAsync(user, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return new ProfileDto
        {
            Id = user.Id.ToString(),
            Name = user.Name,
            Email = user.Email,
            Phone = user.Phone,
            AvatarUrl = user.AvatarUrl,
            Address = user.Address,
            TotalBookings = user.Bookings.Count,
            ReviewsGiven = user.Reviews.Count,
        };
    }
}
```

### 4.8 Messaging Feature

#### `Messages/DTOs/ConversationDto.cs`

Must match the Flutter `ConversationEntity` fields — **snake_case**.

```csharp
using System.Text.Json.Serialization;

namespace ServiceFinder.Application.Messages.DTOs;

public sealed class ConversationDto
{
    [JsonPropertyName("id")]
    public string Id { get; init; } = string.Empty;

    [JsonPropertyName("provider_id")]
    public string ProviderId { get; init; } = string.Empty;

    [JsonPropertyName("provider_name")]
    public string ProviderName { get; init; } = string.Empty;

    [JsonPropertyName("provider_specialty")]
    public string ProviderSpecialty { get; init; } = string.Empty;

    [JsonPropertyName("provider_avatar_url")]
    public string ProviderAvatarUrl { get; init; } = string.Empty;

    [JsonPropertyName("last_message")]
    public string LastMessage { get; init; } = string.Empty;

    [JsonPropertyName("last_message_time")]
    public DateTime LastMessageTime { get; init; }

    [JsonPropertyName("unread_count")]
    public int UnreadCount { get; init; }

    [JsonPropertyName("is_online")]
    public bool IsOnline { get; init; }
}
```

#### `Messages/DTOs/MessageDto.cs`

```csharp
using System.Text.Json.Serialization;

namespace ServiceFinder.Application.Messages.DTOs;

public sealed class MessageDto
{
    [JsonPropertyName("id")]
    public string Id { get; init; } = string.Empty;

    [JsonPropertyName("conversation_id")]
    public string ConversationId { get; init; } = string.Empty;

    [JsonPropertyName("sender_id")]
    public string SenderId { get; init; } = string.Empty;

    [JsonPropertyName("text")]
    public string Text { get; init; } = string.Empty;

    [JsonPropertyName("timestamp")]
    public DateTime Timestamp { get; init; }

    [JsonPropertyName("is_from_user")]
    public bool IsFromUser { get; init; }
}
```

#### `Messages/Queries/GetConversationsQuery.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Messages.DTOs;

namespace ServiceFinder.Application.Messages.Queries;

public sealed record GetConversationsQuery : IRequest<List<ConversationDto>>;
```

#### `Messages/Queries/GetConversationsQueryHandler.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Application.Messages.DTOs;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Messages.Queries;

public sealed class GetConversationsQueryHandler
    : IRequestHandler<GetConversationsQuery, List<ConversationDto>>
{
    private readonly IConversationRepository _conversationRepo;
    private readonly IMessageRepository _messageRepo;
    private readonly ICurrentUserService _currentUser;

    public GetConversationsQueryHandler(
        IConversationRepository conversationRepo,
        IMessageRepository messageRepo,
        ICurrentUserService currentUser)
    {
        _conversationRepo = conversationRepo;
        _messageRepo = messageRepo;
        _currentUser = currentUser;
    }

    public async Task<List<ConversationDto>> Handle(GetConversationsQuery request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var conversations = await _conversationRepo.GetByUserIdAsync(userId, ct);

        var result = new List<ConversationDto>();
        foreach (var conv in conversations)
        {
            var lastMessage = conv.Messages
                .OrderByDescending(m => m.CreatedAt)
                .FirstOrDefault();

            var unreadCount = await _messageRepo.GetUnreadCountAsync(conv.Id, userId, ct);

            result.Add(new ConversationDto
            {
                Id = conv.Id.ToString(),
                ProviderId = conv.ProviderId.ToString(),
                ProviderName = conv.Provider?.Name ?? "",
                ProviderSpecialty = conv.Provider?.Specialty ?? "",
                ProviderAvatarUrl = conv.Provider?.AvatarUrl ?? "",
                LastMessage = lastMessage?.Text ?? "",
                LastMessageTime = lastMessage?.CreatedAt ?? conv.CreatedAt,
                UnreadCount = unreadCount,
                IsOnline = false, // Updated via SignalR presence tracking
            });
        }

        return result.OrderByDescending(c => c.LastMessageTime).ToList();
    }
}
```

#### `Messages/Queries/GetMessagesQuery.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Messages.DTOs;

namespace ServiceFinder.Application.Messages.Queries;

public sealed record GetMessagesQuery(
    string ConversationId,
    int Page = 1,
    int PageSize = 50) : IRequest<List<MessageDto>>;
```

#### `Messages/Queries/GetMessagesQueryHandler.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Application.Messages.DTOs;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Messages.Queries;

public sealed class GetMessagesQueryHandler
    : IRequestHandler<GetMessagesQuery, List<MessageDto>>
{
    private readonly IMessageRepository _messageRepo;
    private readonly IConversationRepository _conversationRepo;
    private readonly ICurrentUserService _currentUser;

    public GetMessagesQueryHandler(
        IMessageRepository messageRepo,
        IConversationRepository conversationRepo,
        ICurrentUserService currentUser)
    {
        _messageRepo = messageRepo;
        _conversationRepo = conversationRepo;
        _currentUser = currentUser;
    }

    public async Task<List<MessageDto>> Handle(GetMessagesQuery request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var conversationId = Guid.Parse(request.ConversationId);
        var conversation = await _conversationRepo.GetByIdAsync(conversationId, ct)
            ?? throw new NotFoundException("Conversation", request.ConversationId);

        // Verify the user is a participant
        if (conversation.UserId != userId)
            throw new DomainException("You are not a participant of this conversation.");

        var messages = await _messageRepo.GetByConversationIdAsync(
            conversationId, request.Page, request.PageSize, ct);

        return messages.Select(m => new MessageDto
        {
            Id = m.Id.ToString(),
            ConversationId = m.ConversationId.ToString(),
            SenderId = m.SenderId.ToString(),
            Text = m.Text,
            Timestamp = m.CreatedAt,
            IsFromUser = m.SenderId == userId,
        }).ToList();
    }
}
```

#### `Messages/Commands/SendMessageCommand.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Messages.DTOs;

namespace ServiceFinder.Application.Messages.Commands;

public sealed record SendMessageCommand(
    string ConversationId,
    string Text) : IRequest<MessageDto>;
```

#### `Messages/Commands/SendMessageCommandValidator.cs`

```csharp
using FluentValidation;

namespace ServiceFinder.Application.Messages.Commands;

public sealed class SendMessageCommandValidator : AbstractValidator<SendMessageCommand>
{
    public SendMessageCommandValidator()
    {
        RuleFor(x => x.ConversationId).NotEmpty();
        RuleFor(x => x.Text).NotEmpty().MaximumLength(4000);
    }
}
```

#### `Messages/Commands/SendMessageCommandHandler.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Application.Messages.DTOs;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Messages.Commands;

public sealed class SendMessageCommandHandler : IRequestHandler<SendMessageCommand, MessageDto>
{
    private readonly IConversationRepository _conversationRepo;
    private readonly IMessageRepository _messageRepo;
    private readonly ICurrentUserService _currentUser;
    private readonly IUnitOfWork _unitOfWork;

    public SendMessageCommandHandler(
        IConversationRepository conversationRepo,
        IMessageRepository messageRepo,
        ICurrentUserService currentUser,
        IUnitOfWork unitOfWork)
    {
        _conversationRepo = conversationRepo;
        _messageRepo = messageRepo;
        _currentUser = currentUser;
        _unitOfWork = unitOfWork;
    }

    public async Task<MessageDto> Handle(SendMessageCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var conversationId = Guid.Parse(request.ConversationId);
        var conversation = await _conversationRepo.GetByIdAsync(conversationId, ct)
            ?? throw new NotFoundException("Conversation", request.ConversationId);

        if (conversation.UserId != userId)
            throw new DomainException("You are not a participant of this conversation.");

        var message = Message.Create(conversationId, userId, request.Text);

        await _messageRepo.AddAsync(message, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return new MessageDto
        {
            Id = message.Id.ToString(),
            ConversationId = message.ConversationId.ToString(),
            SenderId = message.SenderId.ToString(),
            Text = message.Text,
            Timestamp = message.CreatedAt,
            IsFromUser = true,
        };
    }
}
```

#### `Messages/Commands/CreateConversationCommand.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Messages.DTOs;

namespace ServiceFinder.Application.Messages.Commands;

public sealed record CreateConversationCommand(
    string ProviderId) : IRequest<ConversationDto>;
```

#### `Messages/Commands/CreateConversationCommandHandler.cs`

```csharp
using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Application.Messages.DTOs;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Messages.Commands;

public sealed class CreateConversationCommandHandler
    : IRequestHandler<CreateConversationCommand, ConversationDto>
{
    private readonly IConversationRepository _conversationRepo;
    private readonly IProviderRepository _providerRepo;
    private readonly ICurrentUserService _currentUser;
    private readonly IUnitOfWork _unitOfWork;

    public CreateConversationCommandHandler(
        IConversationRepository conversationRepo,
        IProviderRepository providerRepo,
        ICurrentUserService currentUser,
        IUnitOfWork unitOfWork)
    {
        _conversationRepo = conversationRepo;
        _providerRepo = providerRepo;
        _currentUser = currentUser;
        _unitOfWork = unitOfWork;
    }

    public async Task<ConversationDto> Handle(CreateConversationCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var providerId = Guid.Parse(request.ProviderId);
        var provider = await _providerRepo.GetByIdAsync(providerId, ct)
            ?? throw new NotFoundException("Provider", request.ProviderId);

        // Return existing conversation if one already exists
        var existing = await _conversationRepo.GetByParticipantsAsync(userId, providerId, ct);
        if (existing is not null)
        {
            return new ConversationDto
            {
                Id = existing.Id.ToString(),
                ProviderId = provider.Id.ToString(),
                ProviderName = provider.Name,
                ProviderSpecialty = provider.Specialty ?? "",
                ProviderAvatarUrl = provider.AvatarUrl ?? "",
                LastMessage = "",
                LastMessageTime = existing.CreatedAt,
                UnreadCount = 0,
                IsOnline = false,
            };
        }

        var conversation = Conversation.Create(userId, providerId);
        await _conversationRepo.AddAsync(conversation, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return new ConversationDto
        {
            Id = conversation.Id.ToString(),
            ProviderId = provider.Id.ToString(),
            ProviderName = provider.Name,
            ProviderSpecialty = provider.Specialty ?? "",
            ProviderAvatarUrl = provider.AvatarUrl ?? "",
            LastMessage = "",
            LastMessageTime = conversation.CreatedAt,
            UnreadCount = 0,
            IsOnline = false,
        };
    }
}
```

### 4.9 Application DependencyInjection

#### `DependencyInjection.cs` (in ServiceFinder.Application root)

```csharp
using FluentValidation;
using MediatR;
using Microsoft.Extensions.DependencyInjection;
using ServiceFinder.Application.Common.Behaviors;

namespace ServiceFinder.Application;

public static class DependencyInjection
{
    public static IServiceCollection AddApplicationServices(this IServiceCollection services)
    {
        var assembly = typeof(DependencyInjection).Assembly;

        services.AddMediatR(cfg => cfg.RegisterServicesFromAssembly(assembly));
        services.AddValidatorsFromAssembly(assembly);

        services.AddTransient(typeof(IPipelineBehavior<,>), typeof(LoggingBehavior<,>));
        services.AddTransient(typeof(IPipelineBehavior<,>), typeof(ValidationBehavior<,>));

        return services;
    }
}
```

---

## 5. Infrastructure Layer — ServiceFinder.Infrastructure

The Infrastructure layer implements repository contracts, EF Core persistence, JWT token generation, and external service integrations.

### 5.1 DbContext

#### `Persistence/AppDbContext.cs`

```csharp
using Microsoft.EntityFrameworkCore;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Infrastructure.Persistence;

public class AppDbContext : DbContext, IUnitOfWork
{
    public DbSet<User> Users => Set<User>();
    public DbSet<ServiceCategory> ServiceCategories => Set<ServiceCategory>();
    public DbSet<ServiceProvider> ServiceProviders => Set<ServiceProvider>();
    public DbSet<ProviderService> ProviderServices => Set<ProviderService>();
    public DbSet<ProviderAvailability> ProviderAvailabilities => Set<ProviderAvailability>();
    public DbSet<Booking> Bookings => Set<Booking>();
    public DbSet<Review> Reviews => Set<Review>();
    public DbSet<Conversation> Conversations => Set<Conversation>();
    public DbSet<Message> Messages => Set<Message>();

    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options) { }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.HasPostgresExtension("postgis");
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(AppDbContext).Assembly);
        base.OnModelCreating(modelBuilder);
    }
}
```

### 5.2 Entity Configurations

Each entity gets its own `IEntityTypeConfiguration<T>` to keep `DbContext` clean.

#### `Persistence/Configurations/UserConfiguration.cs`

```csharp
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Infrastructure.Persistence.Configurations;

public class UserConfiguration : IEntityTypeConfiguration<User>
{
    public void Configure(EntityTypeBuilder<User> builder)
    {
        builder.ToTable("users");

        builder.HasKey(u => u.Id);
        builder.Property(u => u.Id).HasColumnName("id");
        builder.Property(u => u.Name).HasColumnName("name").HasMaxLength(100).IsRequired();
        builder.Property(u => u.Email).HasColumnName("email").HasMaxLength(255).IsRequired();
        builder.Property(u => u.PasswordHash).HasColumnName("password_hash").IsRequired();
        builder.Property(u => u.Phone).HasColumnName("phone").HasMaxLength(20);
        builder.Property(u => u.AvatarUrl).HasColumnName("avatar_url").HasMaxLength(500);
        builder.Property(u => u.Address).HasColumnName("address").HasMaxLength(500);
        builder.Property(u => u.Role).HasColumnName("role").HasConversion<string>();
        builder.Property(u => u.RefreshToken).HasColumnName("refresh_token");
        builder.Property(u => u.RefreshTokenExpiryTime).HasColumnName("refresh_token_expiry");
        builder.Property(u => u.CreatedAt).HasColumnName("created_at");
        builder.Property(u => u.UpdatedAt).HasColumnName("updated_at");

        builder.HasIndex(u => u.Email).IsUnique();

        builder.Ignore(u => u.DomainEvents);
    }
}
```

#### `Persistence/Configurations/ServiceCategoryConfiguration.cs`

```csharp
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Infrastructure.Persistence.Configurations;

public class ServiceCategoryConfiguration : IEntityTypeConfiguration<ServiceCategory>
{
    public void Configure(EntityTypeBuilder<ServiceCategory> builder)
    {
        builder.ToTable("service_categories");

        builder.HasKey(c => c.Id);
        builder.Property(c => c.Id).HasColumnName("id");
        builder.Property(c => c.Name).HasColumnName("name").HasMaxLength(100).IsRequired();
        builder.Property(c => c.Description).HasColumnName("description").HasMaxLength(500);
        builder.Property(c => c.IconUrl).HasColumnName("icon_url").HasMaxLength(500);
        builder.Property(c => c.Emoji).HasColumnName("emoji").HasMaxLength(10);
        builder.Property(c => c.ColorValue).HasColumnName("color_value");
        builder.Property(c => c.CreatedAt).HasColumnName("created_at");
        builder.Property(c => c.UpdatedAt).HasColumnName("updated_at");

        builder.Ignore(c => c.DomainEvents);
    }
}
```

#### `Persistence/Configurations/ServiceProviderConfiguration.cs`

```csharp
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

        // Spatial index on coordinates
        builder.HasIndex("Location_Coordinates")
            .HasDatabaseName("ix_service_providers_coordinates");

        builder.Ignore(p => p.DomainEvents);
    }
}
```

#### `Persistence/Configurations/ProviderServiceConfiguration.cs`

```csharp
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Infrastructure.Persistence.Configurations;

public class ProviderServiceConfiguration : IEntityTypeConfiguration<ProviderService>
{
    public void Configure(EntityTypeBuilder<ProviderService> builder)
    {
        builder.ToTable("provider_services");

        builder.HasKey(s => s.Id);
        builder.Property(s => s.Id).HasColumnName("id");
        builder.Property(s => s.ProviderId).HasColumnName("provider_id");
        builder.Property(s => s.Name).HasColumnName("name").HasMaxLength(200).IsRequired();
        builder.Property(s => s.BasePrice).HasColumnName("base_price");
        builder.Property(s => s.CreatedAt).HasColumnName("created_at");
        builder.Property(s => s.UpdatedAt).HasColumnName("updated_at");

        builder.HasOne(s => s.Provider)
            .WithMany(p => p.Services)
            .HasForeignKey(s => s.ProviderId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.Ignore(s => s.DomainEvents);
    }
}
```

#### `Persistence/Configurations/ProviderAvailabilityConfiguration.cs`

```csharp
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
```

#### `Persistence/Configurations/BookingConfiguration.cs`

```csharp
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
```

#### `Persistence/Configurations/ReviewConfiguration.cs`

```csharp
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Infrastructure.Persistence.Configurations;

public class ReviewConfiguration : IEntityTypeConfiguration<Review>
{
    public void Configure(EntityTypeBuilder<Review> builder)
    {
        builder.ToTable("reviews");

        builder.HasKey(r => r.Id);
        builder.Property(r => r.Id).HasColumnName("id");
        builder.Property(r => r.UserId).HasColumnName("user_id");
        builder.Property(r => r.ProviderId).HasColumnName("provider_id");
        builder.Property(r => r.Rating).HasColumnName("rating");
        builder.Property(r => r.Comment).HasColumnName("comment").HasMaxLength(2000).IsRequired();
        builder.Property(r => r.CreatedAt).HasColumnName("created_at");
        builder.Property(r => r.UpdatedAt).HasColumnName("updated_at");

        builder.HasOne(r => r.User)
            .WithMany(u => u.Reviews)
            .HasForeignKey(r => r.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(r => r.Provider)
            .WithMany(p => p.Reviews)
            .HasForeignKey(r => r.ProviderId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasIndex(r => new { r.UserId, r.ProviderId }).IsUnique();

        builder.Ignore(r => r.DomainEvents);
    }
}
```

#### `Persistence/Configurations/ConversationConfiguration.cs`

```csharp
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Infrastructure.Persistence.Configurations;

public class ConversationConfiguration : IEntityTypeConfiguration<Conversation>
{
    public void Configure(EntityTypeBuilder<Conversation> builder)
    {
        builder.ToTable("conversations");

        builder.HasKey(c => c.Id);
        builder.Property(c => c.Id).HasColumnName("id");
        builder.Property(c => c.UserId).HasColumnName("user_id");
        builder.Property(c => c.ProviderId).HasColumnName("provider_id");
        builder.Property(c => c.CreatedAt).HasColumnName("created_at");
        builder.Property(c => c.UpdatedAt).HasColumnName("updated_at");

        builder.HasOne(c => c.User).WithMany().HasForeignKey(c => c.UserId);
        builder.HasOne(c => c.Provider).WithMany().HasForeignKey(c => c.ProviderId);

        builder.HasIndex(c => new { c.UserId, c.ProviderId }).IsUnique();

        builder.Ignore(c => c.DomainEvents);
    }
}
```

#### `Persistence/Configurations/MessageConfiguration.cs`

```csharp
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Infrastructure.Persistence.Configurations;

public class MessageConfiguration : IEntityTypeConfiguration<Message>
{
    public void Configure(EntityTypeBuilder<Message> builder)
    {
        builder.ToTable("messages");

        builder.HasKey(m => m.Id);
        builder.Property(m => m.Id).HasColumnName("id");
        builder.Property(m => m.ConversationId).HasColumnName("conversation_id");
        builder.Property(m => m.SenderId).HasColumnName("sender_id");
        builder.Property(m => m.Text).HasColumnName("text").HasMaxLength(4000).IsRequired();
        builder.Property(m => m.CreatedAt).HasColumnName("created_at");
        builder.Property(m => m.UpdatedAt).HasColumnName("updated_at");

        builder.HasOne(m => m.Conversation)
            .WithMany(c => c.Messages)
            .HasForeignKey(m => m.ConversationId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.Ignore(m => m.DomainEvents);
    }
}
```

### 5.3 Repository Implementations

#### `Persistence/Repositories/UserRepository.cs`

```csharp
using Microsoft.EntityFrameworkCore;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Infrastructure.Persistence.Repositories;

public class UserRepository : IUserRepository
{
    private readonly AppDbContext _db;

    public UserRepository(AppDbContext db) => _db = db;

    public async Task<User?> GetByIdAsync(Guid id, CancellationToken ct = default)
        => await _db.Users
            .Include(u => u.Bookings)
            .Include(u => u.Reviews)
            .FirstOrDefaultAsync(u => u.Id == id, ct);

    public async Task<User?> GetByEmailAsync(string email, CancellationToken ct = default)
        => await _db.Users.FirstOrDefaultAsync(
            u => u.Email == email.ToLowerInvariant(), ct);

    public async Task AddAsync(User user, CancellationToken ct = default)
        => await _db.Users.AddAsync(user, ct);

    public Task UpdateAsync(User user, CancellationToken ct = default)
    {
        _db.Users.Update(user);
        return Task.CompletedTask;
    }
}
```

#### `Persistence/Repositories/CategoryRepository.cs`

```csharp
using Microsoft.EntityFrameworkCore;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Infrastructure.Persistence.Repositories;

public class CategoryRepository : ICategoryRepository
{
    private readonly AppDbContext _db;

    public CategoryRepository(AppDbContext db) => _db = db;

    public async Task<List<ServiceCategory>> GetAllAsync(CancellationToken ct = default)
        => await _db.ServiceCategories
            .Include(c => c.Providers)
            .OrderBy(c => c.Name)
            .ToListAsync(ct);

    public async Task<ServiceCategory?> GetByIdAsync(Guid id, CancellationToken ct = default)
        => await _db.ServiceCategories.FindAsync([id], ct);
}
```

#### `Persistence/Repositories/ProviderRepository.cs`

```csharp
using Microsoft.EntityFrameworkCore;
using NetTopologySuite.Geometries;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Infrastructure.Persistence.Repositories;

public class ProviderRepository : IProviderRepository
{
    private readonly AppDbContext _db;

    public ProviderRepository(AppDbContext db) => _db = db;

    public async Task<ServiceProvider?> GetByIdAsync(Guid id, CancellationToken ct = default)
        => await FullQuery().FirstOrDefaultAsync(p => p.Id == id, ct);

    public async Task<ServiceProvider?> GetByUserIdAsync(Guid userId, CancellationToken ct = default)
        => await FullQuery().FirstOrDefaultAsync(p => p.UserId == userId, ct);

    public async Task<List<ServiceProvider>> GetFilteredAsync(
        Guid? categoryId = null,
        double? maxDistanceKm = null,
        Point? fromPoint = null,
        double? minRating = null,
        bool? availableOnly = null,
        string? searchQuery = null,
        int page = 1,
        int pageSize = 20,
        CancellationToken ct = default)
    {
        var query = FullQuery();

        if (categoryId.HasValue)
            query = query.Where(p => p.CategoryId == categoryId.Value);

        if (availableOnly == true)
            query = query.Where(p => p.IsAvailable);

        if (!string.IsNullOrWhiteSpace(searchQuery))
            query = query.Where(p =>
                EF.Functions.ILike(p.Name, $"%{searchQuery}%") ||
                (p.Description != null && EF.Functions.ILike(p.Description, $"%{searchQuery}%")) ||
                (p.Specialty != null && EF.Functions.ILike(p.Specialty, $"%{searchQuery}%")));

        if (fromPoint is not null && maxDistanceKm.HasValue)
        {
            var radiusMeters = maxDistanceKm.Value * 1000;
            query = query.Where(p => p.Location.Coordinates.IsWithinDistance(fromPoint, radiusMeters));
        }

        // Pagination
        query = query.Skip((page - 1) * pageSize).Take(pageSize);

        var results = await query.ToListAsync(ct);

        // Post-filter by rating (computed from Reviews collection)
        if (minRating.HasValue)
            results = results.Where(p => p.CalculateAverageRating() >= minRating.Value).ToList();

        return results;
    }

    public async Task<List<ServiceProvider>> GetNearbyAsync(
        Point fromPoint,
        double radiusKm,
        Guid? categoryId = null,
        CancellationToken ct = default)
    {
        var radiusMeters = radiusKm * 1000;

        var query = FullQuery()
            .Where(p => p.Location.Coordinates.IsWithinDistance(fromPoint, radiusMeters));

        if (categoryId.HasValue)
            query = query.Where(p => p.CategoryId == categoryId.Value);

        return await query.ToListAsync(ct);
    }

    public async Task AddAsync(ServiceProvider provider, CancellationToken ct = default)
        => await _db.ServiceProviders.AddAsync(provider, ct);

    public Task UpdateAsync(ServiceProvider provider, CancellationToken ct = default)
    {
        _db.ServiceProviders.Update(provider);
        return Task.CompletedTask;
    }

    private IQueryable<ServiceProvider> FullQuery()
        => _db.ServiceProviders
            .Include(p => p.Category)
            .Include(p => p.Services)
            .Include(p => p.Reviews).ThenInclude(r => r.User)
            .Include(p => p.Availabilities)
            .AsSplitQuery();
}
```

#### `Persistence/Repositories/BookingRepository.cs`

```csharp
using Microsoft.EntityFrameworkCore;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Enums;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Infrastructure.Persistence.Repositories;

public class BookingRepository : IBookingRepository
{
    private readonly AppDbContext _db;

    public BookingRepository(AppDbContext db) => _db = db;

    public async Task<Booking?> GetByIdAsync(Guid id, CancellationToken ct = default)
        => await _db.Bookings
            .Include(b => b.Provider).ThenInclude(p => p.Category)
            .FirstOrDefaultAsync(b => b.Id == id, ct);

    public async Task<List<Booking>> GetByUserIdAsync(Guid userId, CancellationToken ct = default)
        => await _db.Bookings
            .Include(b => b.Provider).ThenInclude(p => p.Category)
            .Where(b => b.UserId == userId)
            .OrderByDescending(b => b.ScheduledAt)
            .ToListAsync(ct);

    public async Task<bool> HasConflictAsync(
        Guid providerId, DateTime scheduledAt, TimeSpan duration, CancellationToken ct = default)
    {
        var windowStart = scheduledAt;
        var windowEnd = scheduledAt.Add(duration);

        return await _db.Bookings.AnyAsync(b =>
            b.ProviderId == providerId &&
            b.Status != BookingStatus.Cancelled &&
            b.ScheduledAt < windowEnd &&
            b.ScheduledAt.Add(duration) > windowStart, ct);
    }

    public async Task AddAsync(Booking booking, CancellationToken ct = default)
        => await _db.Bookings.AddAsync(booking, ct);

    public Task UpdateAsync(Booking booking, CancellationToken ct = default)
    {
        _db.Bookings.Update(booking);
        return Task.CompletedTask;
    }
}
```

#### `Persistence/Repositories/ReviewRepository.cs`

```csharp
using Microsoft.EntityFrameworkCore;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Infrastructure.Persistence.Repositories;

public class ReviewRepository : IReviewRepository
{
    private readonly AppDbContext _db;

    public ReviewRepository(AppDbContext db) => _db = db;

    public async Task<List<Review>> GetByProviderIdAsync(Guid providerId, CancellationToken ct = default)
        => await _db.Reviews
            .Include(r => r.User)
            .Where(r => r.ProviderId == providerId)
            .OrderByDescending(r => r.CreatedAt)
            .ToListAsync(ct);

    public async Task AddAsync(Review review, CancellationToken ct = default)
        => await _db.Reviews.AddAsync(review, ct);

    public async Task<bool> HasUserReviewedProviderAsync(
        Guid userId, Guid providerId, CancellationToken ct = default)
        => await _db.Reviews.AnyAsync(
            r => r.UserId == userId && r.ProviderId == providerId, ct);
}
```

#### `Persistence/Repositories/ConversationRepository.cs`

```csharp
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
            .Include(c => c.Provider)
            .Include(c => c.Messages)
            .Where(c => c.UserId == userId)
            .ToListAsync(ct);

    public async Task<Conversation?> GetByParticipantsAsync(
        Guid userId, Guid providerId, CancellationToken ct = default)
        => await _db.Conversations
            .Include(c => c.Provider)
            .FirstOrDefaultAsync(c => c.UserId == userId && c.ProviderId == providerId, ct);

    public async Task AddAsync(Conversation conversation, CancellationToken ct = default)
        => await _db.Conversations.AddAsync(conversation, ct);
}
```

#### `Persistence/Repositories/MessageRepository.cs`

```csharp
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
```

### 5.4 JWT Service

#### `Services/JwtService.cs`

```csharp
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using Microsoft.Extensions.Configuration;
using Microsoft.IdentityModel.Tokens;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Infrastructure.Services;

public class JwtService : IJwtService
{
    private readonly IConfiguration _configuration;

    public JwtService(IConfiguration configuration) => _configuration = configuration;

    public string GenerateAccessToken(User user)
    {
        var key = new SymmetricSecurityKey(
            Encoding.UTF8.GetBytes(_configuration["JwtSettings:SecretKey"]!));
        var credentials = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

        var claims = new[]
        {
            new Claim(JwtRegisteredClaimNames.Sub, user.Id.ToString()),
            new Claim(JwtRegisteredClaimNames.Email, user.Email),
            new Claim(ClaimTypes.Name, user.Name),
            new Claim(ClaimTypes.Role, user.Role.ToString()),
            new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString()),
        };

        var expiryMinutes = int.Parse(
            _configuration["JwtSettings:ExpiryMinutes"] ?? "60");

        var token = new JwtSecurityToken(
            issuer: _configuration["JwtSettings:Issuer"],
            audience: _configuration["JwtSettings:Audience"],
            claims: claims,
            expires: DateTime.UtcNow.AddMinutes(expiryMinutes),
            signingCredentials: credentials);

        return new JwtSecurityTokenHandler().WriteToken(token);
    }

    public string GenerateRefreshToken()
    {
        var randomBytes = new byte[64];
        using var rng = RandomNumberGenerator.Create();
        rng.GetBytes(randomBytes);
        return Convert.ToBase64String(randomBytes);
    }

    public Guid? ValidateAccessToken(string token)
    {
        try
        {
            var key = new SymmetricSecurityKey(
                Encoding.UTF8.GetBytes(_configuration["JwtSettings:SecretKey"]!));

            var tokenHandler = new JwtSecurityTokenHandler();
            tokenHandler.ValidateToken(token, new TokenValidationParameters
            {
                ValidateIssuerSigningKey = true,
                IssuerSigningKey = key,
                ValidateIssuer = true,
                ValidIssuer = _configuration["JwtSettings:Issuer"],
                ValidateAudience = true,
                ValidAudience = _configuration["JwtSettings:Audience"],
                ValidateLifetime = false, // Allow expired tokens for refresh
            }, out _);

            var jwtToken = tokenHandler.ReadJwtToken(token);
            var userId = jwtToken.Claims.First(c => c.Type == JwtRegisteredClaimNames.Sub).Value;
            return Guid.Parse(userId);
        }
        catch
        {
            return null;
        }
    }
}
```

### 5.5 CurrentUserService

#### `Services/CurrentUserService.cs`

```csharp
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Microsoft.AspNetCore.Http;
using ServiceFinder.Application.Common.Interfaces;

namespace ServiceFinder.Infrastructure.Services;

public class CurrentUserService : ICurrentUserService
{
    private readonly IHttpContextAccessor _httpContextAccessor;

    public CurrentUserService(IHttpContextAccessor httpContextAccessor)
        => _httpContextAccessor = httpContextAccessor;

    public Guid? UserId
    {
        get
        {
            var sub = _httpContextAccessor.HttpContext?.User
                .FindFirstValue(ClaimTypes.NameIdentifier)
                ?? _httpContextAccessor.HttpContext?.User
                    .FindFirstValue(JwtRegisteredClaimNames.Sub);

            return sub is not null ? Guid.Parse(sub) : null;
        }
    }

    public bool IsAuthenticated
        => _httpContextAccessor.HttpContext?.User.Identity?.IsAuthenticated ?? false;
}
```

### 5.6 Infrastructure DependencyInjection

#### `DependencyInjection.cs`

```csharp
using System.Text;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.IdentityModel.Tokens;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Repositories;
using ServiceFinder.Infrastructure.Persistence;
using ServiceFinder.Infrastructure.Persistence.Repositories;
using ServiceFinder.Infrastructure.Services;

namespace ServiceFinder.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructureServices(
        this IServiceCollection services,
        IConfiguration configuration)
    {
        // DbContext
        services.AddDbContext<AppDbContext>(options =>
            options.UseNpgsql(
                configuration.GetConnectionString("DefaultConnection"),
                npgsqlOptions => npgsqlOptions.UseNetTopologySuite()));

        // Repositories
        services.AddScoped<IUserRepository, UserRepository>();
        services.AddScoped<ICategoryRepository, CategoryRepository>();
        services.AddScoped<IProviderRepository, ProviderRepository>();
        services.AddScoped<IBookingRepository, BookingRepository>();
        services.AddScoped<IReviewRepository, ReviewRepository>();
        services.AddScoped<IConversationRepository, ConversationRepository>();
        services.AddScoped<IMessageRepository, MessageRepository>();
        services.AddScoped<IUnitOfWork>(sp => sp.GetRequiredService<AppDbContext>());

        // Services
        services.AddScoped<IJwtService, JwtService>();
        services.AddScoped<ICurrentUserService, CurrentUserService>();

        // Authentication
        var jwtKey = configuration["JwtSettings:SecretKey"]!;
        services.AddAuthentication(options =>
        {
            options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
            options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
        })
        .AddJwtBearer(options =>
        {
            options.TokenValidationParameters = new TokenValidationParameters
            {
                ValidateIssuerSigningKey = true,
                IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtKey)),
                ValidateIssuer = true,
                ValidIssuer = configuration["JwtSettings:Issuer"],
                ValidateAudience = true,
                ValidAudience = configuration["JwtSettings:Audience"],
                ValidateLifetime = true,
                ClockSkew = TimeSpan.Zero,
            };

            // Allow SignalR to receive token via query string
            options.Events = new JwtBearerEvents
            {
                OnMessageReceived = context =>
                {
                    var accessToken = context.Request.Query["access_token"];
                    var path = context.HttpContext.Request.Path;
                    if (!string.IsNullOrEmpty(accessToken) && path.StartsWithSegments("/hubs"))
                    {
                        context.Token = accessToken;
                    }
                    return Task.CompletedTask;
                }
            };
        });

        return services;
    }
}
```

---

## 6. API Layer — ServiceFinder.API

The API layer is the entry point. It configures the HTTP pipeline, defines controllers, error handling middleware, and the SignalR hub.

### 6.1 Configuration

#### `appsettings.json`

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Host=localhost;Port=5432;Database=servicefinder;Username=servicefinder;Password=YourStrongPassword123!"
  },
  "JwtSettings": {
    "SecretKey": "YourSuperSecretKeyThatIsAtLeast32Characters!",
    "Issuer": "ServiceFinder",
    "Audience": "ServiceFinderApp",
    "ExpiryMinutes": 60
  },
  "Logging": {
    "LogLevel": {
      "Default": "Information",
      "Microsoft.AspNetCore": "Warning"
    }
  },
  "AllowedHosts": "*"
}
```

#### `appsettings.Development.json`

```json
{
  "Logging": {
    "LogLevel": {
      "Default": "Debug",
      "Microsoft.EntityFrameworkCore": "Information"
    }
  }
}
```

### 6.2 Exception Handling Middleware

#### `Middleware/ExceptionHandlingMiddleware.cs`

Maps domain exceptions to RFC 7807 ProblemDetails responses.

```csharp
using System.Text.Json;
using FluentValidation;
using Microsoft.AspNetCore.Mvc;
using ServiceFinder.Domain.Exceptions;

namespace ServiceFinder.API.Middleware;

public class ExceptionHandlingMiddleware
{
    private readonly RequestDelegate _next;
    private readonly ILogger<ExceptionHandlingMiddleware> _logger;

    public ExceptionHandlingMiddleware(RequestDelegate next, ILogger<ExceptionHandlingMiddleware> logger)
    {
        _next = next;
        _logger = logger;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        try
        {
            await _next(context);
        }
        catch (Exception ex)
        {
            await HandleExceptionAsync(context, ex);
        }
    }

    private async Task HandleExceptionAsync(HttpContext context, Exception exception)
    {
        var (statusCode, problemDetails) = exception switch
        {
            ValidationException validationEx => (
                StatusCodes.Status400BadRequest,
                new ProblemDetails
                {
                    Title = "Validation Error",
                    Status = StatusCodes.Status400BadRequest,
                    Detail = "One or more validation errors occurred.",
                    Extensions = { ["errors"] = validationEx.Errors
                        .GroupBy(e => e.PropertyName)
                        .ToDictionary(g => g.Key, g => g.Select(e => e.ErrorMessage).ToArray()) }
                }),

            DomainException domainEx => (
                StatusCodes.Status400BadRequest,
                new ProblemDetails
                {
                    Title = "Bad Request",
                    Status = StatusCodes.Status400BadRequest,
                    Detail = domainEx.Message,
                }),

            BookingConflictException conflictEx => (
                StatusCodes.Status409Conflict,
                new ProblemDetails
                {
                    Title = "Conflict",
                    Status = StatusCodes.Status409Conflict,
                    Detail = conflictEx.Message,
                }),

            NotFoundException notFoundEx => (
                StatusCodes.Status404NotFound,
                new ProblemDetails
                {
                    Title = "Not Found",
                    Status = StatusCodes.Status404NotFound,
                    Detail = notFoundEx.Message,
                }),

            _ => (
                StatusCodes.Status500InternalServerError,
                new ProblemDetails
                {
                    Title = "Internal Server Error",
                    Status = StatusCodes.Status500InternalServerError,
                    Detail = "An unexpected error occurred.",
                })
        };

        if (statusCode == StatusCodes.Status500InternalServerError)
            _logger.LogError(exception, "Unhandled exception");
        else
            _logger.LogWarning(exception, "Handled exception: {Message}", exception.Message);

        context.Response.StatusCode = statusCode;
        context.Response.ContentType = "application/problem+json";

        var json = JsonSerializer.Serialize(problemDetails, new JsonSerializerOptions
        {
            PropertyNamingPolicy = JsonNamingPolicy.SnakeCaseLower,
        });

        await context.Response.WriteAsync(json);
    }
}
```

### 6.3 Controllers

#### `Controllers/AuthController.cs`

```csharp
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using ServiceFinder.Application.Auth.Commands;

namespace ServiceFinder.API.Controllers;

[ApiController]
[Route("auth")]
public class AuthController : ControllerBase
{
    private readonly IMediator _mediator;

    public AuthController(IMediator mediator) => _mediator = mediator;

    [HttpPost("login")]
    [AllowAnonymous]
    public async Task<IActionResult> Login([FromBody] LoginCommand command, CancellationToken ct)
    {
        var result = await _mediator.Send(command, ct);
        return Ok(result);
    }

    [HttpPost("register")]
    [AllowAnonymous]
    public async Task<IActionResult> Register([FromBody] RegisterCommand command, CancellationToken ct)
    {
        var result = await _mediator.Send(command, ct);
        return Ok(result);
    }

    [HttpPost("refresh")]
    [AllowAnonymous]
    public async Task<IActionResult> RefreshToken([FromBody] RefreshTokenCommand command, CancellationToken ct)
    {
        var result = await _mediator.Send(command, ct);
        return Ok(result);
    }

    [HttpPost("logout")]
    [Authorize]
    public IActionResult Logout()
    {
        // Client-side token removal; optionally revoke refresh token server-side
        return NoContent();
    }
}
```

#### `Controllers/CategoriesController.cs`

```csharp
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using ServiceFinder.Application.Categories.Queries;

namespace ServiceFinder.API.Controllers;

[ApiController]
[Route("categories")]
[Authorize]
public class CategoriesController : ControllerBase
{
    private readonly IMediator _mediator;

    public CategoriesController(IMediator mediator) => _mediator = mediator;

    [HttpGet]
    public async Task<IActionResult> GetAll(CancellationToken ct)
    {
        var result = await _mediator.Send(new GetCategoriesQuery(), ct);
        return Ok(result);
    }
}
```

#### `Controllers/ProvidersController.cs`

```csharp
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using ServiceFinder.Application.Providers.Commands;
using ServiceFinder.Application.Providers.Queries;

namespace ServiceFinder.API.Controllers;

[ApiController]
[Route("providers")]
[Authorize]
public class ProvidersController : ControllerBase
{
    private readonly IMediator _mediator;

    public ProvidersController(IMediator mediator) => _mediator = mediator;

    [HttpGet]
    public async Task<IActionResult> GetProviders(
        [FromQuery(Name = "category_id")] string? categoryId,
        [FromQuery(Name = "max_distance_km")] double? maxDistanceKm,
        [FromQuery(Name = "min_rating")] double? minRating,
        [FromQuery(Name = "available_only")] bool? availableOnly,
        [FromQuery(Name = "search_query")] string? searchQuery,
        [FromQuery] int page = 1,
        [FromQuery(Name = "page_size")] int pageSize = 20,
        [FromQuery(Name = "latitude")] double? latitude = null,
        [FromQuery(Name = "longitude")] double? longitude = null,
        CancellationToken ct = default)
    {
        var query = new GetProvidersQuery(
            categoryId, maxDistanceKm, minRating, availableOnly, searchQuery,
            page, pageSize, latitude, longitude);

        var result = await _mediator.Send(query, ct);
        return Ok(result);
    }

    [HttpGet("{id}")]
    public async Task<IActionResult> GetById(string id, CancellationToken ct)
    {
        var result = await _mediator.Send(new GetProviderDetailQuery(id), ct);
        return Ok(result);
    }

    [HttpGet("nearby")]
    public async Task<IActionResult> GetNearby(
        [FromQuery] double latitude,
        [FromQuery] double longitude,
        [FromQuery(Name = "radius_km")] double radiusKm,
        [FromQuery(Name = "category_id")] string? categoryId,
        CancellationToken ct)
    {
        var query = new GetNearbyProvidersQuery(latitude, longitude, radiusKm, categoryId);
        var result = await _mediator.Send(query, ct);
        return Ok(result);
    }

    [HttpPatch("location")]
    public async Task<IActionResult> UpdateLocation(
        [FromBody] UpdateProviderLocationCommand command,
        CancellationToken ct)
    {
        await _mediator.Send(command, ct);
        return NoContent();
    }
}
```

#### `Controllers/BookingsController.cs`

```csharp
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using ServiceFinder.Application.Bookings.Commands;
using ServiceFinder.Application.Bookings.Queries;

namespace ServiceFinder.API.Controllers;

[ApiController]
[Route("bookings")]
[Authorize]
public class BookingsController : ControllerBase
{
    private readonly IMediator _mediator;

    public BookingsController(IMediator mediator) => _mediator = mediator;

    [HttpGet]
    public async Task<IActionResult> GetUserBookings(CancellationToken ct)
    {
        var result = await _mediator.Send(new GetUserBookingsQuery(), ct);
        return Ok(result);
    }

    [HttpPost]
    public async Task<IActionResult> Create([FromBody] CreateBookingCommand command, CancellationToken ct)
    {
        var result = await _mediator.Send(command, ct);
        return CreatedAtAction(nameof(GetUserBookings), new { id = result.Id }, result);
    }

    [HttpPost("{id}/cancel")]
    public async Task<IActionResult> Cancel(string id, CancellationToken ct)
    {
        await _mediator.Send(new CancelBookingCommand(id), ct);
        return NoContent();
    }
}
```

#### `Controllers/ReviewsController.cs`

```csharp
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using ServiceFinder.Application.Reviews.Commands;
using ServiceFinder.Application.Reviews.Queries;

namespace ServiceFinder.API.Controllers;

[ApiController]
[Authorize]
public class ReviewsController : ControllerBase
{
    private readonly IMediator _mediator;

    public ReviewsController(IMediator mediator) => _mediator = mediator;

    [HttpGet("providers/{providerId}/reviews")]
    public async Task<IActionResult> GetByProvider(string providerId, CancellationToken ct)
    {
        var result = await _mediator.Send(new GetProviderReviewsQuery(providerId), ct);
        return Ok(result);
    }

    [HttpPost("providers/{providerId}/reviews")]
    public async Task<IActionResult> Create(
        string providerId,
        [FromBody] CreateReviewRequest request,
        CancellationToken ct)
    {
        var command = new CreateReviewCommand(providerId, request.Rating, request.Comment);
        var result = await _mediator.Send(command, ct);
        return Created(string.Empty, result);
    }
}

public sealed record CreateReviewRequest(double Rating, string Comment);
```

#### `Controllers/ProfileController.cs`

```csharp
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using ServiceFinder.Application.Profile.Commands;
using ServiceFinder.Application.Profile.Queries;

namespace ServiceFinder.API.Controllers;

[ApiController]
[Route("profile")]
[Authorize]
public class ProfileController : ControllerBase
{
    private readonly IMediator _mediator;

    public ProfileController(IMediator mediator) => _mediator = mediator;

    [HttpGet]
    public async Task<IActionResult> Get(CancellationToken ct)
    {
        var result = await _mediator.Send(new GetProfileQuery(), ct);
        return Ok(result);
    }

    [HttpPatch]
    public async Task<IActionResult> Update([FromBody] UpdateProfileCommand command, CancellationToken ct)
    {
        var result = await _mediator.Send(command, ct);
        return Ok(result);
    }
}
```

#### `Controllers/MessagesController.cs`

```csharp
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using ServiceFinder.Application.Messages.Commands;
using ServiceFinder.Application.Messages.Queries;

namespace ServiceFinder.API.Controllers;

[ApiController]
[Route("messages")]
[Authorize]
public class MessagesController : ControllerBase
{
    private readonly IMediator _mediator;

    public MessagesController(IMediator mediator) => _mediator = mediator;

    /// <summary>
    /// Get all conversations for the current user.
    /// </summary>
    [HttpGet("conversations")]
    public async Task<IActionResult> GetConversations(CancellationToken ct)
    {
        var result = await _mediator.Send(new GetConversationsQuery(), ct);
        return Ok(result);
    }

    /// <summary>
    /// Create or retrieve an existing conversation with a provider.
    /// </summary>
    [HttpPost("conversations")]
    public async Task<IActionResult> CreateConversation(
        [FromBody] CreateConversationCommand command,
        CancellationToken ct)
    {
        var result = await _mediator.Send(command, ct);
        return Ok(result);
    }

    /// <summary>
    /// Get messages for a specific conversation (paginated, oldest first).
    /// </summary>
    [HttpGet("conversations/{conversationId}/messages")]
    public async Task<IActionResult> GetMessages(
        string conversationId,
        [FromQuery] int page = 1,
        [FromQuery(Name = "page_size")] int pageSize = 50,
        CancellationToken ct = default)
    {
        var result = await _mediator.Send(
            new GetMessagesQuery(conversationId, page, pageSize), ct);
        return Ok(result);
    }

    /// <summary>
    /// Send a message in a conversation. Also broadcasts via SignalR ChatHub.
    /// </summary>
    [HttpPost("conversations/{conversationId}/messages")]
    public async Task<IActionResult> SendMessage(
        string conversationId,
        [FromBody] SendMessageRequest request,
        CancellationToken ct)
    {
        var command = new SendMessageCommand(conversationId, request.Text);
        var result = await _mediator.Send(command, ct);
        return Created(string.Empty, result);
    }
}

public sealed record SendMessageRequest(string Text);
```

### 6.4 Program.cs

```csharp
using Serilog;
using ServiceFinder.API.Middleware;
using ServiceFinder.Application;
using ServiceFinder.Infrastructure;
using ServiceFinder.API.Hubs;

var builder = WebApplication.CreateBuilder(args);

// Serilog
builder.Host.UseSerilog((context, config) =>
    config.ReadFrom.Configuration(context.Configuration)
          .WriteTo.Console());

// Layer-specific DI
builder.Services.AddApplicationServices();
builder.Services.AddInfrastructureServices(builder.Configuration);

// ASP.NET Core
builder.Services.AddControllers()
    .AddJsonOptions(options =>
    {
        options.JsonSerializerOptions.PropertyNamingPolicy =
            System.Text.Json.JsonNamingPolicy.SnakeCaseLower;
    });

builder.Services.AddHttpContextAccessor();
builder.Services.AddSignalR();

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

builder.Services.AddCors(options =>
{
    options.AddDefaultPolicy(policy =>
        policy.AllowAnyOrigin().AllowAnyMethod().AllowAnyHeader());
});

var app = builder.Build();

// Middleware pipeline
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseMiddleware<ExceptionHandlingMiddleware>();
app.UseCors();
app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();
app.MapHub<LocationHub>("/hubs/location");
app.MapHub<ChatHub>("/hubs/chat");

app.Run();

// Required for WebApplicationFactory in integration tests
public partial class Program { }
```

---

## 7. Database Migrations and Seeding

### 7.1 Create the Initial Migration

From the `backend/` directory:

```bash
dotnet ef migrations add InitialCreate \
  --project src/ServiceFinder.Infrastructure \
  --startup-project src/ServiceFinder.API \
  --output-dir Persistence/Migrations
```

### 7.2 Apply the Migration

```bash
dotnet ef database update \
  --project src/ServiceFinder.Infrastructure \
  --startup-project src/ServiceFinder.API
```

### 7.3 Seed Data

Create a seeder that runs on startup (development only).

#### `Persistence/DataSeeder.cs` (in ServiceFinder.Infrastructure)

```csharp
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.ValueObjects;

namespace ServiceFinder.Infrastructure.Persistence;

public static class DataSeeder
{
    public static async Task SeedAsync(IServiceProvider serviceProvider)
    {
        using var scope = serviceProvider.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();

        await db.Database.MigrateAsync();

        if (await db.ServiceCategories.AnyAsync())
            return; // Already seeded

        // ── Categories ──
        var plumbing = ServiceCategory.Create("Plumbing", "Plumbing services", emoji: "\U0001F6BF", colorValue: 0xFF1E88E5);
        var electrical = ServiceCategory.Create("Electrical", "Electrical services", emoji: "\u26A1", colorValue: 0xFFFFA726);
        var cleaning = ServiceCategory.Create("Cleaning", "Cleaning services", emoji: "\U0001F9F9", colorValue: 0xFF66BB6A);
        var gardening = ServiceCategory.Create("Gardening", "Gardening and landscaping", emoji: "\U0001F33F", colorValue: 0xFF43A047);
        var painting = ServiceCategory.Create("Painting", "Interior and exterior painting", emoji: "\U0001F3A8", colorValue: 0xFFAB47BC);
        var carpentry = ServiceCategory.Create("Carpentry", "Woodworking and furniture", emoji: "\U0001FA9A", colorValue: 0xFF8D6E63);
        var moving = ServiceCategory.Create("Moving", "Moving and hauling", emoji: "\U0001F69A", colorValue: 0xFFEF5350);
        var hvac = ServiceCategory.Create("HVAC", "Heating, ventilation, and air conditioning", emoji: "\u2744\uFE0F", colorValue: 0xFF29B6F6);

        db.ServiceCategories.AddRange(plumbing, electrical, cleaning, gardening, painting, carpentry, moving, hvac);

        // ── Users ──
        var customerHash = BCrypt.Net.BCrypt.HashPassword("password123");
        var customer = User.Create("Alex", "alex@example.com", customerHash, "+40712345678");

        var providerHashes = Enumerable.Range(0, 4).Select(_ => BCrypt.Net.BCrypt.HashPassword("provider123")).ToArray();
        var providerUser1 = User.Create("Maria Ionescu", "maria@example.com", providerHashes[0]);
        var providerUser2 = User.Create("Ion Popescu", "ion@example.com", providerHashes[1]);
        var providerUser3 = User.Create("Elena Dumitrescu", "elena@example.com", providerHashes[2]);
        var providerUser4 = User.Create("Andrei Vasile", "andrei@example.com", providerHashes[3]);

        db.Users.AddRange(customer, providerUser1, providerUser2, providerUser3, providerUser4);
        await db.SaveChangesAsync();

        // ── Providers ──
        var p1 = ServiceProvider.Create(
            providerUser1.Id, "Maria Ionescu", plumbing.Id,
            new Location(44.4268, 26.1025),
            description: "Expert plumber with 10+ years experience",
            phone: "+40711111111",
            bio: "Certified plumber specializing in residential and commercial installations.",
            specialty: "Emergency Repairs");

        var p2 = ServiceProvider.Create(
            providerUser2.Id, "Ion Popescu", electrical.Id,
            new Location(44.4355, 26.0986),
            description: "Licensed electrician for all your needs",
            phone: "+40722222222",
            bio: "Licensed master electrician. Fast, reliable, and affordable.",
            specialty: "Smart Home Installation");

        var p3 = ServiceProvider.Create(
            providerUser3.Id, "Elena Dumitrescu", cleaning.Id,
            new Location(44.4190, 26.1070),
            description: "Professional cleaning services",
            phone: "+40733333333",
            bio: "Eco-friendly cleaning solutions for homes and offices.",
            specialty: "Deep Cleaning");

        var p4 = ServiceProvider.Create(
            providerUser4.Id, "Andrei Vasile", gardening.Id,
            new Location(44.4410, 26.0920),
            description: "Landscape design and garden maintenance",
            phone: "+40744444444",
            bio: "Transforming outdoor spaces into beautiful gardens.",
            specialty: "Landscape Design");

        db.ServiceProviders.AddRange(p1, p2, p3, p4);
        await db.SaveChangesAsync();

        // ── Provider Services ──
        db.ProviderServices.AddRange(
            ProviderService.Create(p1.Id, "Pipe Repair", 50),
            ProviderService.Create(p1.Id, "Drain Cleaning", 75),
            ProviderService.Create(p1.Id, "Water Heater Installation", 200),
            ProviderService.Create(p2.Id, "Wiring Repair", 80),
            ProviderService.Create(p2.Id, "Panel Upgrade", 300),
            ProviderService.Create(p3.Id, "Standard Cleaning", 40),
            ProviderService.Create(p3.Id, "Deep Cleaning", 100),
            ProviderService.Create(p4.Id, "Lawn Mowing", 30),
            ProviderService.Create(p4.Id, "Garden Design", 150));

        // ── Provider Availability ──
        var weekdays = new[] { "Monday", "Tuesday", "Wednesday", "Thursday", "Friday" };
        foreach (var day in weekdays)
        {
            db.ProviderAvailabilities.AddRange(
                ProviderAvailability.Create(p1.Id, day, "09:00-12:00"),
                ProviderAvailability.Create(p1.Id, day, "13:00-17:00"),
                ProviderAvailability.Create(p2.Id, day, "08:00-16:00"),
                ProviderAvailability.Create(p3.Id, day, "10:00-18:00"),
                ProviderAvailability.Create(p4.Id, day, "07:00-15:00"));
        }

        // ── Reviews ──
        db.Reviews.AddRange(
            Review.Create(customer.Id, p1.Id, 4.5, "Great plumber, fixed my sink quickly!"),
            Review.Create(customer.Id, p2.Id, 5.0, "Excellent work, very professional."),
            Review.Create(customer.Id, p3.Id, 4.0, "Good cleaning, would recommend."));

        await db.SaveChangesAsync();

        // ── Conversations and Messages ──
        var conv1 = Conversation.Create(customer.Id, p1.Id);
        var conv2 = Conversation.Create(customer.Id, p3.Id);
        var conv3 = Conversation.Create(customer.Id, p4.Id);
        var conv4 = Conversation.Create(customer.Id, p2.Id);

        db.Conversations.AddRange(conv1, conv2, conv3, conv4);
        await db.SaveChangesAsync();

        // Conversation 1 — customer <-> plumber (Maria Ionescu)
        db.Messages.AddRange(
            Message.Create(conv1.Id, customer.Id,
                "Hi Maria, I need help with a leaking pipe in my bathroom."),
            Message.Create(conv1.Id, providerUser1.Id,
                "Hi! I can definitely help you with that. Can you send me a photo of the leak?"),
            Message.Create(conv1.Id, customer.Id,
                "Sure, here you go. It's been leaking for 2 days now."),
            Message.Create(conv1.Id, providerUser1.Id,
                "I can be there at 2 PM tomorrow. Does that work for you?"));

        // Conversation 2 — customer <-> cleaner (Elena Dumitrescu)
        db.Messages.AddRange(
            Message.Create(conv2.Id, customer.Id,
                "Hi Elena, I saw you have great reviews for deep cleaning."),
            Message.Create(conv2.Id, providerUser3.Id,
                "Thank you! Yes, I specialize in deep cleaning. What size is your home?"),
            Message.Create(conv2.Id, customer.Id,
                "It's a 2-bedroom apartment, about 1000 sq ft."),
            Message.Create(conv2.Id, providerUser3.Id,
                "Perfect! That would be $150 for a deep clean. Would you like to book for next Tuesday?"),
            Message.Create(conv2.Id, customer.Id,
                "Yes, that sounds great! See you then."),
            Message.Create(conv2.Id, providerUser3.Id,
                "Thank you! Looking forward to cleaning your home."));

        // Conversation 3 — customer <-> gardener (Andrei Vasile)
        db.Messages.AddRange(
            Message.Create(conv3.Id, customer.Id,
                "Hi Andrei, the garden design you did is absolutely beautiful!"),
            Message.Create(conv3.Id, providerUser4.Id,
                "I'm so glad you're happy with it! It was a pleasure working on your project."),
            Message.Create(conv3.Id, customer.Id,
                "The garden looks amazing! Thanks again."));

        // Conversation 4 — customer <-> electrician (Ion Popescu)
        db.Messages.AddRange(
            Message.Create(conv4.Id, customer.Id,
                "Hey Ion, how's the panel upgrade going?"),
            Message.Create(conv4.Id, providerUser2.Id,
                "Almost done! Just doing final checks now."),
            Message.Create(conv4.Id, providerUser2.Id,
                "The panel upgrade is complete. Everything is working perfectly."));

        await db.SaveChangesAsync();
    }
}
```

#### Call the seeder from `Program.cs`

Add this right before `app.Run();`:

```csharp
// Seed development data
if (app.Environment.IsDevelopment())
{
    await DataSeeder.SeedAsync(app.Services);
}
```

Update `app.Run()` accordingly — the final lines of `Program.cs` become:

```csharp
app.MapControllers();
app.MapHub<LocationHub>("/hubs/location");

if (app.Environment.IsDevelopment())
{
    await DataSeeder.SeedAsync(app.Services);
}

app.Run();
```

---

## 8. SignalR Real-Time Integration

### 8.1 LocationHub

#### `Hubs/LocationHub.cs`

```csharp
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;

namespace ServiceFinder.API.Hubs;

[Authorize]
public class LocationHub : Hub
{
    public async Task BroadcastLocationUpdate(string providerId, double latitude, double longitude)
    {
        await Clients.Others.SendAsync("ProviderLocationUpdated", new
        {
            providerId,
            latitude,
            longitude,
        });
    }

    public override async Task OnConnectedAsync()
    {
        await base.OnConnectedAsync();
    }

    public override async Task OnDisconnectedAsync(Exception? exception)
    {
        await base.OnDisconnectedAsync(exception);
    }
}
```

### 8.2 ChatHub — Real-Time Messaging

The `ChatHub` enables clients to receive messages instantly without polling. When a message is sent via the REST API, the handler broadcasts it through the hub to the other participant.

#### `Hubs/ChatHub.cs`

```csharp
using System.Collections.Concurrent;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;

namespace ServiceFinder.API.Hubs;

[Authorize]
public class ChatHub : Hub
{
    // Track which conversation groups each connection belongs to
    private static readonly ConcurrentDictionary<string, HashSet<string>> _userConnections = new();

    /// <summary>
    /// Client calls this to join a conversation's SignalR group.
    /// This ensures they receive real-time messages for that conversation.
    /// </summary>
    public async Task JoinConversation(string conversationId)
    {
        await Groups.AddToGroupAsync(Context.ConnectionId, $"conversation_{conversationId}");
    }

    /// <summary>
    /// Client calls this to leave a conversation's SignalR group.
    /// </summary>
    public async Task LeaveConversation(string conversationId)
    {
        await Groups.RemoveFromGroupAsync(Context.ConnectionId, $"conversation_{conversationId}");
    }

    /// <summary>
    /// Client calls this to send a message in real time.
    /// The message is broadcast to all other members of the conversation group.
    /// Note: The REST endpoint also broadcasts — use one or the other, not both.
    /// </summary>
    public async Task SendMessage(string conversationId, string senderId, string text, string messageId)
    {
        await Clients.OthersInGroup($"conversation_{conversationId}").SendAsync("ReceiveMessage", new
        {
            id = messageId,
            conversation_id = conversationId,
            sender_id = senderId,
            text,
            timestamp = DateTime.UtcNow,
            is_from_user = false, // For the recipient, this is NOT from them
        });
    }

    public override async Task OnConnectedAsync()
    {
        var userId = GetUserId();
        if (userId is not null)
        {
            _userConnections.AddOrUpdate(
                userId,
                _ => [Context.ConnectionId],
                (_, connections) => { connections.Add(Context.ConnectionId); return connections; });
        }
        await base.OnConnectedAsync();
    }

    public override async Task OnDisconnectedAsync(Exception? exception)
    {
        var userId = GetUserId();
        if (userId is not null && _userConnections.TryGetValue(userId, out var connections))
        {
            connections.Remove(Context.ConnectionId);
            if (connections.Count == 0)
                _userConnections.TryRemove(userId, out _);
        }
        await base.OnDisconnectedAsync(exception);
    }

    /// <summary>
    /// Check if a specific user is currently connected to the ChatHub.
    /// Used by the conversation list to show online/offline status.
    /// </summary>
    public static bool IsUserOnline(string userId) => _userConnections.ContainsKey(userId);

    private string? GetUserId()
    {
        return Context.User?.FindFirstValue(ClaimTypes.NameIdentifier)
            ?? Context.User?.FindFirstValue(JwtRegisteredClaimNames.Sub);
    }
}
```

#### Broadcasting from the REST endpoint

When a message is sent via the `POST /messages/conversations/{id}/messages` REST endpoint, you should also broadcast it through the `ChatHub` so the recipient gets it in real time. Update `SendMessageCommandHandler` to accept an `IHubContext<ChatHub>`:

Since the handler is in the **Application** layer and cannot reference the **API** layer's `ChatHub` directly, define a notification-based approach. Add a domain event:

#### `Domain/Events/MessageSentEvent.cs`

```csharp
using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Events;

public sealed record MessageSentEvent(
    Guid MessageId,
    Guid ConversationId,
    Guid SenderId,
    string Text,
    DateTime Timestamp) : IDomainEvent;
```

Update `Message.Create` to raise this event:

```csharp
// In Message.Create method, before the return statement:
var msg = new Message { ... };
msg.AddDomainEvent(new MessageSentEvent(msg.Id, conversationId, senderId, text, msg.CreatedAt));
return msg;
```

Then create the event handler in the API project:

#### `API/EventHandlers/MessageSentEventHandler.cs`

```csharp
using MediatR;
using Microsoft.AspNetCore.SignalR;
using ServiceFinder.API.Hubs;
using ServiceFinder.Domain.Events;

namespace ServiceFinder.API.EventHandlers;

public sealed class MessageSentEventHandler : INotificationHandler<MessageSentEvent>
{
    private readonly IHubContext<ChatHub> _hubContext;

    public MessageSentEventHandler(IHubContext<ChatHub> hubContext)
        => _hubContext = hubContext;

    public async Task Handle(MessageSentEvent notification, CancellationToken ct)
    {
        var groupName = $"conversation_{notification.ConversationId}";

        await _hubContext.Clients.Group(groupName).SendAsync("ReceiveMessage", new
        {
            id = notification.MessageId.ToString(),
            conversation_id = notification.ConversationId.ToString(),
            sender_id = notification.SenderId.ToString(),
            text = notification.Text,
            timestamp = notification.Timestamp,
            is_from_user = false,
        }, ct);
    }
}
```

### 8.3 Domain Event Handler for Location Updates

Create a MediatR notification handler that pushes location updates through SignalR when the `UpdateProviderLocationCommand` is executed.

#### `Application/Providers/EventHandlers/ProviderLocationUpdatedEventHandler.cs`

```csharp
using MediatR;
using Microsoft.AspNetCore.SignalR;
using ServiceFinder.API.Hubs;
using ServiceFinder.Domain.Events;

namespace ServiceFinder.API.EventHandlers;

public sealed class ProviderLocationUpdatedEventHandler
    : INotificationHandler<ProviderLocationUpdatedEvent>
{
    private readonly IHubContext<LocationHub> _hubContext;

    public ProviderLocationUpdatedEventHandler(IHubContext<LocationHub> hubContext)
        => _hubContext = hubContext;

    public async Task Handle(ProviderLocationUpdatedEvent notification, CancellationToken ct)
    {
        await _hubContext.Clients.All.SendAsync("ProviderLocationUpdated", new
        {
            providerId = notification.ProviderId.ToString(),
            latitude = notification.Latitude,
            longitude = notification.Longitude,
        }, ct);
    }
}
```

> **Note:** This handler lives in the API project because it depends on `IHubContext<LocationHub>`. Register MediatR handlers from the API assembly too — update `Program.cs`:

```csharp
builder.Services.AddMediatR(cfg =>
{
    cfg.RegisterServicesFromAssembly(typeof(ServiceFinder.Application.DependencyInjection).Assembly);
    cfg.RegisterServicesFromAssembly(typeof(Program).Assembly);
});
```

Then remove the duplicate `AddMediatR` call from `Application/DependencyInjection.cs` and move all pipeline behavior registration to `Program.cs`, OR keep it in Application and only add the API assembly registration in `Program.cs` as a supplement.

Simplest approach — in `Application/DependencyInjection.cs`, change:

```csharp
services.AddMediatR(cfg => cfg.RegisterServicesFromAssembly(assembly));
```

to accept an additional assembly parameter, or just register the API assembly separately in `Program.cs`:

```csharp
builder.Services.AddMediatR(cfg =>
    cfg.RegisterServicesFromAssemblyContaining<Program>());
```

### 8.4 Dispatching Domain Events

Add a `SaveChangesAsync` override in `AppDbContext` that dispatches domain events after saving.

Add to `AppDbContext`:

```csharp
public override async Task<int> SaveChangesAsync(CancellationToken ct = default)
{
    var result = await base.SaveChangesAsync(ct);

    // Dispatch domain events after saving
    var entities = ChangeTracker.Entries<BaseEntity>()
        .Where(e => e.Entity.DomainEvents.Any())
        .Select(e => e.Entity)
        .ToList();

    var domainEvents = entities.SelectMany(e => e.DomainEvents).ToList();
    entities.ForEach(e => e.ClearDomainEvents());

    var mediator = this.GetService<IMediator>();
    if (mediator is not null)
    {
        foreach (var domainEvent in domainEvents)
        {
            await mediator.Publish(domainEvent, ct);
        }
    }

    return result;
}
```

This requires adding `using MediatR;` and `using ServiceFinder.Domain.Common;` to AppDbContext, plus injecting `IMediator` via `IServiceProvider`. The simplest way is to use the extension method:

```csharp
using Microsoft.Extensions.DependencyInjection;
// ...
var mediator = _serviceProvider.GetService<IMediator>();
```

Update the `AppDbContext` constructor to accept `IServiceProvider`:

```csharp
private readonly IServiceProvider _serviceProvider;

public AppDbContext(DbContextOptions<AppDbContext> options, IServiceProvider serviceProvider)
    : base(options)
{
    _serviceProvider = serviceProvider;
}
```

---

## 9. Testing Strategy

### 9.1 Domain Unit Tests

Test entities enforce business rules correctly.

#### `ServiceFinder.Domain.Tests/Entities/BookingTests.cs`

```csharp
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Exceptions;

namespace ServiceFinder.Domain.Tests.Entities;

public class BookingTests
{
    [Fact]
    public void Create_WithPastDate_ThrowsDomainException()
    {
        Assert.Throws<DomainException>(() =>
            Booking.Create(Guid.NewGuid(), Guid.NewGuid(), DateTime.UtcNow.AddHours(-1)));
    }

    [Fact]
    public void Cancel_ByNonOwner_ThrowsDomainException()
    {
        var booking = Booking.Create(Guid.NewGuid(), Guid.NewGuid(), DateTime.UtcNow.AddDays(1));
        Assert.Throws<DomainException>(() => booking.Cancel(Guid.NewGuid()));
    }

    [Fact]
    public void Cancel_AlreadyCancelled_ThrowsDomainException()
    {
        var userId = Guid.NewGuid();
        var booking = Booking.Create(userId, Guid.NewGuid(), DateTime.UtcNow.AddDays(1));
        booking.Cancel(userId);
        Assert.Throws<DomainException>(() => booking.Cancel(userId));
    }
}
```

### 9.2 Application Handler Tests

Test handlers with mocked repositories.

#### `ServiceFinder.Application.Tests/Auth/LoginCommandHandlerTests.cs`

```csharp
using Moq;
using ServiceFinder.Application.Auth.Commands;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Tests.Auth;

public class LoginCommandHandlerTests
{
    private readonly Mock<IUserRepository> _userRepo = new();
    private readonly Mock<IJwtService> _jwtService = new();
    private readonly Mock<IUnitOfWork> _unitOfWork = new();

    private LoginCommandHandler CreateHandler()
        => new(_userRepo.Object, _jwtService.Object, _unitOfWork.Object);

    [Fact]
    public async Task Handle_InvalidEmail_ThrowsDomainException()
    {
        _userRepo.Setup(r => r.GetByEmailAsync(It.IsAny<string>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync((User?)null);

        var handler = CreateHandler();
        await Assert.ThrowsAsync<DomainException>(() =>
            handler.Handle(new LoginCommand("bad@email.com", "password"), CancellationToken.None));
    }

    [Fact]
    public async Task Handle_ValidCredentials_ReturnsAuthResponse()
    {
        var passwordHash = BCrypt.Net.BCrypt.HashPassword("password123");
        var user = User.Create("Test", "test@test.com", passwordHash);

        _userRepo.Setup(r => r.GetByEmailAsync("test@test.com", It.IsAny<CancellationToken>()))
            .ReturnsAsync(user);
        _jwtService.Setup(j => j.GenerateAccessToken(user)).Returns("access-token");
        _jwtService.Setup(j => j.GenerateRefreshToken()).Returns("refresh-token");

        var handler = CreateHandler();
        var result = await handler.Handle(
            new LoginCommand("test@test.com", "password123"), CancellationToken.None);

        Assert.Equal("access-token", result.Tokens.AccessToken);
        Assert.Equal("refresh-token", result.Tokens.RefreshToken);
        Assert.Equal("Test", result.User.Name);
    }
}
```

### 9.3 API Integration Tests

Test the full HTTP pipeline with an in-memory database.

#### `ServiceFinder.API.Tests/Controllers/AuthControllerTests.cs`

```csharp
using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using ServiceFinder.Infrastructure.Persistence;

namespace ServiceFinder.API.Tests.Controllers;

public class AuthControllerTests : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly HttpClient _client;

    public AuthControllerTests(WebApplicationFactory<Program> factory)
    {
        _client = factory.WithWebHostBuilder(builder =>
        {
            builder.ConfigureServices(services =>
            {
                // Replace PostgreSQL with in-memory for tests
                var descriptor = services.SingleOrDefault(
                    d => d.ServiceType == typeof(DbContextOptions<AppDbContext>));
                if (descriptor is not null) services.Remove(descriptor);

                services.AddDbContext<AppDbContext>(options =>
                    options.UseInMemoryDatabase("TestDb"));
            });
        }).CreateClient();
    }

    [Fact]
    public async Task Register_ValidRequest_Returns200()
    {
        var response = await _client.PostAsJsonAsync("/auth/register", new
        {
            name = "Test User",
            email = "newuser@test.com",
            password = "password123",
        });

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    [Fact]
    public async Task Login_InvalidCredentials_Returns400()
    {
        var response = await _client.PostAsJsonAsync("/auth/login", new
        {
            email = "nonexistent@test.com",
            password = "wrongpassword",
        });

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }
}
```

### 9.4 Running Tests

```bash
cd backend
dotnet test --verbosity normal
```

---

## 10. Running the Full Stack

### 10.1 Start the Backend

```bash
cd backend/src/ServiceFinder.API
dotnet run
```

The API will start on `https://localhost:5001` (or `http://localhost:5000`). Swagger UI is available at `https://localhost:5001/swagger`.

### 10.2 Connect the Flutter Frontend

Update `lib/core/config/app_config.dart`:

```dart
static const String baseUrl = String.fromEnvironment(
  'BASE_URL',
  defaultValue: 'http://10.0.2.2:5000', // Android emulator → host localhost
);
```

For a physical device, use your machine's local IP address (e.g., `http://192.168.1.100:5000`).

### 10.3 Switch from Mock to Remote Data Sources

In `lib/core/di/injection_container.dart`, replace mock data source registrations with remote implementations. For example:

```dart
// Before (mock):
sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthMockDataSource());

// After (real API):
sl.registerLazySingleton<AuthRemoteDataSource>(
  () => AuthRemoteDataSourceImpl(apiClient: sl()),
);
```

Repeat for all features: categories, providers, bookings, profile.

### 10.4 API Endpoint Quick Reference

| Method | Path | Auth | Purpose |
|--------|------|------|---------|
| POST | `/auth/login` | No | Login |
| POST | `/auth/register` | No | Register |
| POST | `/auth/refresh` | No | Refresh tokens |
| POST | `/auth/logout` | Yes | Logout |
| GET | `/categories` | Yes | List all categories |
| GET | `/providers` | Yes | List/filter providers |
| GET | `/providers/{id}` | Yes | Provider detail |
| GET | `/providers/nearby` | Yes | Nearby providers (geospatial) |
| PATCH | `/providers/location` | Yes | Update provider location |
| GET | `/bookings` | Yes | User's bookings |
| POST | `/bookings` | Yes | Create booking |
| POST | `/bookings/{id}/cancel` | Yes | Cancel booking |
| GET | `/providers/{id}/reviews` | Yes | Provider reviews |
| POST | `/providers/{id}/reviews` | Yes | Create review |
| GET | `/profile` | Yes | Get profile |
| PATCH | `/profile` | Yes | Update profile |
| GET | `/messages/conversations` | Yes | User's conversations |
| POST | `/messages/conversations` | Yes | Create/get conversation |
| GET | `/messages/conversations/{id}/messages` | Yes | Conversation messages |
| POST | `/messages/conversations/{id}/messages` | Yes | Send message |
| WS | `/hubs/location` | Yes | Real-time location updates |
| WS | `/hubs/chat` | Yes | Real-time messaging |

### 10.5 JSON Response Contract Reference

**Auth (login/register):**
```json
{
  "user": {
    "id": "guid-string",
    "name": "Alex",
    "email": "alex@example.com",
    "phone": "+40712345678",
    "avatar_url": null
  },
  "tokens": {
    "access_token": "eyJ...",
    "refresh_token": "base64..."
  }
}
```

**Categories:**
```json
[
  {
    "id": "guid-string",
    "name": "Plumbing",
    "description": "Plumbing services",
    "icon_url": null,
    "emoji": "\U0001F6BF",
    
    "color_value": 4280361029,
    "provider_count": 3
  }
]
```

**Providers:**
```json
[
  {
    "id": "guid-string",
    "name": "Maria Ionescu",
    "category_id": "guid-string",
    "description": "Expert plumber",
    "avatar_url": null,
    "phone": "+40711111111",
    "latitude": 44.4268,
    "longitude": 26.1025,
    "rating": 4.5,
    "review_count": 2,
    "is_available": true,
    "distance_km": 2.3,
    "cover_image_url": null,
    "bio": "Certified plumber...",
    "verified": false,
    "specialty": "Emergency Repairs",
    "price_min": 50.0,
    "price_max": 200.0,
    "services": [
      { "id": "guid-string", "name": "Pipe Repair", "base_price": 50.0 }
    ],
    "reviews": [
      {
        "id": "guid-string",
        "user_name": "Alex",
        "user_avatar": null,
        "rating": 4.5,
        "date": "2026-03-01T10:00:00Z",
        "comment": "Great work!"
      }
    ],
    "availability": {
      "Monday": ["09:00-12:00", "13:00-17:00"],
      "Tuesday": ["09:00-12:00", "13:00-17:00"]
    }
  }
]
```

**Bookings:**
```json
{
  "id": "guid-string",
  "user_id": "guid-string",
  "provider_id": "guid-string",
  "provider_name": "Maria Ionescu",
  "category_name": "Plumbing",
  "scheduled_at": "2026-04-01T14:00:00Z",
  "status": "pending",
  "notes": null,
  "created_at": "2026-03-20T10:00:00Z",
  "provider_avatar_url": null,
  "service_type": null,
  "address": null,
  "price": null,
  "time_slot": null
}
```

**Conversations (GET /messages/conversations):**
```json
[
  {
    "id": "guid-string",
    "provider_id": "guid-string",
    "provider_name": "Maria Ionescu",
    "provider_specialty": "Emergency Repairs",
    "provider_avatar_url": "https://...",
    "last_message": "I can be there at 2 PM tomorrow. Does that work for you?",
    "last_message_time": "2026-03-19T10:30:00Z",
    "unread_count": 2,
    "is_online": true
  }
]
```

**Messages (GET /messages/conversations/{id}/messages):**
```json
[
  {
    "id": "guid-string",
    "conversation_id": "guid-string",
    "sender_id": "guid-string",
    "text": "Hi Maria, I need help with a leaking pipe.",
    "timestamp": "2026-03-19T09:15:00Z",
    "is_from_user": true
  },
  {
    "id": "guid-string",
    "conversation_id": "guid-string",
    "sender_id": "guid-string",
    "text": "Hi! I can definitely help you with that.",
    "timestamp": "2026-03-19T09:20:00Z",
    "is_from_user": false
  }
]
```

**SignalR ChatHub Events:**
```
Hub URL:  /hubs/chat  (connect with Bearer token via query string)

Client → Server:
  JoinConversation(conversationId)     — subscribe to a conversation's messages
  LeaveConversation(conversationId)    — unsubscribe
  SendMessage(conversationId, senderId, text, messageId) — send in real time

Server → Client:
  ReceiveMessage { id, conversation_id, sender_id, text, timestamp, is_from_user }
```

---

## Summary

This guide covers the complete backend implementation from zero to a working API:

1. **Solution scaffolding** — 4-project DDD structure with correct dependency directions
2. **Domain layer** — Entities with encapsulated business rules, value objects (Location), domain events, exception hierarchy, repository contracts
3. **Application layer** — CQRS with MediatR (Commands for writes, Queries for reads), FluentValidation, pipeline behaviors (logging, validation), DTOs matching Flutter's snake_case JSON contracts
4. **Infrastructure layer** — EF Core with PostgreSQL + PostGIS, entity configurations, repository implementations, JWT service, authentication setup with SignalR token support
5. **API layer** — Controllers, exception handling middleware, Serilog, Swagger, CORS, SignalR hub
6. **Database** — Migrations, seed data, PostGIS spatial indexing
7. **Real-time** — SignalR LocationHub for provider tracking, ChatHub for instant messaging with group-based conversation routing
8. **Messaging** — Conversations, paginated message history, real-time delivery via SignalR ChatHub + domain events
9. **Testing** — Domain unit tests, handler tests with Moq, integration tests with WebApplicationFactory

Every DTO is designed to produce JSON that matches the Flutter frontend's `fromJson` constructors exactly — **no frontend changes needed** beyond swapping mock data sources for remote ones.
