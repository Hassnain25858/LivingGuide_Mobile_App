using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;
using System.Text.Json;
using EcoLifeAPI.Data;
using EcoLifeAPI.Models;
using EcoLifeAPI.ViewModels;

namespace EcoLifeAPI.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class ChallengesController : ControllerBase
    {
        private readonly AppDbContext _db;
        public ChallengesController(AppDbContext db) => _db = db;

        private string? Uid => User.FindFirstValue(ClaimTypes.NameIdentifier)
                            ?? User.FindFirstValue("sub");

        private static ChallengeVM ToVM(Challenge c) => new ChallengeVM
        {
            Id = c.Id,
            Title = c.Title,
            Description = c.Description,
            Emoji = c.Emoji,
            Type = c.Type,
            Category = c.Category,
            StartDate = c.StartDate,
            EndDate = c.EndDate,
            Duration = c.Duration,
            EcoPoints = c.EcoPoints,
            IsActive = c.IsActive,
            TotalParticipants = c.UserChallenges?.Count ?? 0,
            Tips = c.TipsJson != null
                ? JsonSerializer.Deserialize<List<string>>(c.TipsJson) ?? new List<string>()
                : new List<string>(),
            Tasks = c.Tasks?
                .OrderBy(t => t.OrderIndex)
                .Select(t => new ChallengeTaskVM
                {
                    Id = t.Id,
                    Title = t.Title,
                    OrderIndex = t.OrderIndex,
                }).ToList() ?? new List<ChallengeTaskVM>(),
        };

        // ══════════════ PUBLIC ══════════════

        [HttpGet]
        public async Task<IActionResult> GetAll([FromQuery] string? category)
        {
            var q = _db.Challenges
                .Include(c => c.Tasks.OrderBy(t => t.OrderIndex))
                .Include(c => c.UserChallenges)
                .Where(c => c.IsActive);

            if (!string.IsNullOrEmpty(category))
                q = q.Where(c => c.Category == category);

            var challenges = await q.OrderBy(c => c.EndDate).ToListAsync();
            return Ok(challenges.Select(c => ToVM(c)).ToList());
        }

        [HttpGet("{id}")]
        public async Task<IActionResult> GetOne(string id)
        {
            var c = await _db.Challenges
                .Include(x => x.Tasks.OrderBy(t => t.OrderIndex))
                .Include(x => x.UserChallenges)
                .FirstOrDefaultAsync(x => x.Id == id);

            if (c == null) return NotFound();
            return Ok(ToVM(c));
        }

        // ══════════════ AUTHENTICATED ══════════════

        [HttpGet("my")]
        [Authorize]
        public async Task<IActionResult> GetMyChallenges()
        {
            var userChallenges = await _db.UserChallenges
                .Where(uc => uc.Uid == Uid)
                .Include(uc => uc.Challenge)
                    .ThenInclude(c => c!.Tasks.OrderBy(t => t.OrderIndex))
                .Include(uc => uc.Challenge)
                    .ThenInclude(c => c!.UserChallenges)
                .OrderByDescending(uc => uc.JoinedAt)
                .ToListAsync();

            var list = userChallenges.Select(uc => new UserChallengeVM
            {
                Id = uc.Id,
                ProgressPct = uc.ProgressPct,
                Completed = uc.Completed,
                CompletedAt = uc.CompletedAt,
                JoinedAt = uc.JoinedAt,
                Challenge = uc.Challenge != null ? ToVM(uc.Challenge) : null,
            }).ToList();

            return Ok(list);
        }

        [HttpPost("join")]
        [Authorize]
        public async Task<IActionResult> Join([FromBody] JoinChallengeVM vm)
        {
            if (string.IsNullOrEmpty(Uid))
                return Unauthorized(new { message = "User not identified." });

            bool alreadyJoined = await _db.UserChallenges
                .AnyAsync(uc => uc.Uid == Uid && uc.ChallengeId == vm.ChallengeId);
            if (alreadyJoined)
                return Conflict(new { message = "Already joined this challenge." });

            bool exists = await _db.Challenges
                .AnyAsync(c => c.Id == vm.ChallengeId && c.IsActive);
            if (!exists)
                return NotFound(new { message = "Challenge not found or inactive." });

            _db.UserChallenges.Add(new UserChallenge
            {
                Uid = Uid!,
                ChallengeId = vm.ChallengeId,
            });
            await _db.SaveChangesAsync();
            return Ok(new { message = "Joined successfully!" });
        }

        [HttpDelete("leave/{challengeId}")]
        [Authorize]
        public async Task<IActionResult> Leave(string challengeId)
        {
            var uc = await _db.UserChallenges
                .FirstOrDefaultAsync(x => x.Uid == Uid && x.ChallengeId == challengeId);
            if (uc == null) return NotFound();

            _db.UserChallenges.Remove(uc);
            await _db.SaveChangesAsync();
            return Ok(new { message = "Left challenge." });
        }

        // ══════════════ TASK COMPLETE / UNCOMPLETE ══════════════

        [HttpPost("tasks/complete")]
        [Authorize]
        public async Task<IActionResult> CompleteTask([FromBody] CompleteTaskVM vm)
        {
            if (string.IsNullOrEmpty(Uid))
                return Unauthorized(new { message = "User not identified." });

            bool taskExists = await _db.ChallengeTasks
                .AnyAsync(t => t.Id == vm.ChallengeTaskId);
            if (!taskExists)
                return NotFound(new { message = "Task not found." });

            bool already = await _db.UserChallengeTasks
                .AnyAsync(ut => ut.Uid == Uid && ut.ChallengeTaskId == vm.ChallengeTaskId);
            if (already)
                return Conflict(new { message = "Task already completed." });

            _db.UserChallengeTasks.Add(new UserChallengeTask
            {
                Uid = Uid!,
                ChallengeTaskId = vm.ChallengeTaskId,
                IsCompleted = true,
                CompletedAt = DateTime.UtcNow,
            });

            // ✅ Pehle save karo task, phir progress update karo
            await _db.SaveChangesAsync();
            var wasCompleted = await _autoUpdateProgress(vm.ChallengeTaskId);
            await _db.SaveChangesAsync();

            return Ok(new
            {
                message = "Task completed!",
                challengeDone = wasCompleted
            });
        }

        [HttpDelete("tasks/uncomplete/{challengeTaskId}")]
        [Authorize]
        public async Task<IActionResult> UncompleteTask(string challengeTaskId)
        {
            var ut = await _db.UserChallengeTasks
                .FirstOrDefaultAsync(x => x.Uid == Uid && x.ChallengeTaskId == challengeTaskId);
            if (ut == null) return NotFound();

            _db.UserChallengeTasks.Remove(ut);
            await _db.SaveChangesAsync();

            await _autoUpdateProgress(challengeTaskId);
            await _db.SaveChangesAsync();

            return Ok(new { message = "Task uncompleted." });
        }

        [HttpGet("{challengeId}/tasks/my")]
        [Authorize]
        public async Task<IActionResult> GetMyTaskProgress(string challengeId)
        {
            var tasks = await _db.ChallengeTasks
                .Where(t => t.ChallengeId == challengeId)
                .OrderBy(t => t.OrderIndex)
                .ToListAsync();

            var completedIds = await _db.UserChallengeTasks
                .Where(ut => ut.Uid == Uid && ut.IsCompleted)
                .Select(ut => ut.ChallengeTaskId)
                .ToListAsync();

            var result = tasks.Select(t => new ChallengeTaskWithProgressVM
            {
                Id = t.Id,
                Title = t.Title,
                OrderIndex = t.OrderIndex,
                IsCompleted = completedIds.Contains(t.Id),
            }).ToList();

            return Ok(result);
        }

        // ══════════════ ADMIN ══════════════

        [HttpPost]
        [Authorize]
        public async Task<IActionResult> Create([FromBody] CreateChallengeVM vm)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);

            var c = new Challenge
            {
                Title = vm.Title,
                Description = vm.Description,
                Emoji = vm.Emoji,
                Type = vm.Type,
                Category = vm.Category,
                StartDate = vm.StartDate,
                EndDate = vm.EndDate,
                Duration = vm.Duration,
                EcoPoints = vm.EcoPoints,
                TipsJson = vm.Tips != null
                    ? JsonSerializer.Serialize(vm.Tips)
                    : null,
            };

            _db.Challenges.Add(c);
            await _db.SaveChangesAsync();

            if (vm.Tasks != null && vm.Tasks.Any())
            {
                var tasks = vm.Tasks.Select((t, i) => new ChallengeTask
                {
                    ChallengeId = c.Id,
                    Title = t,
                    OrderIndex = i + 1,
                }).ToList();

                _db.ChallengeTasks.AddRange(tasks);
                await _db.SaveChangesAsync();
            }

            return CreatedAtAction(nameof(GetOne), new { id = c.Id }, new { id = c.Id });
        }

        [HttpDelete("{id}")]
        [Authorize]
        public async Task<IActionResult> Delete(string id)
        {
            var c = await _db.Challenges.FindAsync(id);
            if (c == null) return NotFound();
            _db.Challenges.Remove(c);
            await _db.SaveChangesAsync();
            return Ok(new { message = "Challenge deleted." });
        }

        // ══════════════ PRIVATE HELPER ══════════════

        // ✅ Returns true if challenge just completed (for eco score update)
        private async Task<bool> _autoUpdateProgress(string challengeTaskId)
        {
            var task = await _db.ChallengeTasks
                .FirstOrDefaultAsync(t => t.Id == challengeTaskId);
            if (task == null) return false;

            var uc = await _db.UserChallenges
                .FirstOrDefaultAsync(x => x.Uid == Uid && x.ChallengeId == task.ChallengeId);
            if (uc == null) return false;

            int total = await _db.ChallengeTasks
                .CountAsync(t => t.ChallengeId == task.ChallengeId);

            var challengeTaskIds = await _db.ChallengeTasks
                .Where(t => t.ChallengeId == task.ChallengeId)
                .Select(t => t.Id)
                .ToListAsync();

            int done = await _db.UserChallengeTasks
                .CountAsync(ut => ut.Uid == Uid
                    && challengeTaskIds.Contains(ut.ChallengeTaskId)
                    && ut.IsCompleted);

            uc.ProgressPct = total > 0 ? (done * 100 / total) : 0;
            uc.UpdatedAt = DateTime.UtcNow;

            bool justCompleted = false;

            // ✅ 100% hone par completed = true aur completedAt set karo
            if (uc.ProgressPct >= 100 && !uc.Completed)
            {
                uc.Completed = true;
                uc.CompletedAt = DateTime.UtcNow;
                justCompleted = true;

                // ✅ User ka EcoScore update karo
                await _updateUserEcoScore(task.ChallengeId);
            }
            else if (uc.ProgressPct < 100 && uc.Completed)
            {
                // Task uncomplete kiya — reset completed
                uc.Completed = false;
                uc.CompletedAt = null;
            }

            return justCompleted;
        }

        // ✅ User ka EcoScore DB mein update karo
        private async Task _updateUserEcoScore(string challengeId)
        {
            var challenge = await _db.Challenges.FindAsync(challengeId);
            if (challenge == null || challenge.EcoPoints <= 0) return;

            var user = await _db.Users.FindAsync(Uid);
            if (user == null) return;

            user.EcoScore += challenge.EcoPoints;
            user.UpdatedAt = DateTime.UtcNow;

            // Note: SaveChangesAsync caller mein hoga
        }
    }
}