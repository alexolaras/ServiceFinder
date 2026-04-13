using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using ServiceFinder.Application.Providers.Commands;
using ServiceFinder.Application.Providers.Queries;

namespace ServiceFinder.API.Controllers;

[ApiController]
[Route("providers")]
[Authorize]
public class ProvidersController : ControllerBase
{
    private readonly IMediator _mediator;

    public ProvidersController(IMediator mediator) => _mediator = mediator;

    [HttpPost]
    public async Task<IActionResult> CreateProvider(
        [FromBody] CreateProviderCommand command,
        CancellationToken ct)
    {
        var result = await _mediator.Send(command, ct);
        return CreatedAtAction(nameof(GetMyProvider), result);
    }

    [HttpGet("me")]
    public async Task<IActionResult> GetMyProvider(CancellationToken ct)
    {
        var result = await _mediator.Send(new GetMyProviderQuery(), ct);
        if (result is null)
            return NotFound();

        return Ok(result);
    }

    [HttpPut("me")]
    public async Task<IActionResult> UpdateMyProvider(
        [FromBody] UpdateProviderProfileCommand command,
        CancellationToken ct)
    {
        var result = await _mediator.Send(command, ct);
        return Ok(result);
    }

    [HttpPut("me/services")]
    public async Task<IActionResult> ReplaceMyServices(
        [FromBody] ReplaceProviderServicesCommand command,
        CancellationToken ct)
        => Ok(await _mediator.Send(command, ct));

    [HttpPut("me/availability")]
    public async Task<IActionResult> ReplaceMyAvailability(
        [FromBody] ReplaceProviderAvailabilityCommand command,
        CancellationToken ct)
        => Ok(await _mediator.Send(command, ct));

    [HttpGet]
    public async Task<IActionResult> GetProviders(
        [FromQuery(Name = "category_id")] string? categoryId,
        [FromQuery(Name = "max_distance_km")] double? maxDistanceKm,
        [FromQuery(Name = "min_rating")] double? minRating,
        [FromQuery(Name = "available_only")] bool? availableOnly,
        [FromQuery(Name = "search_query")] string? searchQuery,
        [FromQuery] int page = 1,
        [FromQuery(Name = "page_size")] int pageSize = 20,
        [FromQuery(Name = "latitude")] double? latitude = null,
        [FromQuery(Name = "longitude")] double? longitude = null,
        CancellationToken ct = default)
    {
        var query = new GetProvidersQuery(
            categoryId, maxDistanceKm, minRating, availableOnly, searchQuery,
            page, pageSize, latitude, longitude);

        var result = await _mediator.Send(query, ct);
        return Ok(result);
    }

    [HttpGet("{id}")]
    public async Task<IActionResult> GetById(
        string id,
        [FromQuery(Name = "latitude")] double? latitude,
        [FromQuery(Name = "longitude")] double? longitude,
        CancellationToken ct)
    {
        var result = await _mediator.Send(new GetProviderDetailQuery(id, latitude, longitude), ct);
        return Ok(result);
    }

    [HttpGet("nearby")]
    public async Task<IActionResult> GetNearby(
        [FromQuery] double latitude,
        [FromQuery] double longitude,
        [FromQuery(Name = "radius_km")] double radiusKm,
        [FromQuery(Name = "category_id")] string? categoryId,
        CancellationToken ct)
    {
        var query = new GetNearbyProvidersQuery(latitude, longitude, radiusKm, categoryId);
        var result = await _mediator.Send(query, ct);
        return Ok(result);
    }

    [HttpPatch("location")]
    public async Task<IActionResult> UpdateLocation(
        [FromBody] UpdateProviderLocationCommand command,
        CancellationToken ct)
    {
        await _mediator.Send(command, ct);
        return NoContent();
    }
}
