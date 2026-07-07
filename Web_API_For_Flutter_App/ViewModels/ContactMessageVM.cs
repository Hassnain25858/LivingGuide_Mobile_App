using System.ComponentModel.DataAnnotations;

namespace EcoLifeAPI.ViewModels
{
    // ── Create (public form) ──
    public class CreateContactMessageVM
    {
        [Required, MaxLength(100)]
        public string Name { get; set; } = string.Empty;

        [Required, EmailAddress, MaxLength(200)]
        public string Email { get; set; } = string.Empty;

        [MaxLength(20)]
        public string? Phone { get; set; }

        [Required, MaxLength(500)]
        public string Message { get; set; } = string.Empty;
    }

    // ── Read ──
    public class ContactMessageVM
    {
        public string Id { get; set; } = string.Empty;
        public string? Uid { get; set; }
        public string Name { get; set; } = string.Empty;
        public string Email { get; set; } = string.Empty;
        public string? Phone { get; set; }
        public string Message { get; set; } = string.Empty;
        public string Status { get; set; } = string.Empty;
        public DateTime SentAt { get; set; }
    }

    // ── Update Status (Admin) ──
    public class UpdateContactStatusVM
    {
        // "open" | "replied" | "closed"
        [Required, MaxLength(20)]
        public string Status { get; set; } = string.Empty;
    }
}
