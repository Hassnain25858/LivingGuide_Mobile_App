using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace EcoLifeAPI.Models
{
    public class CarbonLog
    {
        [Key]
        public string Id { get; set; } = Guid.NewGuid().ToString();

        [Required]
        public string Uid { get; set; } = string.Empty;

        // "transport" | "food" | "energy"
        [Required, MaxLength(50)]
        public string ActivityType { get; set; } = string.Empty;

        // sub-type e.g. "car", "bus", "beef", "electricity"
        [MaxLength(100)]
        public string? SubType { get; set; }

        [Required, Column(TypeName = "decimal(10,4)")]
        public decimal ValueKg { get; set; }

        [MaxLength(300)]
        public string? Note { get; set; }

        public DateTime LogDate { get; set; } = DateTime.UtcNow.Date;

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        // Navigation
        [ForeignKey("Uid")]
        public User? User { get; set; }
    }
}
