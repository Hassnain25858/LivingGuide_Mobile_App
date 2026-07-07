using Microsoft.EntityFrameworkCore;
using EcoLifeAPI.Models;

namespace EcoLifeAPI.Data
{
    public class AppDbContext : DbContext
    {
        public AppDbContext(DbContextOptions<AppDbContext> options) : base(options) { }

        // ── Existing Tables ──
        public DbSet<User> Users { get; set; }
        public DbSet<CarbonLog> CarbonLogs { get; set; }
        public DbSet<WasteLog> WasteLogs { get; set; }
        public DbSet<Challenge> Challenges { get; set; }
        public DbSet<UserChallenge> UserChallenges { get; set; }
        public DbSet<ForumPost> ForumPosts { get; set; }
        public DbSet<Content> Contents { get; set; }
        public DbSet<ContactMessage> ContactMessages { get; set; }
        public DbSet<Product> Products { get; set; }
        public DbSet<UserProduct> UserProducts { get; set; }

        // ── NEW ──
        public DbSet<ChallengeTask> ChallengeTasks { get; set; }
        public DbSet<UserChallengeTask> UserChallengeTasks { get; set; }

        protected override void OnModelCreating(ModelBuilder mb)
        {
            base.OnModelCreating(mb);

            // ── User ──
            mb.Entity<User>(e => {
                e.HasIndex(u => u.Email).IsUnique();
            });

            // ── CarbonLog → User ──
            mb.Entity<CarbonLog>(e => {
                e.HasOne(c => c.User)
                 .WithMany(u => u.CarbonLogs)
                 .HasForeignKey(c => c.Uid)
                 .OnDelete(DeleteBehavior.Cascade);
            });

            // ── WasteLog → User ──
            mb.Entity<WasteLog>(e => {
                e.HasOne(w => w.User)
                 .WithMany(u => u.WasteLogs)
                 .HasForeignKey(w => w.Uid)
                 .OnDelete(DeleteBehavior.Cascade);
            });

            // ── UserChallenge → User + Challenge ──
            mb.Entity<UserChallenge>(e => {
                e.HasIndex(uc => new { uc.Uid, uc.ChallengeId }).IsUnique();

                e.HasOne(uc => uc.User)
                 .WithMany(u => u.UserChallenges)
                 .HasForeignKey(uc => uc.Uid)
                 .OnDelete(DeleteBehavior.Cascade);

                e.HasOne(uc => uc.Challenge)
                 .WithMany(c => c.UserChallenges)
                 .HasForeignKey(uc => uc.ChallengeId)
                 .OnDelete(DeleteBehavior.Cascade);
            });

            // ── ChallengeTask → Challenge ──
            mb.Entity<ChallengeTask>(e => {
                e.HasOne(ct => ct.Challenge)
                 .WithMany(c => c.Tasks)
                 .HasForeignKey(ct => ct.ChallengeId)
                 .OnDelete(DeleteBehavior.Cascade);
            });

            // ── UserChallengeTask → User + ChallengeTask ──
            mb.Entity<UserChallengeTask>(e => {
                // Ek user ek task sirf ek baar complete kar sakta hai
                e.HasIndex(ut => new { ut.Uid, ut.ChallengeTaskId }).IsUnique();

                e.HasOne(ut => ut.User)
                 .WithMany(u => u.UserChallengeTasks)
                 .HasForeignKey(ut => ut.Uid)
                 .OnDelete(DeleteBehavior.Cascade);

                e.HasOne(ut => ut.ChallengeTask)
                 .WithMany(ct => ct.UserChallengeTasks)
                 .HasForeignKey(ut => ut.ChallengeTaskId)
                 .OnDelete(DeleteBehavior.Cascade);
            });

            // ── ForumPost → User ──
            mb.Entity<ForumPost>(e => {
                e.HasOne(p => p.User)
                 .WithMany(u => u.ForumPosts)
                 .HasForeignKey(p => p.Uid)
                 .OnDelete(DeleteBehavior.Cascade);
            });

            // ── Content self-reference ──
            mb.Entity<Content>(e => {
                e.HasOne(c => c.Parent)
                 .WithMany(c => c.Children)
                 .HasForeignKey(c => c.ParentId)
                 .OnDelete(DeleteBehavior.Restrict);
            });

            // ── ContactMessage → User (optional) ──
            mb.Entity<ContactMessage>(e => {
                e.HasOne(m => m.User)
                 .WithMany(u => u.ContactMessages)
                 .HasForeignKey(m => m.Uid)
                 .IsRequired(false)
                 .OnDelete(DeleteBehavior.SetNull);
            });

            // ── UserProduct → User + Product ──
            mb.Entity<UserProduct>(e => {
                e.HasIndex(up => new { up.Uid, up.ProductId }).IsUnique();

                e.HasOne(up => up.User)
                 .WithMany(u => u.UserProducts)
                 .HasForeignKey(up => up.Uid)
                 .OnDelete(DeleteBehavior.Cascade);

                e.HasOne(up => up.Product)
                 .WithMany(p => p.UserProducts)
                 .HasForeignKey(up => up.ProductId)
                 .OnDelete(DeleteBehavior.Cascade);
            });

            // ── Product decimal precision ──
            //mb.Entity<Product>(e => {
            //    e.Property(p => p.Price).HasColumnType("decimal(10,2)");
            //    e.Property(p => p.Rating).HasColumnType("decimal(3,1)");
            //});
        }
    }
}