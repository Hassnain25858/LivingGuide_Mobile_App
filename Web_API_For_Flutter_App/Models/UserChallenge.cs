using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace EcoLifeAPI.Models
{
    public class UserChallenge
    {
        [Key]
        public string Id { get; set; } = Guid.NewGuid().ToString();

        [Required]
        public string Uid { get; set; } = string.Empty;

        [Required]
        public string ChallengeId { get; set; } = string.Empty;

        // Auto-calculate hoga completed tasks se
        public int ProgressPct { get; set; } = 0;

        public bool Completed { get; set; } = false;
        public DateTime? CompletedAt { get; set; }
        public DateTime JoinedAt { get; set; } = DateTime.UtcNow;
        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

        // Navigation
        [ForeignKey("Uid")]
        public User? User { get; set; }

        [ForeignKey("ChallengeId")]
        public Challenge? Challenge { get; set; }
    }
}