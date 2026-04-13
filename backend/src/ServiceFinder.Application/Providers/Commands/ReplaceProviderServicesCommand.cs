using System.Text.Json.Serialization;
using MediatR;
using ServiceFinder.Application.Providers.DTOs;

namespace ServiceFinder.Application.Providers.Commands;

public sealed record ReplaceProviderServicesCommand(
    [property: JsonPropertyName("services")] List<ProviderServiceInput> Services)
    : IRequest<MyProviderDto>;

public sealed record ProviderServiceInput(
    [property: JsonPropertyName("name")] string Name,
    [property: JsonPropertyName("base_price")] double BasePrice);
