using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using ServiceFinder.Application.Notifications.Commands;

namespace ServiceFinder.API.Controllers;

[ApiController]
[Route("notifications")]
[Authorize]
public class NotificationsController : ControllerBase
{
    private readonly IMediator _mediator;

    public NotificationsController(IMediator mediator) => _mediator = mediator;

    [HttpPost("device-tokens")]
    public async Task<IActionResult> Register([FromBody] RegisterDeviceTokenCommand command, CancellationToken ct)
    {
        await _mediator.Send(command, ct);
        return NoContent();
    }

    [HttpDelete("device-tokens/{token}")]
    public async Task<IActionResult> Unregister(string token, CancellationToken ct)
    {
        await _mediator.Send(new UnregisterDeviceTokenCommand(token), ct);
        return NoContent();
    }
}
