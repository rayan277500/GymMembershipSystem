# Gym Membership Management System — SQL Server edition

CPIS 358 — Assignment 3 — Group 11

## Changes from the previous version

- Database provider: Microsoft SQL Server (instead of SQLite)
- Entity Framework Core SQL Server 10.0.15
- SQL Server migration for all four application tables
- SQL Server-compatible filtered index for gym visits
- Demo-data seeder creates fictional admin/member accounts, plans, subscriptions and visits
- Existing MVC website, forms, CRUD, search, cookies and sessions are kept

## Requirement

- .NET 10 SDK
- An available Microsoft SQL Server or Azure SQL Database. For this project we use Azure SQL at `gymmembership.database.windows.net`, database `GymMembershipDB`.
- VS Code, Visual Studio, or a terminal

SQL Server is a separate database server; it does not run inside the ZIP file.

### Run on Mac (fast path)

1. Confirm the Azure SQL Database connection works in VS Code (database: `GymMembershipDB`).
2. Open Terminal in this project folder.
3. Run:

   `bash setup-mac.sh`

4. Press Enter to accept the prefilled Azure SQL server, database and username; enter your private SQL Server password when asked.

The script stores the connection string in **.NET user-secrets** (not in GitHub),
applies the initial migration, seeds the demo database and starts the website.

### Manual setup (Mac or Windows)

In the project folder:

1. Save your connection string locally. Replace the placeholders:

   `dotnet user-secrets set "ConnectionStrings:DefaultConnection" "Server=tcp:gymmembership.database.windows.net,1433;Database=GymMembershipDB;User Id=gymadminsql;Password=YOUR_PASSWORD;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30"`

2. Run:

   `dotnet restore`

3. Apply the SQL Server migration and seed the demo database:

   `dotnet run -- --seed-demo`

4. Start the site:

   `dotnet run`

The demo seeder only adds data if there are no gym members and no membership plans.

## Demo accounts (fictional)

- Admin: demo.admin@example.com / DemoGym2026!
- Member 1: demo.member1@example.com / DemoGym2026!
- Member 2: demo.member2@example.com / DemoGym2026!

Sample data includes 3 demo accounts, 3 plans, 4 subscriptions and 3 visits.

## Main features

- Sign up, login and logout
- Cookies for login and sessions
- Member/admin access and authorization
- Membership plans, members and subscriptions CRUD
- Search members, plans and subscriptions
- Check-in/check-out and gym occupancy
- ASP.NET Core MVC Razor views

## Important

- This edition **preserves custom cookie authentication** rather than replacing it
  with ASP.NET Core Identity. The video shows Identity as one example, but the
  assignment rubric focuses on forms, CRUD/search, cookies and sessions.
- The SQLite demo file and migrations are **not** used in this edition.
  Your original ZIP remains the backup.
- The current environment cannot build or connect to your SQL Server.
  You must validate the application on your own system before submission.
- If you have an Apple Silicon Mac, Microsoft's SQL Server container images are
  officially supported only on Intel/AMD x86-64 Linux hosts. Use a reachable
  compatible SQL Server elsewhere if necessary.
- Do not commit database passwords to GitHub.

## Azure SQL notes

- Connect VS Code SQL Server extension to `GymMembershipDB`, not the `master` database.
- Do not run the SQLite version of the site; open this extracted `GymMembershipSystemA3` folder.
- The `--seed-demo` command applies EF Core migrations and creates four application tables, then inserts fictional example data.
- Do not share the database password or commit it. `dotnet user-secrets` keeps it outside the project ZIP, but it is not encrypted at rest.
- Azure SQL may take some time to resume after idle auto-pause. If connection times out, try the command again.

## Run on Windows with LocalDB

1. Install .NET 10 SDK and SQL Server Express LocalDB.
2. Open the project folder in VS Code or Visual Studio.
3. Open a terminal in the folder that contains the .csproj file.
4. Run:

   dotnet restore
   dotnet run -- --seed-demo

5. Open the localhost URL shown in the terminal.

The project uses LocalDB by default on Windows.
The first run creates the database tables and adds demo data.

No Azure account or Azure password is needed for this setup.
