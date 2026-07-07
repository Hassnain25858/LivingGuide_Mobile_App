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
    public class ContactMessagesController : ControllerBase
    {
        private readonly AppDbContext _db;
        public ContactMessagesController(AppDbContext db) => _db = db;

        private string? Uid => User.FindFirstValue("sub");

        // POST api/contactmessages  (public — any user/guest can send)
        [HttpPost]
        public async Task<IActionResult> Send([FromBody] CreateContactMessageVM vm)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);

            var msg = new ContactMessage
            {
                Uid     = Uid,   // null if not logged in
                Name    = vm.Name,
                Email   = vm.Email,
                Phone   = vm.Phone,
                Message = vm.Message,
            };

            _db.ContactMessages.Add(msg);
            await _db.SaveChangesAsync();
            return Ok(new { message = "Message sent successfully. We'll reply soon! 🌿" });
        }

        // GET api/contactmessages  (admin — all messages)
        [HttpGet]
        [Authorize]
        public async Task<IActionResult> GetAll(
            [FromQuery] string? status,
            [FromQuery] int page     = 1,
            [FromQuery] int pageSize = 20)
        {
            var q = _db.ContactMessages.AsQueryable();

            if (!string.IsNullOrEmpty(status))
                q = q.Where(m => m.Status == status);

            var total = await q.CountAsync();
            var list  = await q
                .OrderByDescending(m => m.SentAt)
                .Skip((page - 1) * pageSize)
                .Take(pageSize)
                .Select(m => new ContactMessageVM
                {
                    Id      = m.Id,
                    Uid     = m.Uid,
                    Name    = m.Name,
                    Email   = m.Email,
                    Phone   = m.Phone,
                    Message = m.Message,
                    Status  = m.Status,
                    SentAt  = m.SentAt,
                })
                .ToListAsync();

            return Ok(new { total, page, pageSize, data = list });
        }

        // GET api/contactmessages/{id}  (admin)
        [HttpGet("{id}")]
        [Authorize]
        public async Task<IActionResult> GetOne(string id)
        {
            var m = await _db.ContactMessages.FindAsync(id);
            if (m == null) return NotFound();

            return Ok(new ContactMessageVM
            {
                Id = m.Id, Uid = m.Uid, Name = m.Name,
                Email = m.Email, Phone = m.Phone,
                Message = m.Message, Status = m.Status, SentAt = m.SentAt,
            });
        }

        // PATCH api/contactmessages/{id}/status  (admin updates status)
        [HttpPatch("{id}/status")]
        [Authorize]
        public async Task<IActionResult> UpdateStatus(string id,
            [FromBody] UpdateContactStatusVM vm)
        {
            var allowed = new[] { "open", "replied", "closed" };
            if (!allowed.Contains(vm.Status))
                return BadRequest(new { message = "Status must be: open, replied, or closed." });

            var m = await _db.ContactMessages.FindAsync(id);
            if (m == null) return NotFound();

            m.Status = vm.Status;
            await _db.SaveChangesAsync();
            return Ok(new { message = "Status updated.", status = m.Status });
        }

        // DELETE api/contactmessages/{id}  (admin)
        [HttpDelete("{id}")]
        [Authorize]
        public async Task<IActionResult> Delete(string id)
        {
            var m = await _db.ContactMessages.FindAsync(id);
            if (m == null) return NotFound();
            _db.ContactMessages.Remove(m);
            await _db.SaveChangesAsync();
            return Ok(new { message = "Message deleted." });
        }
    }
}
