using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Application.Providers.DTOs;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Providers.Commands;

public sealed class ReplaceProviderServicesCommandHandler
    : IRequestHandler<ReplaceProviderServicesCommand, MyProviderDto>
{
    private readonly IProviderRepository _providerRepo;
    private readonly ICurrentUserService _currentUser;
    private readonly IUnitOfWork _unitOfWork;

    public ReplaceProviderServicesCommandHandler(
        IProviderRepository providerRepo,
        ICurrentUserService currentUser,
        IUnitOfWork unitOfWork)
    {
        _providerRepo = providerRepo;
        _currentUser = currentUser;
        _unitOfWork = unitOfWork;
    }

    public async Task<MyProviderDto> Handle(ReplaceProviderServicesCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var providerId = await _providerRepo.GetIdByUserIdAsync(userId, ct)
            ?? throw new NotFoundException("Provider", userId);

        await _providerRepo.ReplaceServicesAsync(
            providerId,
            request.Services.Select(s => (s.Name, s.BasePrice)),
            ct);

        await _unitOfWork.SaveChangesAsync(ct);

        var provider = await _providerRepo.GetByUserIdAsync(userId, ct)
            ?? throw new NotFoundException("Provider", userId);

        return MyProviderDtoMapper.ToDto(provider);
    }
}
