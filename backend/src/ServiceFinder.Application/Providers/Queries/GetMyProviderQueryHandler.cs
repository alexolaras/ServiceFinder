using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Application.Providers.DTOs;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Providers.Queries;

public sealed class GetMyProviderQueryHandler : IRequestHandler<GetMyProviderQuery, MyProviderDto?>
{
    private readonly IProviderRepository _providerRepo;
    private readonly ICurrentUserService _currentUser;

    public GetMyProviderQueryHandler(
        IProviderRepository providerRepo,
        ICurrentUserService currentUser)
    {
        _providerRepo = providerRepo;
        _currentUser = currentUser;
    }

    public async Task<MyProviderDto?> Handle(GetMyProviderQuery request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var provider = await _providerRepo.GetByUserIdAsync(userId, ct);
        if (provider is null)
            return null;

        return MyProviderDtoMapper.ToDto(provider);
    }
}
