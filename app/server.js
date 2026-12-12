const fs = require("fs");
const http = require("http");
const { Pool } = require("pg");

const PORT = Number(process.env.PORT || 3000);
const CA_PATH = process.env.DB_CA_PATH || "/app/certs/global-bundle.pem";

// DB host, port and name come from env vars, username and password from the ECS secret
const pool = new Pool({
  host: process.env.DB_HOST,
  port: Number(process.env.DB_PORT || 5432),
  database: process.env.DB_NAME,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  ssl: { ca: fs.readFileSync(CA_PATH, "utf8"), rejectUnauthorized: true },
  max: 5,
  connectionTimeoutMillis: 5000,
});

async function initDb(attempt = 1) {
  try {
    await pool.query(
      "CREATE TABLE IF NOT EXISTS visits (id SERIAL PRIMARY KEY, visited_at TIMESTAMPTZ NOT NULL DEFAULT now())"
    );
    console.log("Database ready");
  } catch (err) {
    console.error(`Database init failed (attempt ${attempt}): ${err.message}`);
    if (attempt >= 10) process.exit(1);
    setTimeout(() => initDb(attempt + 1), 5000);
  }
}

function send(res, status, body) {
  res.writeHead(status, { "Content-Type": "application/json" });
  res.end(JSON.stringify(body));
}

const server = http.createServer(async (req, res) => {
  const path = new URL(req.url, "http://localhost").pathname;

  // Health check for the ALB target group, no DB call
  if (req.method === "GET" && path === "/health") {
    return send(res, 200, { status: "ok" });
  }

  if (req.method === "GET" && path === "/") {
    try {
      await pool.query("INSERT INTO visits DEFAULT VALUES");
      const { rows } = await pool.query("SELECT count(*)::int AS visits FROM visits");
      return send(res, 200, { message: "Hello from ECS Fargate", visits: rows[0].visits });
    } catch (err) {
      console.error(`Query failed: ${err.message}`);
      return send(res, 500, { error: "database error" });
    }
  }

  send(res, 404, { error: "not found" });
});

server.listen(PORT, () => {
  console.log(`Listening on port ${PORT}`);
  initDb();
});

// ECS sends SIGTERM before it stops a task
process.on("SIGTERM", () => {
  server.close(() => pool.end().then(() => process.exit(0)));
});
