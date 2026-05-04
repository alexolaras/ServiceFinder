using System.Security.Cryptography;
using FluentAssertions;
using NSubstitute;
using ServiceFinder.Application.Auth.Commands;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;
using Xunit;

namespace ServiceFinder.Application.Tests.Auth.Commands;

public class ResetPasswordCommandHandlerTests
{
    private readonly IUserRepository _userRepo;
    private readonly IUnitOfWork _unitOfWork;
    private readonly ResetPasswordCommandHandler _handler;

    public ResetPasswordCommandHandlerTests()
    {
        _userRepo = Substitute.For<IUserRepository>();
        _unitOfWork = Substitute.For<IUnitOfWork>();
        _handler = new ResetPasswordCommandHandler(_userRepo, _unitOfWork);
    }

    // Mirrors the production hash so tests can set up the mock with the right hash
    private static string HashToken(string rawToken)
    {
        var hash = SHA256.HashData(System.Text.Encoding.UTF8.GetBytes(rawToken));
        return Convert.ToHexString(hash).ToLowerInvariant();
    }

    private static User BuildUserWithToken(string rawToken, int expiryOffsetMinutes)
    {
        var user = User.Create("Carol", "carol@test.com", "anyhash");
        user.SetPasswordResetToken(HashToken(rawToken), DateTime.UtcNow.AddMinutes(expiryOffsetMinutes));
        user.SetRefreshToken("active-refresh-token", DateTime.UtcNow.AddDays(7));
        return user;
    }

    [Fact]
    public async Task Handle_ValidToken_UpdatesPasswordRevokesRefreshTokenClearsResetFields()
    {
        const string rawToken = "valid-reset-token-abc123";
        var user = BuildUserWithToken(rawToken, expiryOffsetMinutes: 30);

        _userRepo.GetByPasswordResetTokenHashAsync(HashToken(rawToken), Arg.Any<CancellationToken>())
            .Returns(user);
        _unitOfWork.SaveChangesAsync(Arg.Any<CancellationToken>()).Returns(Task.FromResult(1));

        await _handler.Handle(new ResetPasswordCommand(rawToken, "newSecurePass1"), CancellationToken.None);

        BCrypt.Net.BCrypt.Verify("newSecurePass1", user.PasswordHash).Should().BeTrue();
        user.RefreshToken.Should().BeNull();
        user.RefreshTokenExpiryTime.Should().BeNull();
        user.PasswordResetTokenHash.Should().BeNull();
        user.PasswordResetExpiry.Should().BeNull();
        await _userRepo.Received(1).UpdateAsync(user, Arg.Any<CancellationToken>());
        await _unitOfWork.Received(1).SaveChangesAsync(Arg.Any<CancellationToken>());
    }

    [Fact]
    public async Task Handle_ExpiredToken_ThrowsDomainExceptionWithoutPersisting()
    {
        const string rawToken = "expired-token-xyz";
        var user = BuildUserWithToken(rawToken, expiryOffsetMinutes: -5); // already past

        _userRepo.GetByPasswordResetTokenHashAsync(HashToken(rawToken), Arg.Any<CancellationToken>())
            .Returns(user);

        var act = async () => await _handler.Handle(
            new ResetPasswordCommand(rawToken, "newSecurePass1"), CancellationToken.None);

        await act.Should().ThrowAsync<DomainException>()
            .WithMessage("Invalid or expired reset link.");
        await _userRepo.DidNotReceive().UpdateAsync(Arg.Any<User>(), Arg.Any<CancellationToken>());
        await _unitOfWork.DidNotReceive().SaveChangesAsync(Arg.Any<CancellationToken>());
    }

    [Fact]
    public async Task Handle_WrongToken_ThrowsDomainException()
    {
        _userRepo.GetByPasswordResetTokenHashAsync(Arg.Any<string>(), Arg.Any<CancellationToken>())
            .Returns((User?)null);

        var act = async () => await _handler.Handle(
            new ResetPasswordCommand("no-such-token", "newSecurePass1"), CancellationToken.None);

        await act.Should().ThrowAsync<DomainException>()
            .WithMessage("Invalid or expired reset link.");
        await _userRepo.DidNotReceive().UpdateAsync(Arg.Any<User>(), Arg.Any<CancellationToken>());
        await _unitOfWork.DidNotReceive().SaveChangesAsync(Arg.Any<CancellationToken>());
    }

    [Fact]
    public async Task Handle_TokenReuseAfterSuccessfulReset_SecondCallIsRejected()
    {
        const string rawToken = "single-use-token";
        var user = BuildUserWithToken(rawToken, expiryOffsetMinutes: 30);
        var tokenHash = HashToken(rawToken);

        // First call returns the valid user; second call returns null
        // (simulating that the hash was cleared in DB after the first save)
        _userRepo.GetByPasswordResetTokenHashAsync(tokenHash, Arg.Any<CancellationToken>())
            .Returns(
                ci => Task.FromResult<User?>(user),
                ci => Task.FromResult<User?>(null));
        _unitOfWork.SaveChangesAsync(Arg.Any<CancellationToken>()).Returns(Task.FromResult(1));

        await _handler.Handle(new ResetPasswordCommand(rawToken, "firstPassword1"), CancellationToken.None);

        var secondCall = async () => await _handler.Handle(
            new ResetPasswordCommand(rawToken, "secondPassword2"), CancellationToken.None);

        await secondCall.Should().ThrowAsync<DomainException>()
            .WithMessage("Invalid or expired reset link.");
    }
}
