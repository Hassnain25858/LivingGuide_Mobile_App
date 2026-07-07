using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;
using EcoLifeAPI.Data;
using EcoLifeAPI.ViewModels;

namespace EcoLifeAPI.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    [Authorize]
    public class UsersController : ControllerBase
    {
        private readonly AppDbContext _db;
        public UsersController(AppDbContext db) => _db = db;

        private string CurrentUid =>
            User.FindFirstValue(ClaimTypes.NameIdentifier)
            ?? User.FindFirstValue(JwtClaimTypes.Sub)!;

        // ?? GET api/users/all  (Admin only) ??
        [HttpGet("all")]
        [Authorize(Roles = "admin")]
        public async Task<IActionResult> GetAllUsers()
        {
            var users = await _db.Users
                .Select(u => new UserProfileVM
                {
                    Uid = u.Uid,
                    Name = u.Name,
                    Email = u.Email,
                    Phone = u.Phone,
                    AvatarUrl = u.AvatarUrl,
                    Location = u.Location,
                    EcoScore = u.EcoScore,
                    CreatedAt = u.CreatedAt,
                    Role = u.Role,
                })
                .ToListAsync();

            return Ok(users);
        }

        // ?? GET api/users/profile ??
        [HttpGet("profile")]
        public async Task<IActionResult> GetProfile()
        {
            var user = await _db.Users.FindAsync(CurrentUid);
            if (user == null) return NotFound();

            return Ok(new UserProfileVM
            {
                Uid = user.Uid,
                Name = user.Name,
                Email = user.Email,
                Phone = user.Phone,
                AvatarUrl = user.AvatarUrl,
                Location = user.Location,
                EcoScore = user.EcoScore,
                CreatedAt = user.CreatedAt,
                Role = user.Role,
            });
        }

        // ?? PUT api/users/profile ??
        [HttpPut("profile")]
        public async Task<IActionResult> UpdateProfile([FromBody] UpdateProfileVM vm)
        {
            var user = await _db.Users.FindAsync(CurrentUid);
            if (user == null) return NotFound();

            if (vm.Name != null) user.Name = vm.Name;
            if (vm.Phone != null) user.Phone = vm.Phone;
            if (vm.AvatarUrl != null) user.AvatarUrl = vm.AvatarUrl;
            if (vm.Location != null) user.Location = vm.Location;
            user.UpdatedAt = DateTime.UtcNow;

            await _db.SaveChangesAsync();
            return Ok(new { message = "Profile updated." });
        }

        // ?? DELETE api/users/profile (apna account) ??
        [HttpDelete("profile")]
        public async Task<IActionResult> DeleteAccount()
        {
            var user = await _db.Users.FindAsync(CurrentUid);
            if (user == null) return NotFound();

            _db.Users.Remove(user);
            await _db.SaveChangesAsync();
            return Ok(new { message = "Account deleted." });
        }

        // ?? DELETE api/users/{uid}  (Admin only) ??
        [HttpDelete("{uid}")]
        [Authorize(Roles = "admin")]
        public async Task<IActionResult> DeleteUser(string uid)
        {
            var user = await _db.Users.FindAsync(uid);
            if (user == null) return NotFound(new { message = "User not found." });

            _db.Users.Remove(user);
            await _db.SaveChangesAsync();
            return Ok(new { message = "User deleted." });
        }
    }

    internal static class JwtClaimTypes
    {
        public const string Sub = "sub";
    }
}