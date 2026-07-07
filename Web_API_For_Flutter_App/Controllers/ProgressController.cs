using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;
using EcoLifeAPI.Data;

namespace EcoLifeAPI.Controllers
{
    // ══════════════ VIEW MODELS ══════════════

    public class ProgressDashboardVM
    {
        public EcoScoreVM EcoScore { get; set; } = new();
        public List<ChartPointVM> ChartData { get; set; } = new();
        public MetricsVM Metrics { get; set; } = new();
        public List<AchievementVM> Achievements { get; set; } = new();
    }

    public class EcoScoreVM
    {
        public int Score { get; set; }
        public double ScoreProgress { get; set; }   // 0.0 – 1.0
        public string ScoreDelta { get; set; } = "";
    }

    public class ChartPointVM
    {
        public string Label { get; set; } = "";
        public double Value { get; set; }           // 0.0 – 1.0 normalised
        public decimal RawKg { get; set; }          // actual carbon kg
    }

    public class MetricsVM
    {
        public decimal CarbonSavedKg { get; set; }
        public string CarbonDelta { get; set; } = "";
        public double CarbonProgress { get; set; }

        public decimal WasteDivertedKg { get; set; }
        public string WasteDelta { get; set; } = "";
        public double WasteProgress { get; set; }

        public decimal WaterSavedL { get; set; }
        public string WaterDelta { get; set; } = "";
        public double WaterProgress { get; set; }

        public decimal EnergyCutKwh { get; set; }
        public string EnergyDelta { get; set; } = "";
        public double EnergyProgress { get; set; }
    }

    public class AchievementVM
    {
        public string Emoji { get; set; } = "";
        public string Title { get; set; } = "";
        public string Desc { get; set; } = "";   // short
        public string FullDesc { get; set; } = "";
        public bool Unlocked { get; set; }
        public int Points { get; set; }
        public DateTime? UnlockedAt { get; set; }
    }

    // ══════════════ CONTROLLER ══════════════

    [ApiController]
    [Route("api/[controller]")]
    [Authorize]
    public class ProgressController : ControllerBase
    {
        private readonly AppDbContext _db;
        public ProgressController(AppDbContext db) => _db = db;

        private string? Uid => User.FindFirstValue(ClaimTypes.NameIdentifier)
                             ?? User.FindFirstValue("sub")
                             ?? User.FindFirstValue("uid");

        // GET api/progress?period=Week|Month|Year
        [HttpGet]
        public async Task<IActionResult> GetDashboard([FromQuery] string period = "Week")
        {
            if (string.IsNullOrEmpty(Uid))
                return Unauthorized(new { message = "User not identified." });

            var now = DateTime.UtcNow.Date;

            // ── Date ranges per period ──
            DateTime currentStart, previousStart, previousEnd;
            switch (period.ToLower())
            {
                case "month":
                    currentStart = now.AddDays(-29);
                    previousStart = now.AddDays(-59);
                    previousEnd = now.AddDays(-30);
                    break;
                case "year":
                    currentStart = now.AddDays(-364);
                    previousStart = now.AddDays(-729);
                    previousEnd = now.AddDays(-365);
                    break;
                default: // week
                    currentStart = now.AddDays(-6);
                    previousStart = now.AddDays(-13);
                    previousEnd = now.AddDays(-7);
                    break;
            }

            // ── Sequential DB fetches (EF Core ek DbContext mein parallel queries support nahi karta) ──
            var user = await _db.Users.FindAsync(Uid);
            if (user == null) return NotFound(new { message = "User not found." });

            var carbonCurrent = await _db.CarbonLogs
                .Where(c => c.Uid == Uid && c.LogDate >= currentStart && c.LogDate <= now)
                .ToListAsync();

            var carbonPrevTotal = await _db.CarbonLogs
                .Where(c => c.Uid == Uid && c.LogDate >= previousStart && c.LogDate <= previousEnd)
                .SumAsync(c => c.ValueKg);

            var wasteCurrent = await _db.WasteLogs
                .Where(w => w.Uid == Uid && w.LogDate >= currentStart && w.LogDate <= now)
                .ToListAsync();

            var wastePrevTotal = await _db.WasteLogs
                .Where(w => w.Uid == Uid && w.LogDate >= previousStart && w.LogDate <= previousEnd)
                .SumAsync(w => w.QuantityKg);

            var userChallenges = await _db.UserChallenges
                .Where(uc => uc.Uid == Uid)
                .Include(uc => uc.Challenge)
                .OrderByDescending(uc => uc.JoinedAt)
                .ToListAsync();

            // ══════════════ ECO SCORE ══════════════
            int score = Math.Min(user.EcoScore, 100);
            double scoreP = Math.Min(score / 100.0, 1.0);

            // delta: compare with score 30 days ago (approximate from challenges completed)
            int completedCount = userChallenges.Count(uc => uc.Completed);
            string scoreDelta = period.ToLower() switch
            {
                "month" => $"↑ {Math.Max(completedCount * 5, 0)} pts this month",
                "year" => $"↑ {Math.Max(completedCount * 10, 0)} pts this year",
                _ => $"↑ {Math.Max(completedCount * 2, 0)} pts this week",
            };

            // ══════════════ CHART DATA ══════════════
            var chartPoints = BuildChartData(period, carbonCurrent, currentStart, now);

            // ══════════════ METRICS ══════════════

            // Carbon
            decimal carbonTotal = carbonCurrent.Sum(c => c.ValueKg);
            decimal carbonChange = carbonPrevTotal == 0 ? 0
                : Math.Round((carbonPrevTotal - carbonTotal) / carbonPrevTotal * 100, 1);
            string carbonDelta = carbonChange >= 0
                ? $"{carbonChange}% better than last {period.ToLower()}"
                : $"{Math.Abs(carbonChange)}% worse than last {period.ToLower()}";
            double carbonProgress = carbonPrevTotal == 0 ? 0.5
                : Math.Min((double)(carbonTotal / (carbonPrevTotal == 0 ? 1 : carbonPrevTotal)), 1.0);

            // Waste
            decimal wasteTotal = wasteCurrent.Sum(w => w.QuantityKg);
            decimal recycled = wasteCurrent.Where(w => w.WasteType == "recycled").Sum(w => w.QuantityKg);
            double recyclePct = wasteTotal == 0 ? 0 : Math.Round((double)(recycled / wasteTotal) * 100, 0);
            string wasteDelta = $"{recyclePct}% recycled";
            double wasteProgress = wasteTotal == 0 ? 0 : Math.Min((double)(recycled / wasteTotal), 1.0);

            // Water — from carbon logs where activityType == "water"
            decimal waterTotal = carbonCurrent
                .Where(c => c.ActivityType?.ToLower() == "water")
                .Sum(c => c.ValueKg) * 1000; // kg → L approximation
            decimal waterPrev = (carbonPrevTotal == 0 ? 0 :
                await _db.CarbonLogs
                    .Where(c => c.Uid == Uid
                        && c.ActivityType != null
                        && c.ActivityType.ToLower() == "water"
                        && c.LogDate >= previousStart && c.LogDate <= previousEnd)
                    .SumAsync(c => c.ValueKg)) * 1000;
            string waterDelta = waterPrev == 0 ? "vs last period"
                : waterTotal < waterPrev ? $"{Math.Round((waterPrev - waterTotal) / waterPrev * 100, 0)}% less" : "vs last period";
            double waterProgress = waterPrev == 0 ? 0.5
                : Math.Min((double)(waterTotal / (waterPrev == 0 ? 1 : waterPrev)), 1.0);

            // Energy — from carbon logs where activityType == "energy"
            decimal energyTotal = carbonCurrent
                .Where(c => c.ActivityType?.ToLower() == "energy")
                .Sum(c => c.ValueKg) * 10; // rough kWh approximation
            decimal energyPrev =
                (await _db.CarbonLogs
                    .Where(c => c.Uid == Uid
                        && c.ActivityType != null
                        && c.ActivityType.ToLower() == "energy"
                        && c.LogDate >= previousStart && c.LogDate <= previousEnd)
                    .SumAsync(c => c.ValueKg)) * 10;
            string energyDelta = energyPrev == 0 ? "vs last period"
                : energyTotal < energyPrev ? "below average" : "above average";
            double energyProgress = energyPrev == 0 ? 0.5
                : Math.Min(1.0 - (double)(energyTotal / (energyPrev == 0 ? 1 : energyPrev)), 1.0);

            var metrics = new MetricsVM
            {
                CarbonSavedKg = Math.Max(carbonPrevTotal - carbonTotal, 0),
                CarbonDelta = carbonDelta,
                CarbonProgress = Math.Max(carbonProgress, 0.05),

                WasteDivertedKg = wasteTotal,
                WasteDelta = wasteDelta,
                WasteProgress = Math.Max(wasteProgress, 0.05),

                WaterSavedL = Math.Max(waterPrev - waterTotal, 0),
                WaterDelta = waterDelta,
                WaterProgress = Math.Clamp(waterProgress, 0.05, 1.0),

                EnergyCutKwh = Math.Max(energyPrev - energyTotal, 0),
                EnergyDelta = energyDelta,
                EnergyProgress = Math.Clamp(energyProgress, 0.05, 1.0),
            };

            // ══════════════ ACHIEVEMENTS (from completed challenges) ══════════════
            var achievements = userChallenges.Select(uc => new AchievementVM
            {
                Emoji = uc.Challenge?.Emoji ?? "🏆",
                Title = uc.Challenge?.Title ?? "Challenge",
                Desc = uc.Challenge?.Description?.Length > 40
                    ? uc.Challenge.Description[..40] + "…"
                    : uc.Challenge?.Description ?? "",
                FullDesc = uc.Challenge?.Description ?? "",
                Unlocked = uc.Completed,
                Points = uc.Challenge?.EcoPoints ?? 0,
                UnlockedAt = uc.CompletedAt,
            }).ToList();

            // ══════════════ RESPONSE ══════════════
            return Ok(new ProgressDashboardVM
            {
                EcoScore = new EcoScoreVM
                {
                    Score = score,
                    ScoreProgress = scoreP,
                    ScoreDelta = scoreDelta,
                },
                ChartData = chartPoints,
                Metrics = metrics,
                Achievements = achievements,
            });
        }

        // ══════════════ CHART BUILDER ══════════════
        private static List<ChartPointVM> BuildChartData(
            string period,
            List<EcoLifeAPI.Models.CarbonLog> logs,
            DateTime start,
            DateTime end)
        {
            var points = new List<ChartPointVM>();

            if (period.ToLower() == "week")
            {
                // Daily — Mon to Sun
                for (var d = start; d <= end; d = d.AddDays(1))
                {
                    var dayKg = logs.Where(c => c.LogDate.Date == d.Date).Sum(c => c.ValueKg);
                    points.Add(new ChartPointVM
                    {
                        Label = d.ToString("ddd"),
                        RawKg = dayKg,
                    });
                }
            }
            else if (period.ToLower() == "month")
            {
                // Weekly buckets W1–W4 (or however many weeks)
                int week = 1;
                for (var d = start; d <= end; d = d.AddDays(7))
                {
                    var weekEnd = d.AddDays(6) > end ? end : d.AddDays(6);
                    var weekKg = logs.Where(c => c.LogDate.Date >= d.Date
                                              && c.LogDate.Date <= weekEnd.Date)
                                      .Sum(c => c.ValueKg);
                    points.Add(new ChartPointVM
                    {
                        Label = $"W{week++}",
                        RawKg = weekKg,
                    });
                }
            }
            else // year
            {
                // Monthly — Jan–Dec
                for (var d = start; d <= end; d = d.AddMonths(1))
                {
                    var monthEnd = new DateTime(d.Year, d.Month,
                        DateTime.DaysInMonth(d.Year, d.Month));
                    if (monthEnd > end) monthEnd = end;

                    var monthKg = logs.Where(c => c.LogDate.Date >= d.Date
                                               && c.LogDate.Date <= monthEnd.Date)
                                      .Sum(c => c.ValueKg);
                    points.Add(new ChartPointVM
                    {
                        Label = d.ToString("MMM"),
                        RawKg = monthKg,
                    });
                }
            }

            // Normalise values to 0.0–1.0 for chart bars
            decimal maxKg = points.Any() ? points.Max(p => p.RawKg) : 1;
            if (maxKg == 0) maxKg = 1;
            foreach (var p in points)
                p.Value = Math.Round((double)(p.RawKg / maxKg), 2);

            return points;
        }
    }
}