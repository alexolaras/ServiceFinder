using MediatR;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Auth.Commands;

public sealed class ResetPasswordCommandHandler : IRequestHandler<ResetPasswordCommand>
{
    private readonly IUserRepository _userRepo;
    private readonly IUnitOfWork _unitOfWork;

    public ResetPasswordCommandHandler(IUserRepository userRepo, IUnitOfWork unitOfWork)
    {
        _userRepo = userRepo;
        _unitOfWork = unitOfWork;
    }

    public async Task Handle(ResetPasswordCommand request, CancellationToken ct)
    {
        var tokenHash = ForgotPasswordCommandHandler.HashToken(request.Token);

        var user = await _userRepo.GetByPasswordResetTokenHashAsync(tokenHash, ct);

        if (user is null || user.PasswordResetExpiry <= DateTime.UtcNow)
            throw new DomainException("Invalid or expired reset link.");

        var newPasswordHash = BCrypt.Net.BCrypt.HashPassword(request.NewPassword);
        user.ResetPassword(newPasswordHash);

        await _userRepo.UpdateAsync(user, ct);
        await _unitOfWork.SaveChangesAsync(ct);
    }
}
