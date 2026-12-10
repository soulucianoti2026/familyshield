using FamilyShield.Dtos;

namespace FamilyShield.Services;

public interface IEmergencyContactService
{
    Task<List<EmergencyContactResponse>> ListAsync(Guid userId);
    Task<EmergencyContactResponse> CreateAsync(Guid userId, EmergencyContactRequest request);

    // Update e Delete devolvem null/false quando o contato não existe ou é de outro usuário.
    Task<EmergencyContactResponse?> UpdateAsync(Guid userId, Guid id, EmergencyContactRequest request);
    Task<bool> DeleteAsync(Guid userId, Guid id);
}
