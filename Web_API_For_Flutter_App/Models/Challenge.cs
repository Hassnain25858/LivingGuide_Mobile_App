using System.ComponentModel.DataAnnotations;

namespace EcoLifeAPI.Models
{
    public class Challenge
    {
        [Key]
        public string Id { get; set; } = Guid.NewGuid().ToString();

        [Required, MaxLength(150)]
        public string Title { get; set; } = string.Empty;

        [MaxLength(500)]
        public string? Description { get; set; }

        [MaxLength(10)]
        public string? Emoji { get; set; }

        // "weekly" | "monthly" | "daily"
        [Required, MaxLength(20)]
        public string Type { get; set; } = "weekly";

        // "plastic" | "energy" | "transport" | "food" | "general"
        [MaxLength(50)]
        public string? Category { get; set; }

        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }

        [MaxLength(50)]
        public string? Duration { get; set; }  // "7 days", "30 days"

        public int EcoPoints { get; set; } = 0;

        // Tips JSON array — ["tip1", "tip2", "tip3"]
        public string? TipsJson { get; set; }

        public bool IsActive { get; set; } = true;
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        // Navigation
        public ICollection<ChallengeTask> Tasks { get; set; } = new List<ChallengeTask>();
        public ICollection<UserChallenge> UserChallenges { get; set; } = new List<UserChallenge>();
    }
}