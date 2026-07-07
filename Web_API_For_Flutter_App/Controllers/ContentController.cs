using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using EcoLifeAPI.Data;
using EcoLifeAPI.Models;
using EcoLifeAPI.ViewModels;

namespace EcoLifeAPI.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class ContentController : ControllerBase
    {
        private readonly AppDbContext _db;
        public ContentController(AppDbContext db) => _db = db;

        // GET api/content  (all published, filter by type/tag)
        [HttpGet]
        public async Task<IActionResult> GetAll(
            [FromQuery] string? type,
            [FromQuery] string? tag,
            [FromQuery] string? parentId,
            [FromQuery] string? search)
        {
            var q = _db.Contents
                .Include(c => c.Children)
                .Where(c => c.IsPublished);

            if (!string.IsNullOrEmpty(type))     q = q.Where(c => c.Type == type);
            if (!string.IsNullOrEmpty(tag))      q = q.Where(c => c.Tag  == tag);
            if (!string.IsNullOrEmpty(search))   q = q.Where(c => c.Title.Contains(search));

            // parentId filter: null = root items, otherwise children
            if (parentId == null)
                q = q.Where(c => c.ParentId == null);
            else
                q = q.Where(c => c.ParentId == parentId);

            var list = await q
                .OrderByDescending(c => c.PublishedAt)
                .Select(c => new ContentVM
                {
                    Id           = c.Id,
                    ParentId     = c.ParentId,
                    Type         = c.Type,
                    Title        = c.Title,
                    Summary      = c.Summary,
                    Url          = c.Url,
                    ThumbnailUrl = c.ThumbnailUrl,
                    Tag          = c.Tag,
                    IsPublished  = c.IsPublished,
                    PublishedAt  = c.PublishedAt,
                })
                .ToListAsync();

            return Ok(list);
        }

        // GET api/content/{id}
        [HttpGet("{id}")]
        public async Task<IActionResult> GetOne(string id)
        {
            var c = await _db.Contents
                .Include(x => x.Children)
                .FirstOrDefaultAsync(x => x.Id == id && x.IsPublished);

            if (c == null) return NotFound();

            return Ok(new ContentVM
            {
                Id = c.Id, ParentId = c.ParentId, Type = c.Type,
                Title = c.Title, Summary = c.Summary, Url = c.Url,
                Body = c.Body, ThumbnailUrl = c.ThumbnailUrl,
                Tag = c.Tag, IsPublished = c.IsPublished,
                PublishedAt = c.PublishedAt,
                Children = c.Children.Select(ch => new ContentVM
                {
                    Id = ch.Id, Type = ch.Type, Title = ch.Title,
                    Summary = ch.Summary, ThumbnailUrl = ch.ThumbnailUrl,
                    Tag = ch.Tag, IsPublished = ch.IsPublished,
                    PublishedAt = ch.PublishedAt,
                }).ToList(),
            });
        }

        // POST api/content  (admin)
        [HttpPost]
        [Authorize]
        public async Task<IActionResult> Create([FromBody] CreateContentVM vm)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);

            var c = new Content
            {
                ParentId     = vm.ParentId,
                Type         = vm.Type,
                Title        = vm.Title,
                Summary      = vm.Summary,
                Url          = vm.Url,
                Body         = vm.Body,
                ThumbnailUrl = vm.ThumbnailUrl,
                Tag          = vm.Tag,
                IsPublished  = vm.IsPublished,
                PublishedAt  = DateTime.UtcNow,
            };

            _db.Contents.Add(c);
            await _db.SaveChangesAsync();
            return CreatedAtAction(nameof(GetOne), new { id = c.Id }, c.Id);
        }

        // PUT api/content/{id}
        [HttpPut("{id}")]
        [Authorize]
        public async Task<IActionResult> Update(string id, [FromBody] UpdateContentVM vm)
        {
            var c = await _db.Contents.FindAsync(id);
            if (c == null) return NotFound();

            if (vm.Title        != null) c.Title        = vm.Title;
            if (vm.Summary      != null) c.Summary      = vm.Summary;
            if (vm.Url          != null) c.Url          = vm.Url;
            if (vm.Body         != null) c.Body         = vm.Body;
            if (vm.ThumbnailUrl != null) c.ThumbnailUrl = vm.ThumbnailUrl;
            if (vm.Tag          != null) c.Tag          = vm.Tag;
            if (vm.IsPublished  != null) c.IsPublished  = vm.IsPublished.Value;

            await _db.SaveChangesAsync();
            return Ok(new { message = "Content updated." });
        }

        // DELETE api/content/{id}
        [HttpDelete("{id}")]
        [Authorize]
        public async Task<IActionResult> Delete(string id)
        {
            var c = await _db.Contents.FindAsync(id);
            if (c == null) return NotFound();
            _db.Contents.Remove(c);
            await _db.SaveChangesAsync();
            return Ok(new { message = "Content deleted." });
        }
        // GET api/content/admin/all  (Admin — sab content, published + unpublished)
        [HttpGet("admin/all")]
        [Authorize(Roles = "admin")]
        public async Task<IActionResult> GetAllAdmin(
            [FromQuery] string? type,
            [FromQuery] string? tag,
            [FromQuery] string? search)
        {
            var q = _db.Contents.AsQueryable();  // ? koi filter nahi

            if (!string.IsNullOrEmpty(type)) q = q.Where(c => c.Type == type);
            if (!string.IsNullOrEmpty(tag)) q = q.Where(c => c.Tag == tag);
            if (!string.IsNullOrEmpty(search)) q = q.Where(c => c.Title.Contains(search));

            var list = await q
                .OrderByDescending(c => c.PublishedAt)
                .Select(c => new ContentVM
                {
                    Id = c.Id,
                    ParentId = c.ParentId,
                    Type = c.Type,
                    Title = c.Title,
                    Summary = c.Summary,
                    Url = c.Url,
                    Body = c.Body,
                    ThumbnailUrl = c.ThumbnailUrl,
                    Tag = c.Tag,
                    IsPublished = c.IsPublished,
                    PublishedAt = c.PublishedAt,
                })
                .ToListAsync();

            return Ok(list);
        }
    }
}
