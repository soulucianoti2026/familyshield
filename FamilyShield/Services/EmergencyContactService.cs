using FamilyShield.Data;
using FamilyShield.Dtos;
using FamilyShield.Exceptions;
using FamilyShield.Models;
using FamilyShield.Support;
using Microsoft.EntityFrameworkCore;

namespace FamilyShield.Services;

public class EmergencyContactService(AppDbContext db) : IEmergencyContactService
{
    private const int MaxContacts = 3;

    public async Task<List<EmergencyContactResponse>> ListAsync(Guid userId) =>
        await db.EmergencyContacts.AsNoTracking()
            .Where(c => c.UserId == userId)
            .OrderBy(c => c.CreatedAt)
            .Select(c => ToResponse(c))
            .ToListAsync();

    public async Task<EmergencyContactResponse> CreateAsync(Guid userId, EmergencyContactRequest request)
    {
        var count = await db.EmergencyContacts.CountAsync(c => c.UserId == userId);
        if (count >= MaxContacts)
        {
            throw new ApiException(StatusCodes.Status409Conflict, $"The limit of {MaxContacts} emergency contacts was reached.");
        }

        var phone = PhoneNumber.Normalize(request.Phone);
        await EnsurePhoneIsUniqueAsync(userId, phone, ignoreId: null);

        var contact = new EmergencyContact { Id = Guid.NewGuid(), UserId = userId, CreatedAt = DateTime.UtcNow };
        Fill(contact, request, phone);
        db.EmergencyContacts.Add(contact);
        await db.SaveChangesAsync();
        return ToResponse(contact);
    }

    public async Task<EmergencyContactResponse?> UpdateAsync(Guid userId, Guid id, EmergencyContactRequest request)
    {
        // O filtro por UserId garante que ninguém edita contato de outro usuário.
        var contact = await db.EmergencyContacts.FirstOrDefaultAsync(c => c.Id == id && c.UserId == userId);
        if (contact is null)
        {
            return null;
        }

        var phone = PhoneNumber.Normalize(request.Phone);
        await EnsurePhoneIsUniqueAsync(userId, phone, ignoreId: id);

        Fill(contact, request, phone);
        await db.SaveChangesAsync();
        return ToResponse(contact);
    }

    public async Task<bool> DeleteAsync(Guid userId, Guid id)
    {
        var deleted = await db.EmergencyContacts.Where(c => c.Id == id && c.UserId == userId).ExecuteDeleteAsync();
        return deleted > 0;
    }

    private async Task EnsurePhoneIsUniqueAsync(Guid userId, string phone, Guid? ignoreId)
    {
        var exists = await db.EmergencyContacts.AnyAsync(c => c.UserId == userId && c.Phone == phone && c.Id != ignoreId);
        if (exists)
        {
            throw new ApiException(StatusCodes.Status400BadRequest, "This phone is already registered as an emergency contact.");
        }
    }

    private static void Fill(EmergencyContact contact, EmergencyContactRequest request, string phone)
    {
        contact.Name = request.Name.Trim();
        contact.Phone = phone;
        contact.Relationship = string.IsNullOrWhiteSpace(request.Relationship) ? null : request.Relationship.Trim();
    }

    private static EmergencyContactResponse ToResponse(EmergencyContact c) =>
        new(c.Id, c.Name, c.Phone, c.Relationship, c.CreatedAt);
}
