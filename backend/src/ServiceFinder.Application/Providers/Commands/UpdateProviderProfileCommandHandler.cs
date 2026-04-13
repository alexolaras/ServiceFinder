using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Application.Providers.DTOs;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Providers.Commands;

public sealed class UpdateProviderProfileCommandHandler
    : IRequestHandler<UpdateProviderProfileCommand, MyProviderDto>
{
    private readonly IProviderRepository _providerRepo;
    private readonly ICurrentUserService _currentUser;
    private readonly IUnitOfWork _unitOfWork;

    public UpdateProviderProfileCommandHandler(
        IProviderRepository providerRepo,
        ICurrentUserService currentUser,
        IUnitOfWork unitOfWork)
    {
        _providerRepo = providerRepo;
        _currentUser = currentUser;
        _unitOfWork = unitOfWork;
    }

    public async Task<MyProviderDto> Handle(UpdateProviderProfileCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var provider = await _providerRepo.GetByUserIdAsync(userId, ct)
            ?? throw new NotFoundException("Provider", userId);

        provider.UpdateProfile(
            request.Name,
            request.Description,
            request.Phone,
            request.Bio,
            request.Specialty);

        await _providerRepo.UpdateAsync(provider, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return MyProviderDtoMapper.ToDto(provider);
    }
}
