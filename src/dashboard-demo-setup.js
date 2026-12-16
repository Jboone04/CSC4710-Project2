import { readFile } from "node:fs/promises";
import mysql from "mysql2/promise";
import { databaseConfig, DEMO_DATABASE } from "./dashboard-db.js";

if (process.env.DB_NAME !== DEMO_DATABASE || process.env.DASHBOARD_DEMO !== "1") {
  console.error("Set DB_NAME=FlooringBusinessDemo and DASHBOARD_DEMO=1 in .env before running demo:setup.");
  process.exit(1);
}

const readDatabaseFile = (name) =>
  readFile(new URL(`../database/${name}`, import.meta.url), "utf8");

const connection = await mysql.createConnection({
  ...databaseConfig,
  database: undefined,
  multipleStatements: true,
});

try {
  const schema = await readDatabaseFile("flooring_business.sql");
  const tables = schema.replace(/^\s*CREATE DATABASE FlooringBusinessDB;\s*USE FlooringBusinessDB;\s*/i, "");
  if (tables === schema) throw new Error("The schema header changed. Check database/flooring_business.sql.");
  await connection.query("CREATE DATABASE FlooringBusinessDemo");
  try {
    await connection.changeUser({ database: DEMO_DATABASE });
    await connection.query(tables);
    await connection.query(await readDatabaseFile("dashboard-migration.sql"));
    await connection.query(await readDatabaseFile("dashboard-demo.sql"));
  } catch (error) {
    console.error("Demo setup stopped after creating the database. Check the error before recreating the demo database.");
    throw error;
  }
  console.log("Demo database created. Run npm start and open /dashboard/.");
} finally {
  await connection.end();
}
