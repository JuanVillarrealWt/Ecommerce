namespace ECommerce.Application.Products;

public interface IAdminProductCatalog
{
    Task UpdateProductAsync(int id, string name, string description, decimal price, int? categoryId, string? image, CancellationToken cancellationToken = default);
}
