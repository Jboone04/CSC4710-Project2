import { timingSafeEqual } from "node:crypto";
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import express from "express";
import { dashboardPool, databaseConfig, DEMO_DATABASE } from "./dashboard-db.js";
import { setDemoScenario } from "./dashboard-demo.js";

const reportSource = readFileSync(new URL("../sql.txt", import.meta.url), "utf8");
const reports = new Map(
  Array.from(reportSource.matchAll(/^-- (\d+)\. (.+)\r?\n([\s\S]*?)(?=^-- \d+\. |(?![\s\S]))/gm),
    ([, id, title, sql]) => [id, { id, title, sql: sql.trim() }]),
);

if (reports.size !== 10) throw new Error("Expected ten numbered dashboard queries in sql.txt.");

const demoEnabled = process.env.DASHBOARD_DEMO === "1" && databaseConfig.database === DEMO_DATABASE;
const password = process.env.DASHBOARD_PASSWORD;
const dashboardFiles = fileURLToPath(new URL("../public/dashboard", import.meta.url));

function authorize(request, response, next) {
  if (demoEnabled) {
    const localAddress = ["127.0.0.1", "::1", "::ffff:127.0.0.1"].includes(request.socket.remoteAddress);
    const localHostname = ["localhost", "127.0.0.1", "[::1]", "::1"].includes(request.hostname);
    if (!localAddress || !localHostname) return response.sendStatus(403);
    return next();
  }

  if (!password) {
    return response.status(503).send("Set DASHBOARD_PASSWORD in .env and restart the server.");
  }
  const authorization = request.get("Authorization") || "";
  const supplied = authorization.startsWith("Basic ")
    ? Buffer.from(authorization.slice(6), "base64")
    : Buffer.alloc(0);
  const expected = Buffer.from(`anna:${password}`);
  if (supplied.length === expected.length && timingSafeEqual(supplied, expected)) return next();
  response.set("WWW-Authenticate", 'Basic realm="Flooring dashboard", charset="UTF-8"');
  return response.status(401).send("Anna sign-in is required.");
}

function monthRange(month) {
  if (typeof month !== "string" || !/^\d{4}-(0[1-9]|1[0-2])$/.test(month)) return null;
  const [year, number] = month.split("-").map(Number);
  if (year < 1000 || year > 9998) return null;
  const endYear = number === 12 ? year + 1 : year;
  const endMonth = number === 12 ? 1 : number + 1;
  return [`${month}-01`, `${endYear}-${String(endMonth).padStart(2, "0")}-01`];
}

export function createDashboardRouter() {
  const router = express.Router();

  router.use(authorize);
  router.use((_request, response, next) => {
    response.set("Cache-Control", "no-store");
    next();
  });

  router.get("/api/reports", (_request, response) => {
    response.json({
      reports: Array.from(reports.values(), ({ id, title }) => ({ id, title })),
      demoEnabled,
      demoMonth: demoEnabled ? "2026-03" : undefined,
    });
  });

  router.get("/api/reports/:id", async (request, response) => {
    const report = reports.get(request.params.id);
    if (!report) return response.status(404).json({ error: "Report not found." });
    const parameters = report.id === "3" ? monthRange(request.query.month) : [];
    if (!parameters) return response.status(400).json({ error: "Choose a month and year." });
    const [rows] = await dashboardPool.execute(report.sql, parameters);
    return response.json({ rows, sql: report.sql, parameters });
  });

  if (demoEnabled) {
    router.get("/api/demo", async (_request, response) => {
      const [[state]] = await dashboardPool.query("SELECT scenario FROM DashboardDemoState WHERE id = 1");
      response.json(state);
    });

    router.post("/api/demo", express.json(), async (request, response) => {
      if (!request.is("application/json")) return response.sendStatus(415);
      const scenario = request.body?.scenario;
      if (scenario !== "before" && scenario !== "after") {
        return response.status(400).json({ error: "Choose the before or after demo data." });
      }
      await setDemoScenario(dashboardPool, scenario);
      return response.json({ scenario });
    });
  }

  router.use(express.static(dashboardFiles));

  router.use((error, _request, response, next) => {
    if (response.headersSent) return next(error);
    if (error.status === 400) return response.status(400).json({ error: "Invalid request." });
    console.error("Dashboard:", error.message);
    return response.status(500).json({
      error: "Could not run the dashboard. Check MySQL, the .env settings, and the dashboard database setup.",
    });
  });

  return router;
}
