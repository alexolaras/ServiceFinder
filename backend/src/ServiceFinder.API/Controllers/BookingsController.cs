using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using ServiceFinder.Application.Bookings.Commands;
using ServiceFinder.Application.Bookings.Queries;

namespace ServiceFinder.API.Controllers;

[ApiController]
[Route("bookings")]
[Authorize]
public class BookingsController : ControllerBase
{
    private readonly IMediator _mediator;

    public BookingsController(IMediator mediator) => _mediator = mediator;

    [HttpGet]
    public async Task<IActionResult> GetUserBookings(CancellationToken ct)
    {
        var result = await _mediator.Send(new GetUserBookingsQuery(), ct);
        return Ok(result);
    }

    [HttpGet("providers/{providerId}/booked-slots")]
    public async Task<IActionResult> GetBookedSlots(string providerId, [FromQuery] DateTime date, CancellationToken ct)
    {
        var result = await _mediator.Send(new GetBookedSlotsQuery(providerId, date), ct);
        return Ok(result);
    }

    [HttpPost]
    public async Task<IActionResult> Create([FromBody] CreateBookingCommand command, CancellationToken ct)
    {
        var result = await _mediator.Send(command, ct);
        return CreatedAtAction(nameof(GetUserBookings), new { id = result.Id }, result);
    }

    [HttpPost("{id}/cancel")]
    public async Task<IActionResult> Cancel(string id, CancellationToken ct)
    {
        await _mediator.Send(new CancelBookingCommand(id), ct);
        return NoContent();
    }

    [HttpGet("my-provider")]
    public async Task<IActionResult> GetMyProviderBookings(CancellationToken ct)
    {
        var result = await _mediator.Send(new GetProviderBookingsQuery(), ct);
        return Ok(result);
    }

    [HttpPost("my-provider/{id}/confirm")]
    public async Task<IActionResult> ProviderConfirm(string id, CancellationToken ct)
    {
        await _mediator.Send(new ConfirmBookingCommand(id), ct);
        return NoContent();
    }

    [HttpPost("my-provider/{id}/in-progress")]
    public async Task<IActionResult> ProviderMarkInProgress(string id, CancellationToken ct)
    {
        await _mediator.Send(new MarkBookingInProgressCommand(id), ct);
        return NoContent();
    }

    [HttpPost("my-provider/{id}/complete")]
    public async Task<IActionResult> ProviderComplete(string id, CancellationToken ct)
    {
        await _mediator.Send(new CompleteBookingCommand(id), ct);
        return NoContent();
    }

    [HttpPost("my-provider/{id}/cancel")]
    public async Task<IActionResult> ProviderCancel(string id, CancellationToken ct)
    {
        await _mediator.Send(new ProviderCancelBookingCommand(id), ct);
        return NoContent();
    }
}
