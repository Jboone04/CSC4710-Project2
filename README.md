# CSC4710-Project2
Project 2 of CSC 4710 Of Course

## Current status

The Express backend provides GET /api/health and the Part 3 dashboard with ten MySQL reports.

## Requirements

- Node.js 24.x and npm
- Git
- MySQL 8 for the database and reports

## Setup
Open Git Bash and Clone the repository:

```bash
git clone https://github.com/Jboone04/CSC4710-Project2.git
cd CSC4710-Project2
```

Then run these in Git Bash:

```bash
npm ci
cp .env.example .env
npm start
```

Open [the health endpoint](http://localhost:3000/api/health).

Expected response:

```json
{"status":"ok"}
```

The server uses PORT from .env. The example configuration uses 3000.
Stop the server with Ctrl+C.

For automatic restarts while editing backend files:

```bash
npm run dev
```

## Database

The team schema is in `database/flooring_business.sql`. The dashboard also uses
`database/dashboard-migration.sql`. The ten numbered statements are in `sql.txt`.

The [dashboard setup and recording guide](docs/dashboard-demo.md) covers the local
demo, the expected before and after results, and setup against the team database.
Local credentials belong in `.env`, which Git ignores.

## Team contributions

Member contributions and approximate hours worked together
will be recorded as development progresses.
