using Microsoft.AspNetCore.Mvc;
using OrderManagement.Services;
using OrderManagement.Models;
using System.ComponentModel.DataAnnotations;

namespace OrderManagement.Controllers;

[ApiController]
[Route("api/[controller]")]
public class OrdersController : ControllerBase
{
    private readonly OrderService _orderService;

    public OrdersController(OrderService orderService)
    {
        _orderService = orderService;
    }

    [HttpPost]
    public async Task<ActionResult<Order>> CreateOrder([FromBody] CreateOrderRequest request)
    {
        try
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            if (request.CustomerId <= 0) return BadRequest("Invalid customer ID");
            if (request.Items == null || !request.Items.Any()) return BadRequest("Order must contain items");
            
            var items = request.Items.Select(i => (i.ProductId, i.Quantity)).ToList();
            var order = await _orderService.CreateOrderAsync(request.CustomerId, items);
            return Ok(order);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(ex.Message);
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(ex.Message);
        }
        catch (Exception ex)
        {
            return StatusCode(500, $"An error occurred while creating the order: {ex.Message}");
        }
    }

    [HttpGet("customer/{customerId}")]
    public async Task<ActionResult<List<Order>>> GetOrdersByCustomer(int customerId)
    {
        try
        {
            if (customerId <= 0) return BadRequest("Invalid customer ID");
            var orders = await _orderService.GetOrdersByCustomerAsync(customerId);
            return Ok(orders);
        }
        catch (Exception ex)
        {
            return StatusCode(500, "An error occurred while retrieving orders");
        }
    }
}

public class CreateOrderRequest
{
    [Range(1, int.MaxValue, ErrorMessage = "Customer ID must be greater than 0")]
    public int CustomerId { get; set; }
    
    [Required(ErrorMessage = "Items are required")]
    public List<OrderItemRequest> Items { get; set; } = new();
}

public class OrderItemRequest
{
    [Range(1, int.MaxValue, ErrorMessage = "Product ID must be greater than 0")]
    public int ProductId { get; set; }
    
    [Range(1, int.MaxValue, ErrorMessage = "Quantity must be greater than 0")]
    public int Quantity { get; set; }
}