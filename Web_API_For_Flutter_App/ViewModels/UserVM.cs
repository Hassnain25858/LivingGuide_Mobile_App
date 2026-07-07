using System.ComponentModel.DataAnnotations;

namespace EcoLifeAPI.ViewModels
{
    // ── Register ──
    public class RegisterVM
    {
        [Required, MaxLength(100)]
        public string Name { get; set; } = string.Empty;

        [Required, EmailAddress]
        public string Email { get; set; } = string.Empty;

        [Required, MinLength(6)]
        public string Password { get; set; } = string.Empty;

        [MaxLength(20)]
        public string? Phone { get; set; }
    }

    // ── Login ──
    public class LoginVM
    {
        [Required, EmailAddress]
        public string Email { get; set; } = string.Empty;

        [Required]
        public string Password { get; set; } = string.Empty;
    }

    // ── Login Response (JWT) ──
    public class AuthResponseVM
    {
        public string Token { get; set; } = string.Empty;
        public UserProfileVM User { get; set; } = new();
    }

    // ── Profile (read) ──
    public class UserProfileVM
    {
        public string Uid { get; set; } = string.Empty;
        public string Name { get; set; } = string.Empty;
        public string Email { get; set; } = string.Empty;
        public string? Phone { get; set; }
        public string Role { get; set; } = "user";
        public string? AvatarUrl { get; set; }
        public string? Location { get; set; }
        public int EcoScore { get; set; }
        public DateTime CreatedAt { get; set; }
    }

    // ── Update Profile ──
    public class UpdateProfileVM
    {
        [MaxLength(100)]
        public string? Name { get; set; }

        [MaxLength(20)]
        public string? Phone { get; set; }
        public string Role { get; set; } = "user";
        [MaxLength(500)]
        public string? AvatarUrl { get; set; }

        [MaxLength(200)]
        public string? Location { get; set; }
    }
}
