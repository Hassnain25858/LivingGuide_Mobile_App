using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace EcoLifeAPI.Models
{
    public class ForumPost
    {
        [Key]
        public string Id { get; set; } = Guid.NewGuid().ToString();

        [Required]
        public string Uid { get; set; } = string.Empty;

        [Required, MaxLength(200)]
        public string Title { get; set; } = string.Empty;

        [Required]
        public string Body { get; set; } = string.Empty;

        // "general" | "tips" | "challenge" | "question"
        [MaxLength(50)]
        public string? Category { get; set; }
        [MaxLength(10)]
        public string? Avatar { get; set; } = "??";
        public int Likes { get; set; } = 0;
        public string? LikedByUsers { get; set; } // comma-separated user IDs

        public bool IsPinned { get; set; } = false;

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

        // Navigation
        [ForeignKey("Uid")]
        public User? User { get; set; }
    }
}
