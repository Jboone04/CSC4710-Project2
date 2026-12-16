// JavaScript's Backend running with Node.js

import express from "express"; //  Load the installed Express package

import { createDashboardRouter } from "./dashboard.js";

const app = express(); // express() creates our web application
const port = Number(process.env.PORT); // Convert the port setting from text to a number

app.get("/api/health", (request, response) => { // Define what happens when a browser requests this path
  response.json({ status: "ok" }); // Send a JSON response to the browser
});

app.use("/dashboard", createDashboardRouter());

app.listen(port, () => { // Start listening for requests
  console.log("Server running at http://localhost:" + port); 
});
