using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using EcoLifeAPI.Data;
using EcoLifeAPI.Models;
using EcoLifeAPI.ViewModels;

namespace EcoLifeAPI.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class AuthController : ControllerBase
    {
        private readonly AppDbContext _db;
        private readonly IConfiguration _config;

        public AuthController(AppDbContext db, IConfiguration config)
        {
            _db = db;
            _config = config;
        }

        // POST api/auth/register
        [HttpPost("register")]
        public async Task<IActionResult> Register([FromBody] RegisterVM vm)
        {
            if (!ModelState.IsValid)
                return BadRequest(ModelState);

            bool exists = await _db.Users.AnyAsync(u => u.Email == vm.Email);
            if (exists)
                return Conflict(new { message = "Email already registered." });

            var user = new User
            {
                Name          = vm.Name,
                Email         = vm.Email,
                Phone         = vm.Phone,
                Role = "user"   ,// ← har naya user by default "user" role

                PasswordHash = BCrypt.Net.BCrypt.HashPassword(vm.Password),
            };

            _db.Users.Add(user);
            await _db.SaveChangesAsync();

            return Ok(new { message = "Account created successfully.", uid = user.Uid });
        }

        // POST api/auth/login
        [HttpPost("login")]
        public async Task<IActionResult> Login([FromBody] LoginVM vm)
        {
            if (!ModelState.IsValid)
                return BadRequest(ModelState);

            var user = await _db.Users.FirstOrDefaultAsync(u => u.Email == vm.Email);
            if (user == null || !BCrypt.Net.BCrypt.Verify(vm.Password, user.PasswordHash))
                return Unauthorized(new { message = "Invalid email or password." });

            var token = GenerateJwt(user);

            return Ok(new AuthResponseVM
            {
                Token = token,
                User  = MapProfile(user)
            });
        }

        // ── Helper: Generate JWT ──
        private string GenerateJwt(User user)
        {
            var key     = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_config["Jwt:Key"]!));
            var creds   = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);
            var expires = DateTime.UtcNow.AddDays(30);

            var claims = new[]
            {
                new Claim(JwtRegisteredClaimNames.Sub, user.Uid),
                new Claim(JwtRegisteredClaimNames.Email, user.Email),
                new Claim("name", user.Name),
                    new Claim(ClaimTypes.Role, user.Role),   // ← yeh add karein

                new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString()),
            };

            var token = new JwtSecurityToken(
                issuer:             _config["Jwt:Issuer"],
                audience:           _config["Jwt:Audience"],
                claims:             claims,
                expires:            expires,
                signingCredentials: creds
            );

            return new JwtSecurityTokenHandler().WriteToken(token);
        }

        private static UserProfileVM MapProfile(User u) => new()
        {
            Uid       = u.Uid,
            Name      = u.Name,
            Email     = u.Email,
            Phone     = u.Phone,
            Role = u.Role,   // ← yeh add karein

            AvatarUrl = u.AvatarUrl,
            Location  = u.Location,
            EcoScore  = u.EcoScore,
            CreatedAt = u.CreatedAt,
        };
    }
}
