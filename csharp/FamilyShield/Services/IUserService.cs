using FamilyShield.Dtos;

namespace FamilyShield.Services;

public interface IUserService
{
    // null se o usuário ainda não criou o perfil.
    Task<UserResponse?> GetAsync(Guid userId);

    // Cria na primeira chamada e atualiza nas seguintes.
    Task<UserResponse> SaveAsync(Guid userId, UpdateUserRequest request);
}
