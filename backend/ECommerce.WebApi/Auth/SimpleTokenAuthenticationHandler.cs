using System.Net.Http.Headers;
using System.Security.Claims;
using System.Text.Encodings.Web;
using ECommerce.Application.Customers;
using ECommerce.Infrastructure.Auth;
using Microsoft.AspNetCore.Authentication;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace ECommerce.WebApi.Auth;

public sealed class SimpleTokenAuthenticationHandler(
    IOptionsMonitor<AuthenticationSchemeOptions> options,
    ILoggerFactory logger,
    UrlEncoder encoder,
    ICustomerService customers) : AuthenticationHandler<AuthenticationSchemeOptions>(options, logger, encoder)
{
    public const string SchemeName = "Bearer";

    protected override async Task<AuthenticateResult> HandleAuthenticateAsync()
    {
        if (!Request.Headers.TryGetValue("Authorization", out var authHeaderValue))
            return AuthenticateResult.NoResult();

        if (!AuthenticationHeaderValue.TryParse(authHeaderValue, out var headerValue) ||
            !string.Equals(headerValue.Scheme, SchemeName, StringComparison.OrdinalIgnoreCase) ||
            string.IsNullOrWhiteSpace(headerValue.Parameter))
        {
            return AuthenticateResult.NoResult();
        }

        var principal = SimpleTokenService.ValidateToken(headerValue.Parameter);
        if (principal is null)
            return AuthenticateResult.Fail("Token inválido o expirado.");

        if (!int.TryParse(principal.FindFirst(ClaimTypes.NameIdentifier)?.Value, out var customerId))
            return AuthenticateResult.Fail("El token no contiene un usuario válido.");
        var customer = await customers.GetCustomerByIdAsync(customerId, Context.RequestAborted);
        if (customer is null || customer.IsBlocked)
            return AuthenticateResult.Fail("Esta cuenta está bloqueada o ya no está disponible.");

        var ticket = new AuthenticationTicket(principal, SchemeName);
        return AuthenticateResult.Success(ticket);
    }
}

