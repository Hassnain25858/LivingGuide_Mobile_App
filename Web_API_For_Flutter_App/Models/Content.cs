using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace EcoLifeAPI.Models
{
    public class Content
    {
        [Key]
        public string Id { get; set; } = Guid.NewGuid().ToString();

        // Self-referencing for categories: null = root/category
        public string? ParentId { get; set; }

        // "article" | "video" | "infographic" | "category"
        [Required, MaxLength(30)]
        public string Type { get; set; } = "article";

        [Required, MaxLength(200)]
        public string Title { get; set; } = string.Empty;

        [MaxLength(500)]
        public string? Summary { get; set; }

        // URL for video/infographic, or body text for articles
        [MaxLength(2000)]
        public string? Url { get; set; }

        public string? Body { get; set; }

        [MaxLength(500)]
        public string? ThumbnailUrl { get; set; }

        // "plastic" | "energy" | "food" | "transport" | "general"
        [MaxLength(50)]
        public string? Tag { get; set; }

        public bool IsPublished { get; set; } = true;

        public DateTime PublishedAt { get; set; } = DateTime.UtcNow;

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        // Self-referencing navigation
        [ForeignKey("ParentId")]
        public Content? Parent { get; set; }

        public ICollection<Content> Children { get; set; } = new List<Content>();
    }
}
