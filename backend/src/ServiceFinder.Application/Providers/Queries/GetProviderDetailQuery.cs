using MediatR;
using ServiceFinder.Application.Providers.DTOs;

namespace ServiceFinder.Application.Providers.Queries;

public sealed record GetProviderDetailQuery(string ProviderId) : IRequest<ProviderSummaryDto>;
