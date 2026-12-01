using ECommerce.Domain.Products;

namespace ECommerce.Application.Products;

public sealed class UpdateCatalogProduct(IAdminProductCatalog adminCatalog, IProductCatalog catalog)
{
    public async Task<Product?> ExecuteAsync(int id, string name, string description, decimal price, int? categoryId, string? image, CancellationToken ct = default)
    {
        name = name?.Trim() ?? string.Empty;
        description = description?.Trim() ?? string.Empty;
        if (id <= 0) throw new ArgumentOutOfRangeException(nameof(id));
        if (name.Length is < 2 or > 200) throw new ArgumentException("El nombre debe tener entre 2 y 200 caracteres.", nameof(name));
        if (description.Length > 4000) throw new ArgumentException("La descripción admite máximo 4000 caracteres.", nameof(description));
        if (price < 0 || price > 1_000_000) throw new ArgumentException("El precio debe estar entre 0 y 1 000 000.", nameof(price));
        if (categoryId is <= 0) throw new ArgumentException("La categoría seleccionada no es válida.", nameof(categoryId));
        if (image is not null)
        {
            var marker = image.IndexOf(";base64,", StringComparison.OrdinalIgnoreCase);
            if (!image.StartsWith("data:image/", StringComparison.OrdinalIgnoreCase) || marker < 0)
                throw new ArgumentException("La imagen debe ser JPG, PNG o WebP válida.", nameof(image));
            try
            {
                if (Convert.FromBase64String(image[(marker + 8)..]).Length > 5 * 1024 * 1024)
                    throw new ArgumentException("La imagen debe pesar menos de 5 MB.", nameof(image));
            }
            catch (FormatException ex) { throw new ArgumentException("El contenido de la imagen no es válido.", nameof(image), ex); }
        }
        if (await catalog.GetProductAsync(id, ct) is null) return null;
        await adminCatalog.UpdateProductAsync(id, name, description, price, categoryId, image, ct);
        return await catalog.GetProductAsync(id, ct);
    }
}
