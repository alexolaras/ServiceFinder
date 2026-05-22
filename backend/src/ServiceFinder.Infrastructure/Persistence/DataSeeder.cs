using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.ValueObjects;
using DomainServiceProvider = ServiceFinder.Domain.Entities.ServiceProvider;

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
        var plumbing = ServiceCategory.Create("category_plumbing", "Plumbing", "Plumbing services", emoji: "\U0001F6BF", colorValue: unchecked((int)0xFF1E88E5));
        var electrical = ServiceCategory.Create("category_electrical", "Electrical", "Electrical services", emoji: "\u26A1", colorValue: unchecked((int)0xFFFFA726));
        var cleaning = ServiceCategory.Create("category_cleaning", "Cleaning", "Cleaning services", emoji: "\U0001F9F9", colorValue: unchecked((int)0xFF66BB6A));
        var gardening = ServiceCategory.Create("category_gardening", "Gardening", "Gardening and landscaping", emoji: "\U0001F33F", colorValue: unchecked((int)0xFF43A047));
        var painting = ServiceCategory.Create("category_painting", "Painting", "Interior and exterior painting", emoji: "\U0001F3A8", colorValue: unchecked((int)0xFFAB47BC));
        var carpentry = ServiceCategory.Create("category_carpentry", "Carpentry", "Woodworking and furniture", emoji: "\U0001FA9A", colorValue: unchecked((int)0xFF8D6E63));
        var moving = ServiceCategory.Create("category_moving", "Moving", "Moving and hauling", emoji: "\U0001F69A", colorValue: unchecked((int)0xFFEF5350));
        var hvac = ServiceCategory.Create("category_hvac", "HVAC", "Heating, ventilation, and air conditioning", emoji: "\u2744\uFE0F", colorValue: unchecked((int)0xFF29B6F6));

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
        var p1 = DomainServiceProvider.Create(
            providerUser1.Id, "Maria Ionescu", plumbing.Id,
            new Location(47.0145, 28.8580),
            description: "Expert plumber with 10+ years experience",
            phone: "+40711111111",
            bio: "Certified plumber specializing in residential and commercial installations.",
            specialty: "Emergency Repairs");

        var p2 = DomainServiceProvider.Create(
            providerUser2.Id, "Ion Popescu", electrical.Id,
            new Location(47.0227, 28.8353),
            description: "Licensed electrician for all your needs",
            phone: "+40722222222",
            bio: "Licensed master electrician. Fast, reliable, and affordable.",
            specialty: "Smart Home Installation");

        var p3 = DomainServiceProvider.Create(
            providerUser3.Id, "Elena Dumitrescu", cleaning.Id,
            new Location(47.0058, 28.8710),
            description: "Professional cleaning services",
            phone: "+40733333333",
            bio: "Eco-friendly cleaning solutions for homes and offices.",
            specialty: "Deep Cleaning");

        var p4 = DomainServiceProvider.Create(
            providerUser4.Id, "Andrei Vasile", gardening.Id,
            new Location(47.0310, 28.8490),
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
