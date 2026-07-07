using System.ComponentModel.DataAnnotations;

namespace EcoLifeAPI.ViewModels
{
    // ── Challenge Task ──
    public class ChallengeTaskVM
    {
        public string Id { get; set; } = string.Empty;
        public string Title { get; set; } = string.Empty;
        public int OrderIndex { get; set; }
    }

    // ── Challenge Task with user progress ──
    public class ChallengeTaskWithProgressVM
    {
        public string Id { get; set; } = string.Empty;
        public string Title { get; set; } = string.Empty;
        public int OrderIndex { get; set; }
        public bool IsCompleted { get; set; }
    }

    // ── Read ──
    public class ChallengeVM
    {
        public string Id { get; set; } = string.Empty;
        public string Title { get; set; } = string.Empty;
        public string? Description { get; set; }
        public string? Emoji { get; set; }
        public string Type { get; set; } = string.Empty;
        public string? Category { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public string? Duration { get; set; }
        public int EcoPoints { get; set; }
        public bool IsActive { get; set; }
        public int TotalParticipants { get; set; }
        public List<string>? Tips { get; set; }
        public List<ChallengeTaskVM>? Tasks { get; set; }
    }

    // ── User challenge read ──
    public class UserChallengeVM
    {
        public string Id { get; set; } = string.Empty;
        public ChallengeVM? Challenge { get; set; }
        public int ProgressPct { get; set; }
        public bool Completed { get; set; }
        public DateTime? CompletedAt { get; set; }
        public DateTime JoinedAt { get; set; }
    }

    // ── Join challenge ──
    public class JoinChallengeVM
    {
        [Required]
        public string ChallengeId { get; set; } = string.Empty;
    }

    // ── Complete a task ──
    public class CompleteTaskVM
    {
        [Required]
        public string ChallengeTaskId { get; set; } = string.Empty;
    }

    // ── Update progress manually ──
    public class UpdateProgressVM
    {
        [Required, Range(0, 100)]
        public int ProgressPct { get; set; }
    }

    // ── Create (Admin) ──
    public class CreateChallengeVM
    {
        [Required, MaxLength(150)]
        public string Title { get; set; } = string.Empty;

        [MaxLength(500)]
        public string? Description { get; set; }

        [MaxLength(10)]
        public string? Emoji { get; set; }

        [Required, MaxLength(20)]
        public string Type { get; set; } = "weekly";

        [MaxLength(50)]
        public string? Category { get; set; }

        [Required]
        public DateTime StartDate { get; set; }

        [Required]
        public DateTime EndDate { get; set; }

        [MaxLength(50)]
        public string? Duration { get; set; }

        public int EcoPoints { get; set; } = 0;

        public List<string>? Tips { get; set; }

        public List<string>? Tasks { get; set; }
    }
}