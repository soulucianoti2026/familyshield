using System.Security.Claims;

namespace FamilyShield.Extensions;

public static class ClaimsPrincipalExtensions
{
    // O "sub" do JWT do Supabase é o id do usuário. Como todo endpoint exige token válido,
    // ele sempre existe aqui.
    public static Guid GetUserId(this ClaimsPrincipal user) =>
        Guid.Parse(user.FindFirstValue("sub") ?? throw new InvalidOperationException("Token has no 'sub' claim."));
}
