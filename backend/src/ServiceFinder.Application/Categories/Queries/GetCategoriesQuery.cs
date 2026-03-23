using MediatR;
using ServiceFinder.Application.Categories.DTOs;

namespace ServiceFinder.Application.Categories.Queries;

public sealed record GetCategoriesQuery : IRequest<List<CategoryDto>>;
