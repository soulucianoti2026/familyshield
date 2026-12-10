using FamilyShield.Data;
using FamilyShield.Dtos;
using FamilyShield.Models;
using Microsoft.EntityFrameworkCore;

namespace FamilyShield.Services;

public class UserService(AppDbContext db) : IUserService
{
    public async Task<UserResponse?> GetAsync(Guid userId)
    {
        var user = await db.Users.AsNoTracking().FirstOrDefaultAsync(u => u.Id == userId);
        return user is null ? null : ToResponse(user);
    }

    public async Task<UserResponse> SaveAsync(Guid userId, UpdateUserRequest request)
    {
        var user = await db.Users.FirstOrDefaultAsync(u => u.Id == userId);
        var now = DateTime.UtcNow;

        if (user is null)
        {
            user = new User { Id = userId, CreatedAt = now };
            db.Users.Add(user);
        }

        user.FullName = request.FullName.Trim();
        user.Phone = OnlyDigits(request.Phone);
        // E-mail em branco vira "sem e-mail".
        user.Email = string.IsNullOrWhiteSpace(request.Email) ? null : request.Email.Trim();
        user.Keyword = request.Keyword.Trim();
        user.UpdatedAt = now;

        await db.SaveChangesAsync();
        return ToResponse(user);
    }

    private static string OnlyDigits(string value) => new(value.Where(char.IsDigit).ToArray());

    private static UserResponse ToResponse(User user) =>
        new(user.Id, user.FullName, user.Phone, user.Email, user.Keyword, user.CreatedAt);
}
