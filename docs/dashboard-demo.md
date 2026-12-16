# Part 3 dashboard and recording guide

## Run the demo

1. Start your local MySQL 8 server. In Git Bash, run `npm ci` from the project folder.
2. Copy `.env.example` to `.env` if you don't already have one. Keep a copy of your existing settings if you use them for Part 2. Set `DB_USER` and `DB_PASSWORD` to your local MySQL credentials, `DB_NAME=FlooringBusinessDemo`, and `DASHBOARD_DEMO=1`. Check `DB_HOST` and `DB_PORT` if your MySQL server uses something other than `127.0.0.1:3306`.
3. Run `npm run demo:setup` once, then `npm start`. Setup creates and populates the separate `FlooringBusinessDemo` database. It requires a MySQL account that can create the database and tables. If that demo database already exists from a successful setup, skip the setup command.
4. Open [Anna's dashboard](http://localhost:3000/dashboard/) on the same computer. Change the link's port if you changed `PORT` in `.env`.

## Record the ten queries

For each report, pick it from the list and click **Reset to before** to run it with the original fixtures. Explain the result, then click **Apply demo changes**. The website changes the MySQL records and runs the selected report again. Explain the difference. Use **View SQL** to show the numbered statement when needed. For report 3, use **March 2026**, the demo default.

| Report | Before | Expected change |
| --- | --- | --- |
| 1. Best Customers | Alice paid $2,500, Grace $1,000, and Hank $500 | Bob's $950 remaining payment closes his $1,050 bill. Bob enters the ranking between Alice and Grace. |
| 2. Window Shoppers | Dan has three requests without an accepted quote | Cara submits her third request and joins Dan. |
| 3. This Month's Flooring Sales | Four quotes accepted in March 2026 | Alice's kitchen quote was issued March 9 and accepted March 10, so it adds a fifth row. |
| 4. Registered but Inactive Clients | Erin and Finn have zero requests | Finn submits his first request. Erin remains. |
| 5. Largest Flooring Project | Alice's 500 sq. ft. order is largest | Bob's recorded area increases from 300 to 500 sq. ft. Both tied orders appear. |
| 6. Most Popular Flooring Materials | Oak 840 sq. ft., vinyl 300, porcelain 0 | Vinyl rises to 500 sq. ft. and the completed kitchen adds 200 sq. ft. of porcelain. |
| 7. Material Cost Analysis | Alice's oak is 620 vs. 550 estimated | Bob's vinyl rises to 550 vs. 330 estimated. The 220 extra units at $3.00 add $660. |
| 8. Overdue Bills | Bob owes $950 and $600 on two separate bills | The $950 balance is paid. The $600 bill remains. |
| 9. Problem Customers | Bob and Hank each have two overdue bills | Bob settles one on day 10, within seven days after it became overdue. Hank remains because both of his bills were settled after day 14. |
| 10. Excellent Customers | Alice and Grace settled all their bills within 24 hours | Alice receives an unpaid kitchen bill and no longer qualifies. Grace remains. |

The demo controls edit synthetic fixtures through the website and are only available locally. The acceptance and billing actions in the regular customer workflow belong to Part 2. If the grading instructions require those particular screens for the recording, use the same changes through your team's Part 2 UI once it is connected.

## Connect to the team's database

For a fresh database, run `database/flooring_business.sql` in MySQL Workbench. For an existing database that already has the team tables, keep the existing data. In either case, select the database as the active schema and run `database/dashboard-migration.sql` once.

Use `DB_NAME=FlooringBusinessDB`, `DASHBOARD_DEMO=0`, and set `DASHBOARD_PASSWORD` in your local `.env`. Restart the server and sign in to `/dashboard/` as `anna` with that password. Use HTTPS if the app is deployed. If the Part 2 server does not already include the dashboard router, mount `createDashboardRouter()` at `/dashboard` before any catch-all route.

When Part 2 creates an order upon quote acceptance, write the actual acceptance timestamp to `FlooringOrder.accepted_at` and the agreed schedule to `scheduled_installation_date` in the same transaction. Fill existing acceptance timestamps only when the actual dates are known. Report 3 uses the order's scheduled date when available, or the quote's proposed date if no separate date is recorded.

## Query conventions

- The dashboard executes the statements in the root `sql.txt`. In report 3, the two `?` parameters are the first days of the selected and following months. To run that query directly in Workbench, replace the two placeholders with quoted dates such as `'2026-03-01'` and `'2026-04-01'`.
- Reports calculate the outstanding balance from the newest bill version and all payments against that bill, including payments toward older revisions. A bill becomes overdue strictly more than seven days after its original `bill_date`. The problem customer report excludes clients who settled an overdue bill within the following seven days. A client qualifies as excellent only if every bill has a full payment timestamp within 24 hours.
- Installed square footage uses completed order areas with recorded material use. It counts an area once per product and assumes each product associated with an area covers that area. Split coverage needs separate areas or more detail in the schema. The cost report compares total estimated and actual quantity per order and product, and prices the excess units at the weighted actual unit cost, falling back to the estimated unit price where needed.
