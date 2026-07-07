using System.ComponentModel.DataAnnotations;

namespace EcoLifeAPI.ViewModels
{
    public class ForumPostVM
    {
        public string Id { get; set; } = string.Empty;
        public string Uid { get; set; } = string.Empty;
        public string AuthorName { get; set; } = string.Empty;
        public string? AuthorAvatar { get; set; }
        public string Title { get; set; } = string.Empty;
        public string Body { get; set; } = string.Empty;
        public string? Category { get; set; }
        public int Likes { get; set; }
        public string? LikedByUsers { get; set; } // comma-separated user IDs
        public bool IsLikedByMe { get; set; }

        public bool IsPinned { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime UpdatedAt { get; set; }
    }

    public class CreateForumPostVM
    {
        [Required, MaxLength(200)]
        public string Title { get; set; } = string.Empty;

        [Required]
        public string Body { get; set; } = string.Empty;

        [MaxLength(50)]
        public string? Category { get; set; }

        [MaxLength(10)]
        public string? Avatar { get; set; }
    }

    public class UpdateForumPostVM
    {
        [MaxLength(200)]
        public string? Title { get; set; }

        public string? Body { get; set; }

        [MaxLength(50)]
        public string? Category { get; set; }
    }
}