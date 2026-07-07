// Controllers/ProfileController.cs

using EcoLifeAPI.Data;
using EcoLifeAPI.DTOs;
using EcoLifeAPI.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace EcoLifeAPI.Controllers;

[ApiController]
[Route("api/users")]
[Authorize]
public class ProfileController : ControllerBase
{
    private readonly AppDbContext _db;
    private readonly IWebHostEnvironment _env;

    public ProfileController(AppDbContext db, IWebHostEnvironment env)
    {
        _db = db;
        _env = env;
    }

    // ════════════════════════════════════════════════════════════════
    //  GET /api/users/{uid}/profile
    //  ── Stats bhi include karta hai (carbon, waste, challenges, streak)
    // ════════════════════════════════════════════════════════════════
    [HttpGet("{uid}/profile")]
    public async Task<IActionResult> GetProfile(string uid)
    {
        var user = await _db.Users
            .Include(u => u.CarbonLogs)
            .Include(u => u.WasteLogs)
            .Include(u => u.UserChallenges)
            .FirstOrDefaultAsync(u => u.Uid == uid);

        if (user == null)
            return NotFound(new { message = "User not found." });

        return Ok(MapToDto(user));
    }

    // ════════════════════════════════════════════════════════════════
    //  PUT /api/users/{uid}/profile
    // ════════════════════════════════════════════════════════════════
    [HttpPut("{uid}/profile")]
    public async Task<IActionResult> UpdateProfile(string uid, [FromBody] UpdateProfileDto dto)
    {
        if (!ModelState.IsValid)
            return BadRequest(ModelState);

        var user = await _db.Users
            .Include(u => u.CarbonLogs)
            .Include(u => u.WasteLogs)
            .Include(u => u.UserChallenges)
            .FirstOrDefaultAsync(u => u.Uid == uid);

        if (user == null)
            return NotFound(new { message = "User not found." });

        user.Name = dto.Name.Trim();
        user.Phone = string.IsNullOrWhiteSpace(dto.Phone) ? null : dto.Phone.Trim();
        user.Location = string.IsNullOrWhiteSpace(dto.Location) ? null : dto.Location.Trim();
        user.UpdatedAt = DateTime.UtcNow;

        await _db.SaveChangesAsync();

        return Ok(MapToDto(user));
    }

    // ════════════════════════════════════════════════════════════════
    //  POST /api/users/{uid}/avatar
    // ════════════════════════════════════════════════════════════════
    [HttpPost("{uid}/avatar")]
    [RequestSizeLimit(5 * 1024 * 1024)]
    public async Task<IActionResult> UploadAvatar(string uid, IFormFile avatar)
    {
        if (avatar == null || avatar.Length == 0)
            return BadRequest(new { message = "Please select an image file." });

        var allowed = new[] { ".jpg", ".jpeg", ".png", ".webp" };
        var ext = Path.GetExtension(avatar.FileName).ToLowerInvariant();

        if (!allowed.Contains(ext))
            return BadRequest(new { message = "Only JPG, PNG or WebP allowed." });

        var user = await _db.Users.FirstOrDefaultAsync(u => u.Uid == uid);
        if (user == null)
            return NotFound(new { message = "User not found." });

        // Delete old avatar
        if (!string.IsNullOrEmpty(user.AvatarUrl))
        {
            var oldFile = Path.GetFileName(user.AvatarUrl);
            var oldPath = Path.Combine(_env.WebRootPath, "uploads", "avatars", oldFile);
            if (System.IO.File.Exists(oldPath))
                System.IO.File.Delete(oldPath);
        }

        // Save new avatar
        var dir = Path.Combine(_env.WebRootPath, "uploads", "avatars");
        Directory.CreateDirectory(dir);
        var fileName = $"user_{uid[..8]}_{Guid.NewGuid()}{ext}";
        var filePath = Path.Combine(dir, fileName);

        await using var stream = new FileStream(filePath, FileMode.Create);
        await avatar.CopyToAsync(stream);

        user.AvatarUrl = $"{Request.Scheme}://{Request.Host}/uploads/avatars/{fileName}";
        user.UpdatedAt = DateTime.UtcNow;
        await _db.SaveChangesAsync();

        return Ok(new { avatarUrl = user.AvatarUrl });
    }

    // ════════════════════════════════════════════════════════════════
    //  POST /api/users/{uid}/change-password
    // ════════════════════════════════════════════════════════════════
    [HttpPost("{uid}/change-password")]
    public async Task<IActionResult> ChangePassword(string uid, [FromBody] ChangePasswordDto dto)
    {
        if (!ModelState.IsValid)
            return BadRequest(ModelState);

        var user = await _db.Users.FirstOrDefaultAsync(u => u.Uid == uid);
        if (user == null)
            return NotFound(new { message = "User not found." });

        if (!BCrypt.Net.BCrypt.Verify(dto.CurrentPassword, user.PasswordHash))
            return UnprocessableEntity(new { message = "Current password is incorrect." });

        user.PasswordHash = BCrypt.Net.BCrypt.HashPassword(dto.NewPassword);
        user.UpdatedAt = DateTime.UtcNow;
        await _db.SaveChangesAsync();

        return Ok(new { message = "Password changed successfully." });
    }

    // ════════════════════════════════════════════════════════════════
    //  GET /api/users/{uid}/stats
    // ════════════════════════════════════════════════════════════════
    [HttpGet("{uid}/stats")]
    public async Task<IActionResult> GetStats(string uid)
    {
        var user = await _db.Users
            .Include(u => u.CarbonLogs)
            .Include(u => u.WasteLogs)
            .Include(u => u.UserChallenges)
            .FirstOrDefaultAsync(u => u.Uid == uid);

        if (user == null)
            return NotFound(new { message = "User not found." });

        return Ok(BuildStats(user));
    }

    // ════════════════════════════════════════════════════════════════
    //  DELETE /api/users/{uid}
    // ════════════════════════════════════════════════════════════════
    [HttpDelete("{uid}")]
    public async Task<IActionResult> DeleteAccount(string uid)
    {
        var user = await _db.Users.FirstOrDefaultAsync(u => u.Uid == uid);
        if (user == null)
            return NotFound(new { message = "Account not found." });

        if (!string.IsNullOrEmpty(user.AvatarUrl))
        {
            var fileName = Path.GetFileName(user.AvatarUrl);
            var filePath = Path.Combine(_env.WebRootPath, "uploads", "avatars", fileName);
            if (System.IO.File.Exists(filePath))
                System.IO.File.Delete(filePath);
        }

        _db.Users.Remove(user);
        await _db.SaveChangesAsync();

        return NoContent();
    }

    // ════════════════════════════════════════════════════════════════
    //  HELPERS
    // ════════════════════════════════════════════════════════════════

    // ── MapToDto — ab live stats include karta hai ──────────────────
    private static UserProfileDto MapToDto(User user) => new()
    {
        Uid = user.Uid,
        Name = user.Name,
        Email = user.Email,
        Phone = user.Phone,
        Location = user.Location,
        AvatarUrl = user.AvatarUrl,
        EcoScore = user.EcoScore,
        EcoLevel = GetEcoLevel(user.EcoScore),
        JoinedAt = user.CreatedAt,
        Stats = BuildStats(user),   // ← live calculate (empty nahi)
        Badges = new List<BadgeDto>(),
    };

    // ── Stats live calculate ─────────────────────────────────────────
    private static EcoStatsDto BuildStats(User user)
    {
        var carbonSaved = (double)(user.CarbonLogs?.Sum(c => c.ValueKg) ?? 0);
        var wasteReduced = (double)(user.WasteLogs?.Sum(w => w.QuantityKg) ?? 0);
        var challenges = user.UserChallenges?.Count(uc => uc.Completed) ?? 0;
        var streakDays = CalculateStreak(
            user.CarbonLogs?.Select(c => c.LogDate.Date).ToList() ?? new List<DateTime>());

        return new EcoStatsDto
        {
            CarbonSaved = Math.Round(carbonSaved, 2),
            WasteReduced = Math.Round(wasteReduced, 2),
            ChallengesCompleted = challenges,
            StreakDays = streakDays,
            EnergySaved = 0.0,
        };
    }

    private static string GetEcoLevel(int score) => score switch
    {
        >= 200 => "Legend 🌍",
        >= 150 => "Champion 🏆",
        >= 100 => "Excellent! ⭐",
        >= 70 => "Good Saver 🌿",
        >= 40 => "Getting Started 🌱",
        _ => "Beginner 🌾",
    };

    // ── Streak: consecutive days with at least one carbon log ───────
    private static int CalculateStreak(List<DateTime> dates)
    {
        if (dates.Count == 0) return 0;

        var days = dates.Distinct().OrderByDescending(d => d).ToList();
        var today = DateTime.UtcNow.Date;

        // Agar last log aaj ya kal nahi — streak 0
        if (days[0] < today.AddDays(-1)) return 0;

        var streak = 1;
        for (int i = 0; i < days.Count - 1; i++)
        {
            if ((days[i] - days[i + 1]).Days == 1)
                streak++;
            else
                break;
        }
        return streak;
    }
}