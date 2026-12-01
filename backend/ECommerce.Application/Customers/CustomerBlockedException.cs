namespace ECommerce.Application.Customers;

public sealed class CustomerBlockedException(string message) : Exception(message);
