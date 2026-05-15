using Hangfire.Dashboard;

namespace ServiceFinder.API.Services;

public sealed class HangfireDashboardAuthorizationFilter : IDashboardAuthorizationFilter
{
    private readonly bool _allowAnonymousInDevelopment;

    public HangfireDashboardAuthorizationFilter(bool allowAnonymousInDevelopment)
    {
        _allowAnonymousInDevelopment = allowAnonymousInDevelopment;
    }

    public bool Authorize(DashboardContext context)
    {
        if (_allowAnonymousInDevelopment) return true;
        var httpContext = context.GetHttpContext();
        return httpContext.User?.Identity?.IsAuthenticated == true;
    }
}
