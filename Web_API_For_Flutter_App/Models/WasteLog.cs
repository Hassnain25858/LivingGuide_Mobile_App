using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace EcoLifeAPI.Models
{
    public class WasteLog
    {
        [Key]
        public string Id { get; set; } = Guid.NewGuid().ToString();

        [Required]
        public string Uid { get; set; } = string.Empty;

        // "recycling" | "composting" | "plastic"
        [Required, MaxLength(50)]
        public string WasteType { get; set; } = string.Empty;

        [MaxLength(100)]
        public string? Material { get; set; }  // e.g. "glass", "paper", "PET"

        [Required, Column(TypeName = "decimal(10,4)")]
        public decimal QuantityKg { get; set; }

        [MaxLength(300)]
        public string? Note { get; set; }

        public DateTime LogDate { get; set; } = DateTime.UtcNow.Date;

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        // Navigation
        [ForeignKey("Uid")]
        public User? User { get; set; }
    }
}
