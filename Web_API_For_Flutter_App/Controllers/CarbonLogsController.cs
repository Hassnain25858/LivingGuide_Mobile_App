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
    public class CarbonLogsController : ControllerBase
    {
        private readonly AppDbContext _db;
        public CarbonLogsController(AppDbContext db) => _db = db;

        // CarbonLogsController mein:
        private string? Uid => User.FindFirstValue(ClaimTypes.NameIdentifier)
                               ?? User.FindFirstValue("sub")
                               ?? User.FindFirstValue("uid");
        // GET api/carbonlogs  (current user, optional date range)
        [HttpGet]
        public async Task<IActionResult> GetAll(
            [FromQuery] DateTime? from,
            [FromQuery] DateTime? to,
            [FromQuery] string?   activityType)
        {
            var q = _db.CarbonLogs.Where(c => c.Uid == Uid);

            if (from.HasValue)         q = q.Where(c => c.LogDate >= from.Value.Date);
            if (to.HasValue)           q = q.Where(c => c.LogDate <= to.Value.Date);
            if (!string.IsNullOrEmpty(activityType))
                                       q = q.Where(c => c.ActivityType == activityType);

            var list = await q
                .OrderByDescending(c => c.LogDate)
                .Select(c => new CarbonLogVM
                {
                    Id           = c.Id,
                    Uid          = c.Uid,
                    ActivityType = c.ActivityType,
                    SubType      = c.SubType,
                    ValueKg      = c.ValueKg,
                    Note         = c.Note,
                    LogDate      = c.LogDate,
                    CreatedAt    = c.CreatedAt,
                })
                .ToListAsync();

            return Ok(list);
        }

        // GET api/carbonlogs/summary
        [HttpGet("summary")]
        public async Task<IActionResult> GetSummary()
        {
            var now      = DateTime.UtcNow.Date;
            var weekStart = now.AddDays(-(int)now.DayOfWeek);
            var lastWeekStart = weekStart.AddDays(-7);

            var thisWeek = await _db.CarbonLogs
                .Where(c => c.Uid == Uid && c.LogDate >= weekStart)
                .ToListAsync();

            var lastWeek = await _db.CarbonLogs
                .Where(c => c.Uid == Uid && c.LogDate >= lastWeekStart && c.LogDate < weekStart)
                .ToListAsync();

            decimal thisTotal = thisWeek.Sum(c => c.ValueKg);
            decimal lastTotal = lastWeek.Sum(c => c.ValueKg);
            decimal change    = lastTotal == 0 ? 0 :
                                Math.Round((thisTotal - lastTotal) / lastTotal * 100, 1);

            var byType = thisWeek
                .GroupBy(c => c.ActivityType)
                .ToDictionary(g => g.Key, g => g.Sum(x => x.ValueKg));

            return Ok(new CarbonSummaryVM
            {
                TotalKgThisWeek = thisTotal,
                TotalKgLastWeek = lastTotal,
                ChangePercent   = change,
                ByActivityType  = byType,
            });
        }

        // GET api/carbonlogs/{id}
        [HttpGet("{id}")]
        public async Task<IActionResult> GetOne(string id)
        {
            var c = await _db.CarbonLogs.FindAsync(id);
            if (c == null || c.Uid != Uid) return NotFound();

            return Ok(new CarbonLogVM
            {
                Id = c.Id, Uid = c.Uid, ActivityType = c.ActivityType,
                SubType = c.SubType, ValueKg = c.ValueKg,
                Note = c.Note, LogDate = c.LogDate, CreatedAt = c.CreatedAt,
            });
        }

        // POST api/carbonlogs
        [HttpPost]
        public async Task<IActionResult> Create([FromBody] CreateCarbonLogVM vm)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);

            var log = new CarbonLog
            {
                Uid          = Uid,
                ActivityType = vm.ActivityType,
                SubType      = vm.SubType,
                ValueKg      = vm.ValueKg,
                Note         = vm.Note,
                LogDate      = vm.LogDate?.Date ?? DateTime.UtcNow.Date,
            };

            _db.CarbonLogs.Add(log);
            await _db.SaveChangesAsync();
            return CreatedAtAction(nameof(GetOne), new { id = log.Id }, log.Id);
        }

        // DELETE api/carbonlogs/{id}
        [HttpDelete("{id}")]
        public async Task<IActionResult> Delete(string id)
        {
            var c = await _db.CarbonLogs.FindAsync(id);
            if (c == null || c.Uid != Uid) return NotFound();

            _db.CarbonLogs.Remove(c);
            await _db.SaveChangesAsync();
            return Ok(new { message = "Log deleted." });
        }
    }
}
