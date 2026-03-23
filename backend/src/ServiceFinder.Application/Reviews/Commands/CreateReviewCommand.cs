using MediatR;
using ServiceFinder.Application.Providers.DTOs;

namespace ServiceFinder.Application.Reviews.Commands;

public sealed record CreateReviewCommand(
    string ProviderId,
    double Rating,
    string Comment) : IRequest<ReviewDto>;
