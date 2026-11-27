using Google.Apis.Auth;
using Microsoft.EntityFrameworkCore;
using Stockpile.Application.Authentication;
using Stockpile.Domain.Entities.Identity;
using Stockpile.Infrastructure.Persistence;

namespace Stockpile.Infrastructure.Authentication;

/// <summary>
/// Verifies Google ID tokens against Google's published signing keys (signature,
/// issuer, audience = our client id, expiry). Any token that fails verification
/// is reported as <c>null</c>; transport faults to Google's key endpoint propagate
/// so they surface as server errors, never as a silent "invalid token".
/// </summary>
public sealed class GoogleIdTokenVerifier : IGoogleIdTokenVerifier
{
    public async Task<GoogleIdentityClaims?> VerifyAsync(
        string credential, string clientId, CancellationToken cancellationToken)
    {
        GoogleJsonWebSignature.Payload payload;
        try
        {
            payload = await GoogleJsonWebSignature.ValidateAsync(
                credential,
                new GoogleJsonWebSignature.ValidationSettings { Audience = [clientId] });
        }
        catch (InvalidJwtException)
        {
            return null;
        }

        return new GoogleIdentityClaims(
            payload.Subject,
            payload.Email,
            payload.EmailVerified,
            payload.GivenName,
            payload.FamilyName);
    }
}

/// <summary>
/// <see cref="IGoogleAccountStore"/> over the Users table. The lookup uses the
/// filtered unique index <c>UX_Users_GoogleSubject</c>.
/// </summary>
public sealed class GoogleAccountStore(StockpileDbContext db) : IGoogleAccountStore
{
    public Task<User?> FindBySubjectAsync(string subject, CancellationToken cancellationToken)
        => db.Users.FirstOrDefaultAsync(user => user.GoogleSubject == subject, cancellationToken);
}
