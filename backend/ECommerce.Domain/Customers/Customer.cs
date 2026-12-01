namespace ECommerce.Domain.Customers;

public sealed class Customer(int id, string name, string email, int partnerId, string province = "", string phone = "", string? profileImage = null, bool isAdmin = false, bool isBlocked = false)
{
    public int Id { get; } = id;
    public string Name { get; } = name;
    public string Email { get; } = email;
    public int PartnerId { get; } = partnerId;
    public string Province { get; } = province;
    public string Phone { get; } = phone;
    public string? ProfileImage { get; } = profileImage;
    public bool IsAdmin { get; } = isAdmin;
    public bool IsBlocked { get; } = isBlocked;
}

