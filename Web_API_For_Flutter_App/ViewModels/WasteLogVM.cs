using System.ComponentModel.DataAnnotations;

namespace EcoLifeAPI.ViewModels
{
    // ── Create ──
    public class CreateWasteLogVM
    {
        // "recycling" | "composting" | "plastic"
        [Required, MaxLength(50)]
        public string WasteType { get; set; } = string.Empty;

        [MaxLength(100)]
        public string? Material { get; set; }

        [Required, Range(0.0001, 99999)]
        public decimal QuantityKg { get; set; }

        [MaxLength(300)]
        public string? Note { get; set; }

        public DateTime? LogDate { get; set; }
    }

    // ── Read ──
    public class WasteLogVM
    {
        public string Id { get; set; } = string.Empty;
        public string Uid { get; set; } = string.Empty;
        public string WasteType { get; set; } = string.Empty;
        public string? Material { get; set; }
        public decimal QuantityKg { get; set; }
        public string? Note { get; set; }
        public DateTime LogDate { get; set; }
        public DateTime CreatedAt { get; set; }
    }

    // ── Summary ──
    public class WasteSummaryVM
    {
        public decimal TotalKgThisWeek { get; set; }
        public Dictionary<string, decimal> ByWasteType { get; set; } = new();
    }
}
