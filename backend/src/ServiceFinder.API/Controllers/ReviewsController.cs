using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using ServiceFinder.Application.Reviews.Commands;
using ServiceFinder.Application.Reviews.Queries;

namespace ServiceFinder.API.Controllers;

[ApiController]
[Authorize]
public class ReviewsController : ControllerBase
{
    private readonly IMediator _mediator;

    public ReviewsController(IMediator mediator) => _mediator = mediator;

    [HttpGet("providers/{providerId}/reviews")]
    public async Task<IActionResult> GetByProvider(string providerId, CancellationToken ct)
    {
        var result = await _mediator.Send(new GetProviderReviewsQuery(providerId), ct);
        return Ok(result);
    }

    [HttpPost("providers/{providerId}/reviews")]
    public async Task<IActionResult> Create(
        string providerId,
        [FromBody] CreateReviewRequest request,
        CancellationToken ct)
    {
        var command = new CreateReviewCommand(providerId, request.Rating, request.Comment);
        var result = await _mediator.Send(command, ct);
        return Created(string.Empty, result);
    }
}

public sealed record CreateReviewRequest(double Rating, string Comment);
