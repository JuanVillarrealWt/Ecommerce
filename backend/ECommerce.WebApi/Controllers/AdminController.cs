using System.Security.Claims;
using ECommerce.Application.Customers;
using ECommerce.Application.Orders;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ECommerce.WebApi.Controllers;

[ApiController]
[Route("api/admin")]
[Authorize(Roles = "Admin")]
public sealed class AdminController(ICustomerService customers, IOrderService orders) : ControllerBase
{
    [HttpGet("users")]
    public async Task<IActionResult> Users(CancellationToken ct) => Ok((await customers.GetAllAsync(ct)).Select(c => new { c.Id, c.Name, c.Email, c.IsBlocked }));

    [HttpPut("users/{id:int}/block")]
    public async Task<IActionResult> SetBlocked(int id, [FromBody] BlockUserRequest request, CancellationToken ct)
    {
        if (int.TryParse(User.FindFirst(ClaimTypes.NameIdentifier)?.Value, out var adminId) && adminId == id)
            return BadRequest(new ProblemDetails { Title = "Acción no permitida", Detail = "No puedes bloquear tu propia cuenta." });
        try { await customers.SetBlockedAsync(id, request.Blocked, ct); return NoContent(); }
        catch (KeyNotFoundException ex) { return NotFound(new ProblemDetails { Title = "Usuario no encontrado", Detail = ex.Message }); }
    }

    [HttpGet("sales")]
    public async Task<IActionResult> Sales(CancellationToken ct)
    {
        var users = await customers.GetAllAsync(ct);
        var allOrders = new List<ECommerce.Domain.Orders.Order>();
        foreach (var customer in users)
            allOrders.AddRange(await orders.GetCustomerOrdersAsync(customer.PartnerId, ct));
        var uniqueOrders = allOrders.GroupBy(o => o.Id).Select(g => g.First()).ToArray();
        var paid = uniqueOrders.Where(o => o.State is "sale" or "done").ToArray();
        return Ok(new { userCount = users.Count, orderCount = paid.Length, salesTotal = paid.Sum(o => o.AmountTotal), currency = paid.FirstOrDefault()?.CurrencyCode ?? "USD", recentOrders = paid.OrderByDescending(o => o.CreatedAt).Take(20).Select(o => new { o.Id, o.Name, o.PartnerName, o.AmountTotal, o.CurrencyCode, o.CreatedAt, o.State }) });
    }
}

public sealed record BlockUserRequest(bool Blocked);
