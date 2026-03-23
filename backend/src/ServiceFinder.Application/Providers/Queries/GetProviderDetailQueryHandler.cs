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
