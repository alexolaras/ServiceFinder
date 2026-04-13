using System.Text.Json.Serialization;
using MediatR;
using ServiceFinder.Application.Providers.DTOs;

namespace ServiceFinder.Application.Providers.Commands;

public sealed record ReplaceProviderAvailabilityCommand(
    [property: JsonPropertyName("availability")] Dictionary<string, List<string>> Availability)
    : IRequest<MyProviderDto>;
