using MediatR;
using ServiceFinder.Application.Profile.DTOs;

namespace ServiceFinder.Application.Profile.Queries;

public sealed record GetProfileQuery : IRequest<ProfileDto>;
