namespace Stockpile.Application.Authentication;

/// <summary>
/// Google sign-in configuration (bound to <c>Authentication:Google</c>). The
/// client id is public (it is embedded in the sign-in button), so it is plain
/// configuration; the client secret is never needed because the browser hands
/// the API a Google-signed ID token that is verified here. An empty client id
/// disables the endpoint (answers <c>GOOGLE_SIGNIN_UNAVAILABLE</c>).
/// </summary>
public sealed class GoogleSignInOptions
{
    public const string SectionName = "Authentication:Google";

    /// <summary>OAuth client id from the Google Cloud console; the token's audience must match it.</summary>
    public string ClientId { get; set; } = string.Empty;
}

/// <summary>The identity claims of a verified Google ID token that sign-in needs.</summary>
/// <param name="Subject">Google's stable account id (the <c>sub</c> claim). The key we store, never the email.</param>
/// <param name="Email">The address Google vouches for.</param>
/// <param name="EmailVerified">Google's own verification flag; sign-in refuses unverified addresses.</param>
public sealed record GoogleIdentityClaims(
    string Subject,
    string Email,
    bool EmailVerified,
    string? GivenName,
    string? FamilyName);

/// <summary>
/// Verifies a Google ID token (signature, issuer, audience, expiry). Implemented
/// in Infrastructure over Google's published keys. Returns <c>null</c> for any
/// token that does not verify, so the use case answers one identical error.
/// </summary>
public interface IGoogleIdTokenVerifier
{
    Task<GoogleIdentityClaims?> VerifyAsync(string credential, string clientId, CancellationToken cancellationToken);
}

/// <summary>Finds the account already linked to a Google subject.</summary>
public interface IGoogleAccountStore
{
    Task<Domain.Entities.Identity.User?> FindBySubjectAsync(string subject, CancellationToken cancellationToken);
}
