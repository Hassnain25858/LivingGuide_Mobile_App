// Controllers/ProductsController.cs
using EcoLifeAPI.Data;
using EcoLifeAPI.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;

namespace EcoLifeAPI.Controllers
{
    [ApiController]
    [Route("api/products")]
    public class ProductsController : ControllerBase
    {
        private readonly AppDbContext _db;

        public ProductsController(AppDbContext db)
        {
            _db = db;
        }

        // GET /api/products
        [HttpGet]
        public async Task<IActionResult> GetAll(
            [FromQuery] string? category,
            [FromQuery] string? search)
        {
            var query = _db.Products.Where(p => p.IsAvailable);

            if (!string.IsNullOrEmpty(category) && category.ToLower() != "all")
                query = query.Where(p =>
                    p.Category != null &&
                    p.Category.ToLower() == category.ToLower());

            if (!string.IsNullOrEmpty(search))
                query = query.Where(p =>
                    p.Name.Contains(search) ||
                    (p.Description != null && p.Description.Contains(search)));

            var products = await query
                .OrderByDescending(p => p.CreatedAt)
                .Select(p => new
                {
                    p.Id,
                    p.Name,
                    p.Description,
                    p.Price,
                    p.Emoji,
                    p.Category,
                    p.Brand,
                    p.Tags,
                    p.Highlights,
                    p.IsAvailable,
                    p.AffiliateUrl,
                })
                .ToListAsync();

            return Ok(products);
        }

        // GET /api/products/wishlist  ← {id} se PEHLE hona chahiye
        [HttpGet("wishlist")]
        [Authorize]
        public async Task<IActionResult> GetWishlist()
        {
            var uid = User.FindFirstValue(ClaimTypes.NameIdentifier)
                   ?? User.FindFirst("uid")?.Value
                   ?? User.FindFirst("sub")?.Value;

            if (uid == null) return Unauthorized();

            var items = await _db.UserProducts
                .Where(up => up.Uid == uid && up.IsSaved)
                .Include(up => up.Product)
                .Select(up => new {
                    up.Id,
                    up.ProductId,
                    up.SavedAt,
                    product = new
                    {
                        up.Product!.Id,
                        up.Product.Name,
                        up.Product.Emoji,
                        up.Product.Price,
                        up.Product.Category,
                        up.Product.Description,
                        up.Product.AffiliateUrl,
                    }
                })
                .OrderByDescending(up => up.SavedAt)
                .ToListAsync();

            return Ok(items);
        }

        // GET /api/products/{id}
        [HttpGet("{id}")]
        public async Task<IActionResult> GetById(string id)
        {
            var p = await _db.Products
                .Where(p => p.Id == id && p.IsAvailable)
                .Select(p => new
                {
                    p.Id,
                    p.Name,
                    p.Description,
                    p.Price,
                    p.Emoji,
                    p.Category,
                    p.Brand,
                    p.Tags,
                    p.Highlights,
                    p.IsAvailable,
                    p.AffiliateUrl,
                })
                .FirstOrDefaultAsync();

            if (p == null) return NotFound(new { message = "Product not found" });
            return Ok(p);
        }

        // POST /api/products
        [HttpPost]
        public async Task<IActionResult> Create([FromBody] ProductCreateDto dto)
        {
            var product = new Product
            {
                Name = dto.Name,
                Description = dto.Description,
                Price = dto.Price,
                Emoji = dto.Emoji,
                Category = dto.Category,
                Brand = dto.Brand,
                Tags = dto.Tags,
                Highlights = dto.Highlights,
                AffiliateUrl = dto.AffiliateUrl,
            };

            _db.Products.Add(product);
            await _db.SaveChangesAsync();
            return Ok(product);
        }

        // POST /api/products/wishlist
        [HttpPost("wishlist")]
        [Authorize]
        public async Task<IActionResult> AddToWishlist([FromBody] WishlistDto dto)
        {
            var uid = User.FindFirstValue(ClaimTypes.NameIdentifier)
                   ?? User.FindFirst("uid")?.Value
                   ?? User.FindFirst("sub")?.Value;

            if (uid == null) return Unauthorized();

            var exists = await _db.UserProducts
                .AnyAsync(up => up.Uid == uid && up.ProductId == dto.ProductId);

            if (exists) return Conflict(new { message = "Already in wishlist" });

            var product = await _db.Products.FindAsync(dto.ProductId);
            if (product == null) return NotFound(new { message = "Product not found" });

            _db.UserProducts.Add(new UserProduct
            {
                Uid = uid,
                ProductId = dto.ProductId,
                IsSaved = true,
                SavedAt = DateTime.UtcNow,
            });

            await _db.SaveChangesAsync();
            return Ok(new { message = "Added to wishlist" });
        }

        // DELETE /api/products/wishlist/{productId}
        [HttpDelete("wishlist/{productId}")]
        [Authorize]
        public async Task<IActionResult> RemoveFromWishlist(string productId)
        {
            var uid = User.FindFirstValue(ClaimTypes.NameIdentifier)
                   ?? User.FindFirst("uid")?.Value
                   ?? User.FindFirst("sub")?.Value;

            if (uid == null) return Unauthorized();

            var item = await _db.UserProducts
                .FirstOrDefaultAsync(up =>
                    up.Uid == uid &&
                    up.ProductId == productId &&
                    up.IsSaved);

            if (item == null) return NotFound(new { message = "Not in wishlist" });

            _db.UserProducts.Remove(item);
            await _db.SaveChangesAsync();
            return Ok(new { message = "Removed from wishlist" });
        }

        // ── DTOs ──
        public class WishlistDto
        {
            public string ProductId { get; set; } = string.Empty;
        }
    }

    public class ProductCreateDto
    {
        public string Name { get; set; } = string.Empty;
        public string? Description { get; set; }
        public decimal Price { get; set; }
        public string? Emoji { get; set; }
        public string? Category { get; set; }
        public string? Brand { get; set; }
        public string? Tags { get; set; }
        public string? Highlights { get; set; }
        public string? AffiliateUrl { get; set; }
    }
}