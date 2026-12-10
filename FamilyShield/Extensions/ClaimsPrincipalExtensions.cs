using System.Security.Claims;

namespace FamilyShield.Extensions;

public static class ClaimsPrincipalExtensions
{
    // O "sub" do token é a única fonte do id do usuário; nunca aceitamos id vindo da URL ou do corpo.
    public static Guid GetUserId(this ClaimsPrincipal user) =>
        Guid.Parse(user.FindFirstValue("sub") ?? throw new InvalidOperationException("Token has no 'sub' claim."));
}
