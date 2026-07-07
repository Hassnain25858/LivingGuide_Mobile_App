using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace EcoLifeAPI.Models
{
    public class ContactMessage
    {
        [Key]
        public string Id { get; set; } = Guid.NewGuid().ToString();

        // nullable — guest users can also send
        public string? Uid { get; set; }

        [Required, MaxLength(100)]
        public string Name { get; set; } = string.Empty;

        [Required, EmailAddress, MaxLength(200)]
        public string Email { get; set; } = string.Empty;

        [MaxLength(20)]
        public string? Phone { get; set; }

        [Required, MaxLength(500)]
        public string Message { get; set; } = string.Empty;

        // "open" | "replied" | "closed"
        [MaxLength(20)]
        public string Status { get; set; } = "open";

        public DateTime SentAt { get; set; } = DateTime.UtcNow;

        // Navigation
        [ForeignKey("Uid")]
        public User? User { get; set; }
    }
}
