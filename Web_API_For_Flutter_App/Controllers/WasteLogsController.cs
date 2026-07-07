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
    [Authorize]
    public class WasteLogsController : ControllerBase
    {
        private readonly AppDbContext _db;
        public WasteLogsController(AppDbContext db) => _db = db;

        private string? Uid => User.FindFirstValue(ClaimTypes.NameIdentifier)
                               ?? User.FindFirstValue("sub")
                               ?? User.FindFirstValue("uid");
        // GET api/wastelogs
        [HttpGet]
        public async Task<IActionResult> GetAll(
            [FromQuery] DateTime? from,
            [FromQuery] DateTime? to,
            [FromQuery] string?   wasteType)
        {
            var q = _db.WasteLogs.Where(w => w.Uid == Uid);

            if (from.HasValue)              q = q.Where(w => w.LogDate >= from.Value.Date);
            if (to.HasValue)               q = q.Where(w => w.LogDate <= to.Value.Date);
            if (!string.IsNullOrEmpty(wasteType))
                                           q = q.Where(w => w.WasteType == wasteType);

            var list = await q
                .OrderByDescending(w => w.LogDate)
                .Select(w => new WasteLogVM
                {
                    Id         = w.Id,
                    Uid        = w.Uid,
                    WasteType  = w.WasteType,
                    Material   = w.Material,
                    QuantityKg = w.QuantityKg,
                    Note       = w.Note,
                    LogDate    = w.LogDate,
                    CreatedAt  = w.CreatedAt,
                })
                .ToListAsync();

            return Ok(list);
        }

        // GET api/wastelogs/summary
        [HttpGet("summary")]
        public async Task<IActionResult> GetSummary()
        {
            var weekStart = DateTime.UtcNow.Date.AddDays(-(int)DateTime.UtcNow.DayOfWeek);

            var thisWeek = await _db.WasteLogs
                .Where(w => w.Uid == Uid && w.LogDate >= weekStart)
                .ToListAsync();

            var byType = thisWeek
                .GroupBy(w => w.WasteType)
                .ToDictionary(g => g.Key, g => g.Sum(x => x.QuantityKg));

            return Ok(new WasteSummaryVM
            {
                TotalKgThisWeek = thisWeek.Sum(w => w.QuantityKg),
                ByWasteType     = byType,
            });
        }

        // GET api/wastelogs/{id}
        [HttpGet("{id}")]
        public async Task<IActionResult> GetOne(string id)
        {
            var w = await _db.WasteLogs.FindAsync(id);
            if (w == null || w.Uid != Uid) return NotFound();
            return Ok(new WasteLogVM
            {
                Id = w.Id, Uid = w.Uid, WasteType = w.WasteType,
                Material = w.Material, QuantityKg = w.QuantityKg,
                Note = w.Note, LogDate = w.LogDate, CreatedAt = w.CreatedAt,
            });
        }

        // POST api/wastelogs
        [HttpPost]
        public async Task<IActionResult> Create([FromBody] CreateWasteLogVM vm)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);

            var log = new WasteLog
            {
                Uid        = Uid,
                WasteType  = vm.WasteType,
                Material   = vm.Material,
                QuantityKg = vm.QuantityKg,
                Note       = vm.Note,
                LogDate    = vm.LogDate?.Date ?? DateTime.UtcNow.Date,
            };

            _db.WasteLogs.Add(log);
            await _db.SaveChangesAsync();
            return CreatedAtAction(nameof(GetOne), new { id = log.Id }, log.Id);
        }

        // DELETE api/wastelogs/{id}
        [HttpDelete("{id}")]
        public async Task<IActionResult> Delete(string id)
        {
            var w = await _db.WasteLogs.FindAsync(id);
            if (w == null || w.Uid != Uid) return NotFound();
            _db.WasteLogs.Remove(w);
            await _db.SaveChangesAsync();
            return Ok(new { message = "Log deleted." });
        }
    }
}
