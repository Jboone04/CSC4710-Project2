# CSC4710-Project2
Project 2 of CSC 4710 Of Course

## Current status

The starter Express backend provides GET /api/health.
The database and application features are in their beginning stages

## Requirements

- Node.js 24.x and npm
- Git
- MySQL for the database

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

MySQL will be used as usual. The database/schema.sql and
database/seed.sql files are just placeholders for now.

Local database settings belong in .env.
The shared .env.example contains configuration placeholders.

## Team contributions

Member contributions and approximate hours worked together
will be recorded as development progresses.
