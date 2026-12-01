using ECommerce.Application.Products;
using ECommerce.WebApi.Contracts;
using Microsoft.AspNetCore.Mvc;

namespace ECommerce.WebApi.Controllers;

[ApiController]
[Route("api/products")]
public sealed class ProductsController(GetProducts getProducts, GetProduct getProduct, UpdateCatalogProduct updateProduct) : ControllerBase
{
    [HttpGet]
    [ProducesResponseType<IReadOnlyList<ProductResponse>>(StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<ProductResponse>>> List([FromQuery] int? categoryId, CancellationToken cancellationToken) =>
        Ok((await getProducts.ExecuteAsync(categoryId, cancellationToken)).Select(ProductResponse.From).ToArray());

    [HttpGet("{id:int}")]
    [ProducesResponseType<ProductResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<ProductResponse>> Detail(int id, CancellationToken cancellationToken)
    {
        var product = await getProduct.ExecuteAsync(id, cancellationToken);
        return product is null ? NotFound() : Ok(ProductResponse.From(product));
    }

    [Microsoft.AspNetCore.Authorization.Authorize(Roles = "Admin")]
    [HttpPut("{id:int}")]
    public async Task<ActionResult<ProductResponse>> Update(int id, [FromBody] UpdateProductRequest request, CancellationToken ct)
    {
        try
        {
            var product = await updateProduct.ExecuteAsync(id, request.Name, request.Description ?? string.Empty, request.Price, request.CategoryId, request.Image, ct);
            return product is null ? NotFound() : Ok(ProductResponse.From(product));
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new ProblemDetails { Title = "Datos de producto inválidos", Detail = ex.Message });
        }
    }

    [HttpGet("{id:int}/image")]
    public async Task<IActionResult> Image(int id, CancellationToken cancellationToken)
    {
        var product = await getProduct.ExecuteAsync(id, cancellationToken);
        var source = product?.ImageUrl;
        if (string.IsNullOrWhiteSpace(source)) return NotFound();

        var marker = source.IndexOf(";base64,", StringComparison.OrdinalIgnoreCase);
        if (!source.StartsWith("data:image/", StringComparison.OrdinalIgnoreCase) || marker < 0)
            return NotFound();

        try
        {
            Response.Headers.CacheControl = "public, max-age=86400";
            var contentType = source[5..marker];
            var bytes = Convert.FromBase64String(source[(marker + 8)..]);
            return File(bytes, contentType);
        }
        catch (FormatException)
        {
            return NotFound();
        }
    }
}

public sealed record UpdateProductRequest(string Name, string? Description, decimal Price, int? CategoryId = null, string? Image = null);
