using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace EcoLifeAPI.Models
{
    public class ChallengeTask
    {
        [Key]
        public string Id { get; set; } = Guid.NewGuid().ToString();

        [Required]
        public string ChallengeId { get; set; } = string.Empty;

        [Required, MaxLength(300)]
        public string Title { get; set; } = string.Empty;

        // Task ki sequence order
        public int OrderIndex { get; set; } = 0;

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        // Navigation
        [ForeignKey("ChallengeId")]
        public Challenge? Challenge { get; set; }

        public ICollection<UserChallengeTask> UserChallengeTasks { get; set; }
            = new List<UserChallengeTask>();
    }
}