namespace ServiceFinder.Application.Common.Interfaces;

public sealed record PushPayload(
    string Title,
    string Body,
    IReadOnlyDictionary<string, string> Data);

public interface IPushNotificationService
{
    Task SendToUserAsync(Guid userId, PushPayload payload, CancellationToken ct = default);
    Task SendToUsersAsync(IEnumerable<Guid> userIds, PushPayload payload, CancellationToken ct = default);
    Task SendToTokensAsync(IEnumerable<string> tokens, PushPayload payload, CancellationToken ct = default);
}
