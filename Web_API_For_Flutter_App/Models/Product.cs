// Models/Product.cs
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace EcoLifeAPI.Models
{
    public class Product
    {
        [Key]
        public string Id { get; set; } = Guid.NewGuid().ToString();

        [Required, MaxLength(150)]
        public string Name { get; set; } = string.Empty;

        [MaxLength(1000)]
        public string? Description { get; set; }

        [Required, Column(TypeName = "decimal(10,2)")]
        public decimal Price { get; set; }

        // Emoji (🎋, ☀️ etc.)
        [MaxLength(10)]
        public string? Emoji { get; set; }

        // Category: "Kitchen" | "Personal" | "Home" | "Travel" | "Zero Waste" etc.
        [MaxLength(50)]
        public string? Category { get; set; }

        [MaxLength(100)]
        public string? Brand { get; set; }

        // Tags JSON array string: ["BPA-Free","Biodegradable","Zero Plastic"]
        [MaxLength(500)]
        public string? Tags { get; set; }

        // Highlights JSON array string
        [MaxLength(2000)]
        public string? Highlights { get; set; }

        public bool IsAvailable { get; set; } = true;

        [MaxLength(500)]
        public string? AffiliateUrl { get; set; }

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

        public ICollection<UserProduct> UserProducts { get; set; } = new List<UserProduct>();
    }

    public class UserProduct
    {
        [Key]
        public string Id { get; set; } = Guid.NewGuid().ToString();

        [Required]
        public string Uid { get; set; } = string.Empty;

        [Required]
        public string ProductId { get; set; } = string.Empty;

        public bool IsSaved { get; set; } = true;
        public DateTime SavedAt { get; set; } = DateTime.UtcNow;

        [ForeignKey("Uid")]
        public User? User { get; set; }

        [ForeignKey("ProductId")]
        public Product? Product { get; set; }
    }
}