using System.ComponentModel.DataAnnotations;

namespace EcoLifeAPI.ViewModels
{
    // ── Create ──
    public class CreateContentVM
    {
        public string? ParentId { get; set; }

        // "article" | "video" | "infographic" | "category"
        [Required, MaxLength(30)]
        public string Type { get; set; } = "article";

        [Required, MaxLength(200)]
        public string Title { get; set; } = string.Empty;

        [MaxLength(500)]
        public string? Summary { get; set; }

        [MaxLength(2000)]
        public string? Url { get; set; }

        public string? Body { get; set; }

        [MaxLength(500)]
        public string? ThumbnailUrl { get; set; }

        [MaxLength(50)]
        public string? Tag { get; set; }

        public bool IsPublished { get; set; } = true;
    }

    // ── Update ──
    public class UpdateContentVM
    {
        [MaxLength(200)]
        public string? Title { get; set; }

        [MaxLength(500)]
        public string? Summary { get; set; }

        [MaxLength(2000)]
        public string? Url { get; set; }

        public string? Body { get; set; }

        [MaxLength(500)]
        public string? ThumbnailUrl { get; set; }

        [MaxLength(50)]
        public string? Tag { get; set; }

        public bool? IsPublished { get; set; }
    }

    // ── Read ──
    public class ContentVM
    {
        public string Id { get; set; } = string.Empty;
        public string? ParentId { get; set; }
        public string Type { get; set; } = string.Empty;
        public string Title { get; set; } = string.Empty;
        public string? Summary { get; set; }
        public string? Url { get; set; }
        public string? Body { get; set; }
        public string? ThumbnailUrl { get; set; }
        public string? Tag { get; set; }
        public bool IsPublished { get; set; }
        public DateTime PublishedAt { get; set; }
        public List<ContentVM> Children { get; set; } = new();
    }
}
