using GymMembershipSystemA3.Models;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;

namespace GymMembershipSystemA3.Data
{
    public static class DemoDataSeeder
    {
        public static async Task SeedAsync(
            ApplicationDbContext context,
            IPasswordHasher<GymMember> passwordHasher)
        {
            if (await context.GymMembers.AnyAsync() ||
                await context.MembershipPlans.AnyAsync())
            {
                return;
            }

            var admin = NewMember("Demo Admin", "0590000000", "demo.admin@example.com", "Admin");
            var member1 = NewMember("Ahmed Alharbi", "0590000011", "demo.member1@example.com", "Member");
            var member2 = NewMember("Khalid Alqahtani", "0590000022", "demo.member2@example.com", "Member");

            admin.PasswordHash = passwordHasher.HashPassword(admin, "DemoGym2026!");
            member1.PasswordHash = passwordHasher.HashPassword(member1, "DemoGym2026!");
            member2.PasswordHash = passwordHasher.HashPassword(member2, "DemoGym2026!");

            var monthly = new MembershipPlan { Name = "Monthly", DurationMonths = 1, Price = 150m };
            var quarterly = new MembershipPlan { Name = "Quarterly", DurationMonths = 3, Price = 400m };
            var yearly = new MembershipPlan { Name = "Yearly", DurationMonths = 12, Price = 1400m };

            context.GymMembers.AddRange(admin, member1, member2);
            context.MembershipPlans.AddRange(monthly, quarterly, yearly);

            context.GymSubscriptions.AddRange(
                new GymSubscription
                {
                    GymMember = member1,
                    MembershipPlan = monthly,
                    RequestedAt = Utc(2026, 11, 20, 12),
                    StartDate = Utc(2026, 11, 20),
                    EndDate = Utc(2026, 12, 20),
                    Status = "Active"
                },
                new GymSubscription
                {
                    GymMember = member1,
                    MembershipPlan = yearly,
                    RequestedAt = Utc(2026, 11, 25, 14),
                    Status = "Pending"
                },
                new GymSubscription
                {
                    GymMember = member2,
                    MembershipPlan = quarterly,
                    RequestedAt = Utc(2026, 11, 20, 15),
                    StartDate = Utc(2026, 11, 20),
                    EndDate = Utc(2027, 2, 20),
                    Status = "Active"
                },
                new GymSubscription
                {
                    GymMember = member2,
                    MembershipPlan = quarterly,
                    RequestedAt = Utc(2026, 11, 25, 16),
                    StartDate = Utc(2027, 2, 20),
                    EndDate = Utc(2027, 5, 20),
                    Status = "Renewed"
                });

            context.GymVisits.AddRange(
                new GymVisit
                {
                    GymMember = member1,
                    CheckInAt = Utc(2026, 11, 24, 17),
                    CheckOutAt = Utc(2026, 11, 24, 18, 30)
                },
                new GymVisit
                {
                    GymMember = member2,
                    CheckInAt = Utc(2026, 11, 25, 19),
                    CheckOutAt = Utc(2026, 11, 25, 20, 15)
                },
                new GymVisit
                {
                    GymMember = member2,
                    CheckInAt = Utc(2026, 11, 25, 23, 8)
                });

            await context.SaveChangesAsync();
        }

        private static GymMember NewMember(string name, string phone, string email, string role)
        {
            return new GymMember
            {
                FullName = name,
                PhoneNumber = phone,
                Email = email,
                Role = role,
                CreatedAt = Utc(2026, 11, 25)
            };
        }

        private static DateTime Utc(int year, int month, int day, int hour = 0, int minute = 0)
        {
            return new DateTime(year, month, day, hour, minute, 0, DateTimeKind.Utc);
        }
    }
}
