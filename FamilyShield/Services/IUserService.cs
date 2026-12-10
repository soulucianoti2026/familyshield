using FamilyShield.Dtos;

namespace FamilyShield.Services;

public interface IUserService
{
    // Devolve null se o usuário ainda não criou o perfil.
    Task<UserResponse?> GetAsync(Guid userId);

    // Cria o perfil na primeira chamada e atualiza nas seguintes.
    Task<UserResponse> SaveAsync(Guid userId, UpdateUserRequest request);
}
