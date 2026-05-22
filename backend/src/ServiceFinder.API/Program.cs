using Hangfire;
using Hangfire.PostgreSql;
using Microsoft.AspNetCore.Localization;
using Serilog;
using ServiceFinder.API.Hubs;
using ServiceFinder.API.Middleware;
using ServiceFinder.API.Services;
using ServiceFinder.Application;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Infrastructure;
using ServiceFinder.Infrastructure.Persistence;
using System.Globalization;

var builder = WebApplication.CreateBuilder(args);

// Serilog
builder.Host.UseSerilog((context, config) =>
    config.ReadFrom.Configuration(context.Configuration)
          .WriteTo.Console());

// Layer-specific DI
builder.Services.AddApplicationServices();
builder.Services.AddInfrastructureServices(builder.Configuration);

// Register MediatR handlers from the API assembly (event handlers for SignalR)
builder.Services.AddMediatR(cfg =>
    cfg.RegisterServicesFromAssemblyContaining<Program>());

// ASP.NET Core
builder.Services.AddControllers()
    .AddJsonOptions(options =>
    {
        options.JsonSerializerOptions.PropertyNamingPolicy =
            System.Text.Json.JsonNamingPolicy.SnakeCaseLower;
        options.JsonSerializerOptions.Converters.Add(
            new System.Text.Json.Serialization.JsonStringEnumConverter());
    });

builder.Services.AddLocalization();

builder.Services.AddHttpContextAccessor();
builder.Services.AddSingleton<ProviderBroadcastRateLimiter>();

var signalRBuilder = builder.Services.AddSignalR();

// Optional Redis backplane for horizontal scaling. When REDIS_CONNECTION is
// unset the app falls back to a single-server SignalR setup; up to ~10k
// concurrent connections still work fine on one node.
var redisConnection = builder.Configuration.GetConnectionString("Redis")
    ?? Environment.GetEnvironmentVariable("REDIS_CONNECTION");
if (!string.IsNullOrWhiteSpace(redisConnection))
{
    signalRBuilder.AddStackExchangeRedis(redisConnection);
}

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// Hangfire (PostgreSQL storage; reuses primary connection)
var hangfireConnectionString = builder.Configuration.GetConnectionString("DefaultConnection")
    ?? throw new InvalidOperationException("DefaultConnection is required for Hangfire.");
builder.Services.AddHangfire(config => config
    .SetDataCompatibilityLevel(CompatibilityLevel.Version_180)
    .UseSimpleAssemblyNameTypeSerializer()
    .UseRecommendedSerializerSettings()
    .UsePostgreSqlStorage(opt => opt.UseNpgsqlConnection(hangfireConnectionString)));
builder.Services.AddHangfireServer();
builder.Services.AddScoped<BookingReminderJob>();
builder.Services.AddScoped<IBookingReminderScheduler, HangfireBookingReminderScheduler>();

var allowedOrigins = builder.Configuration
    .GetSection("CorsSettings:AllowedOrigins")
    .Get<string[]>() ?? [];

builder.Services.AddCors(options =>
{
    options.AddDefaultPolicy(policy =>
    {
        if (allowedOrigins.Length > 0)
        {
            policy
                .WithOrigins(allowedOrigins)
                .AllowAnyMethod()
                .AllowAnyHeader()
                .AllowCredentials();
        }
        else
        {
            policy
                .AllowAnyMethod()
                .AllowAnyHeader();
        }
    });
});

var app = builder.Build();

var localizationOptions = new RequestLocalizationOptions()
    .SetDefaultCulture("en")
    .AddSupportedCultures("en", "ro")
    .AddSupportedUICultures("en", "ro");

app.UseRequestLocalization(localizationOptions);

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
app.MapHub<BookingHub>("/hubs/bookings");

// Hangfire dashboard — auth-gated; in Development allow any user, in Production require auth
app.UseHangfireDashboard("/hangfire", new DashboardOptions
{
    Authorization = [new HangfireDashboardAuthorizationFilter(app.Environment.IsDevelopment())],
});

// Seed development data
if (app.Environment.IsDevelopment())
{
    await DataSeeder.SeedAsync(app.Services);
}

// Eagerly initialize FCM so init success/failure shows in startup logs
// rather than waiting for the first push (which silently no-ops on failure).
using (var startupScope = app.Services.CreateScope())
{
    _ = startupScope.ServiceProvider.GetRequiredService<IPushNotificationService>();
}

app.Run();

// Required for WebApplicationFactory in integration tests
public partial class Program { }
