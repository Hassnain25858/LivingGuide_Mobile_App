using System.ComponentModel.DataAnnotations;

namespace EcoLifeAPI.ViewModels
{
    // ── Create ──
    public class CreateCarbonLogVM
    {
        // "transport" | "food" | "energy"
        [Required, MaxLength(50)]
        public string ActivityType { get; set; } = string.Empty;

        [MaxLength(100)]
        public string? SubType { get; set; }

        [Required, Range(0.0001, 99999)]
        public decimal ValueKg { get; set; }

        [MaxLength(300)]
        public string? Note { get; set; }

        public DateTime? LogDate { get; set; }
    }

    // ── Read ──
    public class CarbonLogVM
    {
        public string Id { get; set; } = string.Empty;
        public string Uid { get; set; } = string.Empty;
        public string ActivityType { get; set; } = string.Empty;
        public string? SubType { get; set; }
        public decimal ValueKg { get; set; }
        public string? Note { get; set; }
        public DateTime LogDate { get; set; }
        public DateTime CreatedAt { get; set; }
    }

    // ── Summary (for dashboard) ──
    public class CarbonSummaryVM
    {
        public decimal TotalKgThisWeek { get; set; }
        public decimal TotalKgLastWeek { get; set; }
        public decimal ChangePercent { get; set; }
        public Dictionary<string, decimal> ByActivityType { get; set; } = new();
    }
}
