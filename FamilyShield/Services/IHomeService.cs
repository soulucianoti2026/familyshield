using FamilyShield.Dtos;

namespace FamilyShield.Services;

public interface IHomeService
{
    Task<HomeResponse> GetAsync(Guid userId);
}
