using Microsoft.EntityFrameworkCore;
using OrderManagement.Data;
using OrderManagement.Models;

namespace OrderManagement.Services;

public class OrderService
{
    private readonly OrderManagementContext _context;

    public OrderService(OrderManagementContext context)
    {
        _context = context;
    }

    public async Task<Order> CreateOrderAsync(int customerId, List<(int ProductId, int Quantity)> items)
    {
        if (items == null || !items.Any())
            throw new ArgumentException("Order must contain at least one item");

        var productIds = items.Select(i => i.ProductId).ToList();
        var products = await _context.Products
            .Where(p => productIds.Contains(p.ProductId))
            .ToListAsync();

        var order = new Order
        {
            CustomerId = customerId,
            OrderDate = DateTime.UtcNow,
            Status = OrderStatus.Pending
        };

        decimal totalAmount = 0;
        foreach (var item in items)
        {
            var product = products.FirstOrDefault(p => p.ProductId == item.ProductId);
            if (product == null)
                throw new InvalidOperationException($"Product {item.ProductId} not found");
            if (product.StockQuantity < item.Quantity)
                throw new InvalidOperationException($"Insufficient stock for product {item.ProductId}");
            if (item.Quantity <= 0)
                throw new ArgumentException($"Invalid quantity for product {item.ProductId}");

            checked
            {
                var itemTotal = product.Price * item.Quantity;
                totalAmount += itemTotal;
            }

            var orderItem = new OrderItem
            {
                ProductId = item.ProductId,
                Quantity = item.Quantity,
                UnitPrice = product.Price,
                TotalPrice = product.Price * item.Quantity
            };

            order.OrderItems.Add(orderItem);
            product.StockQuantity -= item.Quantity;
        }

        order.TotalAmount = totalAmount;
        _context.Orders.Add(order);
        await _context.SaveChangesAsync();
        return order;
    }

    public async Task<List<Order>> GetOrdersByCustomerAsync(int customerId)
    {
        return await _context.Orders
            .Include(o => o.OrderItems)
            .ThenInclude(oi => oi.Product)
            .Where(o => o.CustomerId == customerId)
            .ToListAsync();
    }
}