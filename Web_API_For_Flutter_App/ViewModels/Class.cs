// DTOs/ProfileDtos.cs — EcoLifeAPI

using System.ComponentModel.DataAnnotations;

// DTOs/UserProfileDto.cs

namespace EcoLifeAPI.DTOs;

public class UserProfileDto
{
    public string Uid { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string? Phone { get; set; }
    public string? Location { get; set; }
    public string? AvatarUrl { get; set; }
    public int EcoScore { get; set; }
    public string EcoLevel { get; set; } = string.Empty;
    public DateTime JoinedAt { get; set; }
    public EcoStatsDto Stats { get; set; } = new();
    public List<BadgeDto> Badges { get; set; } = new();
}

public class EcoStatsDto
{
    public double CarbonSaved { get; set; }
    public double WasteReduced { get; set; }
    public int ChallengesCompleted { get; set; }
    public int StreakDays { get; set; }
    public double EnergySaved { get; set; }
}

public class BadgeDto
{
    public string Id { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public string Icon { get; set; } = "🏆";
    public string Description { get; set; } = string.Empty;
    public DateTime EarnedAt { get; set; }
}

public class UpdateProfileDto
{
    public string Name { get; set; } = string.Empty;
    public string? Phone { get; set; }
    public string? Location { get; set; }
}

public class ChangePasswordDto
{
    public string CurrentPassword { get; set; } = string.Empty;
    public string NewPassword { get; set; } = string.Empty;
}