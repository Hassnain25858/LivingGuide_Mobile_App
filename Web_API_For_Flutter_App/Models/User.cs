using System.ComponentModel.DataAnnotations;

namespace EcoLifeAPI.Models
{
    public class User
    {
        [Key]
        public string Uid { get; set; } = Guid.NewGuid().ToString();

        [Required, MaxLength(100)]
        public string Name { get; set; } = string.Empty;

        [Required, EmailAddress, MaxLength(200)]
        public string Email { get; set; } = string.Empty;

        [Required]
        public string PasswordHash { get; set; } = string.Empty;

        [MaxLength(20)]
        public string? Phone { get; set; }

        [MaxLength(500)]
        public string? AvatarUrl { get; set; }

        [MaxLength(200)]
        public string? Location { get; set; }

        public int EcoScore { get; set; } = 0;
        [MaxLength(20)]
        public string Role { get; set; } = "user";  // default: "user"

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

        // ── Navigation Properties ──
        public ICollection<CarbonLog> CarbonLogs { get; set; } = new List<CarbonLog>();
        public ICollection<WasteLog> WasteLogs { get; set; } = new List<WasteLog>();
        public ICollection<UserChallenge> UserChallenges { get; set; } = new List<UserChallenge>();
        public ICollection<ForumPost> ForumPosts { get; set; } = new List<ForumPost>();
        public ICollection<ContactMessage> ContactMessages { get; set; } = new List<ContactMessage>();

        // ── NEW: Saved/Wishlist Products ──
        public ICollection<UserProduct> UserProducts { get; set; } = new List<UserProduct>();
        // existing code same rahega, bas yeh line add karo collections mein:
        public ICollection<UserChallengeTask> UserChallengeTasks { get; set; }
            = new List<UserChallengeTask>();
    }
}
