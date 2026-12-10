using FamilyShield.Dtos;

namespace FamilyShield.Services;

public interface IAlertService
{
    Task<List<AlertResponse>> ListAsync(Guid userId);
}
