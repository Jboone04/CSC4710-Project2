import mysql from "mysql2/promise";

export const DEMO_DATABASE = "FlooringBusinessDemo";

export const databaseConfig = {
  host: process.env.DB_HOST || "127.0.0.1",
  port: Number(process.env.DB_PORT || 3306),
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME || "FlooringBusinessDB",
  dateStrings: true,
  connectTimeout: 5000,
};

export const dashboardPool = mysql.createPool({
  ...databaseConfig,
  connectionLimit: 5,
});
