using ECommerce.Domain.Customers;

namespace ECommerce.WebApi.Contracts;

public sealed record RegisterRequest(string Name, string Email, string Password, string Province, string Phone);

public sealed record LoginRequest(string Email, string Password);
public sealed record UpdateProfileRequest(string Name, string Province, string Phone);

public sealed record CustomerDto(int Id, string Name, string Email, int PartnerId, string Province, string Phone, string? ProfileImage = null, bool IsAdmin = false)
{
    public static CustomerDto From(Customer c) => new(c.Id, c.Name, c.Email, c.PartnerId, c.Province, c.Phone, c.ProfileImage, c.IsAdmin);
}

public sealed record AuthResponse(string Token, CustomerDto Customer);
public sealed record ChangePasswordRequest(string CurrentPassword, string NewPassword);
public sealed record UpdateProfileImageRequest(string? Image);

