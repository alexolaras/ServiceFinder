using FluentAssertions;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using NSubstitute;
using NSubstitute.ExceptionExtensions;
using ServiceFinder.Application.Auth.Commands;
using ServiceFinder.Application.Auth.Settings;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Repositories;
using Xunit;

namespace ServiceFinder.Application.Tests.Auth.Commands;

public class ForgotPasswordCommandHandlerTests
{
    private readonly IUserRepository _userRepo;
    private readonly IUnitOfWork _unitOfWork;
    private readonly IEmailService _emailService;
    private readonly ForgotPasswordCommandHandler _handler;

    public ForgotPasswordCommandHandlerTests()
    {
        _userRepo = Substitute.For<IUserRepository>();
        _unitOfWork = Substitute.For<IUnitOfWork>();
        _emailService = Substitute.For<IEmailService>();
        var settings = Options.Create(new PasswordResetSettings
        {
            TokenLifetimeMinutes = 30,
            ClientUrlTemplate = "servicefinder://reset?token={0}"
        });
        var logger = Substitute.For<ILogger<ForgotPasswordCommandHandler>>();

        _handler = new ForgotPasswordCommandHandler(_userRepo, _unitOfWork, _emailService, settings, logger);
    }

    [Fact]
    public async Task Handle_ExistingEmail_PersistsTokenAndSendsEmail()
    {
        var user = User.Create("Alice", "alice@test.com", "anyhashedpw");
        _userRepo.GetByEmailAsync("alice@test.com", Arg.Any<CancellationToken>()).Returns(user);
        _unitOfWork.SaveChangesAsync(Arg.Any<CancellationToken>()).Returns(Task.FromResult(1));

        await _handler.Handle(new ForgotPasswordCommand("alice@test.com"), CancellationToken.None);

        user.PasswordResetTokenHash.Should().NotBeNullOrEmpty();
        user.PasswordResetExpiry.Should().NotBeNull();
        user.PasswordResetExpiry!.Value.Should()
            .BeCloseTo(DateTime.UtcNow.AddMinutes(30), TimeSpan.FromSeconds(5));
        await _userRepo.Received(1).UpdateAsync(user, Arg.Any<CancellationToken>());
        await _unitOfWork.Received(1).SaveChangesAsync(Arg.Any<CancellationToken>());
        await _emailService.Received(1).SendPasswordResetEmailAsync(
            "alice@test.com", "Alice", Arg.Any<string>(), Arg.Any<CancellationToken>());
    }

    [Fact]
    public async Task Handle_UnknownEmail_NoDbWriteNoEmailSentReturnsSuccess()
    {
        _userRepo.GetByEmailAsync("ghost@test.com", Arg.Any<CancellationToken>()).Returns((User?)null);

        await _handler.Handle(new ForgotPasswordCommand("ghost@test.com"), CancellationToken.None);

        await _userRepo.DidNotReceive().UpdateAsync(Arg.Any<User>(), Arg.Any<CancellationToken>());
        await _unitOfWork.DidNotReceive().SaveChangesAsync(Arg.Any<CancellationToken>());
        await _emailService.DidNotReceive().SendPasswordResetEmailAsync(
            Arg.Any<string>(), Arg.Any<string>(), Arg.Any<string>(), Arg.Any<CancellationToken>());
    }

    [Fact]
    public async Task Handle_EmailServiceThrows_SwallowsExceptionAndReturnsSuccess()
    {
        var user = User.Create("Bob", "bob@test.com", "anyhashedpw");
        _userRepo.GetByEmailAsync("bob@test.com", Arg.Any<CancellationToken>()).Returns(user);
        _unitOfWork.SaveChangesAsync(Arg.Any<CancellationToken>()).Returns(Task.FromResult(1));
        _emailService.SendPasswordResetEmailAsync(
            Arg.Any<string>(), Arg.Any<string>(), Arg.Any<string>(), Arg.Any<CancellationToken>())
            .ThrowsAsync(new InvalidOperationException("SMTP connection refused"));

        var act = async () => await _handler.Handle(new ForgotPasswordCommand("bob@test.com"), CancellationToken.None);

        await act.Should().NotThrowAsync();
        // Token was still persisted — email failure must not roll back the DB state
        await _unitOfWork.Received(1).SaveChangesAsync(Arg.Any<CancellationToken>());
    }
}
