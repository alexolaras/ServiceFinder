using System.Text;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.IdentityModel.Tokens;
using ServiceFinder.Application.Auth.Settings;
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
        services.AddScoped<IDeviceTokenRepository, DeviceTokenRepository>();
        services.AddScoped<IUnitOfWork>(sp => sp.GetRequiredService<AppDbContext>());

        // Services
        services.AddScoped<IJwtService, JwtService>();
        services.AddScoped<ICurrentUserService, CurrentUserService>();
        services.Configure<EmailSettings>(configuration.GetSection("Email"));
        services.Configure<PasswordResetSettings>(configuration.GetSection("PasswordReset"));
        services.AddScoped<IEmailService, SmtpEmailService>();
        services.Configure<FcmSettings>(configuration.GetSection("Fcm"));
        services.AddScoped<IPushNotificationService, FcmPushNotificationService>();

        // Authentication
        var jwtKey = configuration["JwtSettings:SecretKey"];
        if (string.IsNullOrWhiteSpace(jwtKey))
            throw new InvalidOperationException(
                "JWT secret key is not configured. " +
                "Development: run `dotnet user-secrets set \"JwtSettings:SecretKey\" \"<your-secret>\"` in the API project. " +
                "Production: set the environment variable `JwtSettings__SecretKey`.");

        if (System.Text.Encoding.UTF8.GetByteCount(jwtKey) < 32)
            throw new InvalidOperationException(
                "JWT secret key is too short. HS256 requires at least 256 bits (32 bytes). " +
                "Use a key of at least 32 characters.");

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
                IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtKey!)),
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
