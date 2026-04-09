namespace ServiceFinder.Application.Auth.DTOs;

public sealed record AuthResponseDto(
    UserDto User,
    TokenDto Tokens);

public sealed record UserDto(
    string Id,
    string Name,
    string Email,
    string? Phone,
    string? AvatarUrl,
    string Role);

public sealed record TokenDto(
    string AccessToken,
    string RefreshToken);
