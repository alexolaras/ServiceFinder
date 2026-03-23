using MediatR;

namespace ServiceFinder.Application.Providers.Commands;

public sealed record UpdateProviderLocationCommand(
    double Latitude,
    double Longitude) : IRequest<Unit>;
