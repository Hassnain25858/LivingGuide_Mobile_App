using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;
using EcoLifeAPI.Data;
using EcoLifeAPI.Models;
using EcoLifeAPI.ViewModels;

namespace EcoLifeAPI.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class ForumPostsController : ControllerBase
    {
        private readonly AppDbContext _db;
        public ForumPostsController(AppDbContext db) => _db = db;

        private string? Uid => User.FindFirstValue(ClaimTypes.NameIdentifier)
                               ?? User.FindFirstValue("sub")
                               ?? User.FindFirstValue("uid");
        // GET api/forumposts
        [HttpGet]
        public async Task<IActionResult> GetAll(
            [FromQuery] string? category,
            [FromQuery] string? search,
            [FromQuery] int page = 1,
            [FromQuery] int pageSize = 20)
        {
            var q = _db.ForumPosts.Include(p => p.User).AsQueryable();

            if (!string.IsNullOrEmpty(category)) q = q.Where(p => p.Category == category);
            if (!string.IsNullOrEmpty(search))
                q = q.Where(p => p.Title.Contains(search) || p.Body.Contains(search));

            var total = await q.CountAsync();
            var list = await q
                .OrderByDescending(p => p.IsPinned)
                .ThenByDescending(p => p.CreatedAt)
                .Skip((page - 1) * pageSize)
                .Take(pageSize)
                .ToListAsync();

            var result = list.Select(p => new ForumPostVM
            {
                Id = p.Id,
                Uid = p.Uid,
                AuthorName = p.User?.Name ?? "Unknown",
                AuthorAvatar = p.Avatar ?? p.User?.AvatarUrl ?? "??",
                Title = p.Title,
                Body = p.Body,
                Category = p.Category,
                Likes = p.Likes,
                IsLikedByMe = (p.LikedByUsers ?? "").Split(',').Contains(Uid ?? ""), // ? ADD

                IsPinned = p.IsPinned,
                CreatedAt = p.CreatedAt,
                UpdatedAt = p.UpdatedAt,
            }).ToList();

            return Ok(new { total, page, pageSize, data = result });
        }

        // GET api/forumposts/{id}
        [HttpGet("{id}")]
        public async Task<IActionResult> GetOne(string id)
        {
            var p = await _db.ForumPosts.Include(x => x.User)
                .FirstOrDefaultAsync(x => x.Id == id);
            if (p == null) return NotFound();

            return Ok(new ForumPostVM
            {
                Id = p.Id,
                Uid = p.Uid,
                AuthorName = p.User?.Name ?? "Unknown",
                AuthorAvatar = p.Avatar ?? p.User?.AvatarUrl ?? "??",
                Title = p.Title,
                Body = p.Body,
                Category = p.Category,
                Likes = p.Likes,
                IsPinned = p.IsPinned,
                CreatedAt = p.CreatedAt,
                UpdatedAt = p.UpdatedAt,
            });
        }

        // GET api/forumposts/my
        [HttpGet("my")]
        [Authorize]
        public async Task<IActionResult> GetMy(
            [FromQuery] int page = 1,
            [FromQuery] int pageSize = 20)
        {
            var q = _db.ForumPosts
                .Include(p => p.User)
                .Where(p => p.Uid == Uid);

            var total = await q.CountAsync();
            var list = await q
                .OrderByDescending(p => p.CreatedAt)
                .Skip((page - 1) * pageSize)
                .Take(pageSize)
                .ToListAsync();

            var result = list.Select(p => new ForumPostVM
            {
                Id = p.Id,
                Uid = p.Uid,
                AuthorName = p.User?.Name ?? "You",
                AuthorAvatar = p.Avatar ?? p.User?.AvatarUrl ?? "??",
                Title = p.Title,
                Body = p.Body,
                Category = p.Category,
                Likes = p.Likes,
                IsPinned = p.IsPinned,
                CreatedAt = p.CreatedAt,
                UpdatedAt = p.UpdatedAt,
            }).ToList();

            return Ok(new { total, page, pageSize, data = result });
        }

        // POST api/forumposts
        [HttpPost]
        [Authorize]
        public async Task<IActionResult> Create([FromBody] CreateForumPostVM vm)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            if (Uid == null) return Unauthorized(new { message = "User ID missing from token" });

            var post = new ForumPost
            {
                Uid = Uid,
                Title = string.IsNullOrEmpty(vm.Title) ? "Post" : vm.Title,
                Body = vm.Body,
                Category = vm.Category,
                Avatar = vm.Avatar ?? "??",
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow,
            };

            _db.ForumPosts.Add(post);
            await _db.SaveChangesAsync();
            return CreatedAtAction(nameof(GetOne), new { id = post.Id }, new { id = post.Id });
        }
        [HttpPut("{id}")]
        [Authorize]
        public async Task<IActionResult> Update(string id, [FromBody] UpdateForumPostVM vm)
        {
            var p = await _db.ForumPosts.FindAsync(id);
            if (p == null) return NotFound();
            if (p.Uid != Uid) return Forbid();

            if (vm.Title != null) p.Title = vm.Title;
            if (vm.Body != null) p.Body = vm.Body;
            if (vm.Category != null) p.Category = vm.Category;
            p.UpdatedAt = DateTime.UtcNow;

            await _db.SaveChangesAsync();
            return Ok(new { message = "Post updated." });
        }

        // POST api/forumposts/{id}/like
        // POST api/forumposts/{id}/like
        [HttpPost("{id}/like")]
        [Authorize]
        public async Task<IActionResult> Like(string id)
        {
            if (Uid == null) return Unauthorized();
            var p = await _db.ForumPosts.FindAsync(id);
            if (p == null) return NotFound();

            var likedBy = (p.LikedByUsers ?? "")
                .Split(',', StringSplitOptions.RemoveEmptyEntries)
                .ToList();

            if (likedBy.Contains(Uid))
                return BadRequest(new { message = "Already liked." });

            likedBy.Add(Uid);
            p.LikedByUsers = string.Join(',', likedBy);
            p.Likes = likedBy.Count;

            await _db.SaveChangesAsync();
            return Ok(new { likes = p.Likes });
        }

        // POST api/forumposts/{id}/unlike
        [HttpPost("{id}/unlike")]
        [Authorize]
        public async Task<IActionResult> Unlike(string id)
        {
            if (Uid == null) return Unauthorized();
            var p = await _db.ForumPosts.FindAsync(id);
            if (p == null) return NotFound();

            var likedBy = (p.LikedByUsers ?? "")
                .Split(',', StringSplitOptions.RemoveEmptyEntries)
                .ToList();

            if (!likedBy.Contains(Uid))
                return BadRequest(new { message = "Not liked yet." });

            likedBy.Remove(Uid);
            p.LikedByUsers = string.Join(',', likedBy);
            p.Likes = likedBy.Count;

            await _db.SaveChangesAsync();
            return Ok(new { likes = p.Likes });
        }
        // DELETE api/forumposts/{id}
        [HttpDelete("{id}")]
        [Authorize]
        public async Task<IActionResult> Delete(string id)
        {
            var p = await _db.ForumPosts.FindAsync(id);
            if (p == null) return NotFound();
            if (p.Uid != Uid) return Forbid();

            _db.ForumPosts.Remove(p);
            await _db.SaveChangesAsync();
            return Ok(new { message = "Post deleted." });
        }
    }
}