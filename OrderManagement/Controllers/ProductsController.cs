using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using OrderManagement.Data;
using OrderManagement.Models;

namespace OrderManagement.Controllers;

[ApiController]
[Route("api/[controller]")]
public class ProductsController : ControllerBase
{
    private readonly OrderManagementContext _context;

    public ProductsController(OrderManagementContext context)
    {
        _context = context;
    }

    [HttpGet]
    public async Task<ActionResult<List<Product>>> GetProducts([FromQuery] int page = 1, [FromQuery] int pageSize = 50)
    {
        try
        {
            if (pageSize > 100) pageSize = 100;
            var products = await _context.Products
                .Include(p => p.Category)
                .Skip((page - 1) * pageSize)
                .Take(pageSize)
                .ToListAsync();
            return Ok(products);
        }
        catch (Exception ex)
        {
            return StatusCode(500, "An error occurred while retrieving products");
        }
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<Product>> GetProduct(int id)
    {
        try
        {
            if (id <= 0) return BadRequest("Invalid product ID");
            var product = await _context.Products.Include(p => p.Category).FirstOrDefaultAsync(p => p.ProductId == id);
            return product == null ? NotFound() : Ok(product);
        }
        catch (Exception ex)
        {
            return StatusCode(500, "An error occurred while retrieving the product");
        }
    }

    [HttpPost]
    public async Task<ActionResult<Product>> CreateProduct(Product product)
    {
        try
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            if (product.Price < 0) return BadRequest("Price cannot be negative");
            if (product.StockQuantity < 0) return BadRequest("Stock quantity cannot be negative");
            
            _context.Products.Add(product);
            await _context.SaveChangesAsync();
            return CreatedAtAction(nameof(GetProduct), new { id = product.ProductId }, product);
        }
        catch (Exception ex)
        {
            return StatusCode(500, "An error occurred while creating the product");
        }
    }
}