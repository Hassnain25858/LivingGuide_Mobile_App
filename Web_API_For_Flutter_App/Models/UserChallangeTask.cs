using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace EcoLifeAPI.Models
{
    public class UserChallengeTask
    {
        [Key]
        public string Id { get; set; } = Guid.NewGuid().ToString();

        [Required]
        public string Uid { get; set; } = string.Empty;

        [Required]
        public string ChallengeTaskId { get; set; } = string.Empty;

        public bool IsCompleted { get; set; } = false;
        public DateTime? CompletedAt { get; set; }
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        // Navigation
        [ForeignKey("Uid")]
        public User? User { get; set; }

        [ForeignKey("ChallengeTaskId")]
        public ChallengeTask? ChallengeTask { get; set; }
    }
}