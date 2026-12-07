import express from "express";
import cors from "cors";
import helmet from "helmet";
import rateLimit from "express-rate-limit";
import pg from "pg";
import { createRemoteJWKSet, jwtVerify } from "jose";
import { z } from "zod";

const { Pool } = pg;
const app = express();
const port = Number(process.env.PORT || 10000);
const authBaseUrl = process.env.NEON_AUTH_BASE_URL;
const jwksUrl = process.env.NEON_AUTH_JWKS_URL;

const configured = Boolean(process.env.DATABASE_URL && authBaseUrl && jwksUrl);
const pool = process.env.DATABASE_URL ? new Pool({
  connectionString: process.env.DATABASE_URL,
  max: 5,
  idleTimeoutMillis: 30000,
  connectionTimeoutMillis: 10000,
  ssl: { rejectUnauthorized: true },
}) : null;
const jwks = jwksUrl ? createRemoteJWKSet(new URL(jwksUrl)) : null;

app.disable("x-powered-by");
app.use(helmet());
app.use(cors({ origin: false }));
app.use(express.json({ limit: "64kb" }));
app.use(rateLimit({ windowMs: 60_000, limit: 90, standardHeaders: "draft-7", legacyHeaders: false }));

app.get("/health", async (_req, res) => {
  if (!configured || !pool) {
    return res.status(503).json({ status: "configuration_required" });
  }
  try {
    await pool.query("SELECT 1");
    res.status(200).json({ status: "ok", service: "dgm-369-api" });
  } catch (error) {
    console.error("database_health_check_failed", {
      name: error?.name || "Error",
      code: error?.code || "unknown",
    });
    res.status(503).json({ status: "unavailable" });
  }
});

async function requireUser(req, res, next) {
  const header = req.headers.authorization || "";
  const token = header.startsWith("Bearer ") ? header.slice(7) : "";
  if (!token) return res.status(401).json({ error: "authentication_required" });
  if (!configured || !pool || !jwks) return res.status(503).json({ error: "service_configuration_required" });

  try {
    const { payload } = await jwtVerify(token, jwks, { issuer: authBaseUrl });
    if (typeof payload.sub !== "string" || !payload.sub) {
      return res.status(401).json({ error: "invalid_token_subject" });
    }
    const result = await pool.query(
      `INSERT INTO profiles (auth_subject)
       VALUES ($1)
       ON CONFLICT (auth_subject)
       DO UPDATE SET updated_at = NOW()
       RETURNING id, display_name, timezone`,
      [payload.sub],
    );
    req.user = { id: result.rows[0].id, subject: payload.sub, profile: result.rows[0] };
    return next();
  } catch {
    return res.status(401).json({ error: "invalid_or_expired_token" });
  }
}

app.get("/api/v1/me", requireUser, (req, res) => {
  res.json({ user: req.user.profile });
});

app.get("/api/v1/windows", (_req, res) => {
  res.json({ windows: [
    { number: 1, name: "Corpo", group: "DOMINAR" },
    { number: 2, name: "Emoções", group: "DOMINAR" },
    { number: 3, name: "Consciência", group: "DOMINAR" },
    { number: 4, name: "Intelecto", group: "GOVERNAR" },
    { number: 5, name: "Comunicação", group: "GOVERNAR" },
    { number: 6, name: "Tecnologia", group: "GOVERNAR" },
    { number: 7, name: "Produção", group: "MULTIPLICAR" },
    { number: 8, name: "Prosperidade", group: "MULTIPLICAR" },
    { number: 9, name: "Legado", group: "MULTIPLICAR" },
  ]});
});

const entrySchema = z.object({
  entry_date: z.string().date().optional(),
  day_number: z.number().int().min(1).max(7),
  theme: z.string().trim().min(1).max(80),
  mood: z.string().trim().max(40).optional(),
  intensity: z.number().int().min(1).max(5).optional(),
  energy: z.number().int().min(1).max(5).optional(),
  reflection: z.string().max(5000).optional(),
  gratitude: z.string().max(2000).optional(),
  obstacles: z.string().max(2000).optional(),
  next_step: z.string().max(1000).optional(),
});

app.get("/api/v1/entries", requireUser, async (req, res, next) => {
  try {
    const limit = Math.min(Math.max(Number(req.query.limit) || 30, 1), 100);
    const result = await pool.query(
      `SELECT id, entry_date, day_number, theme, mood,
              mood_intensity AS intensity, energy_level AS energy,
              reflection, gratitude, obstacles, next_step, created_at, updated_at
       FROM daily_entries
       WHERE user_id = $1
       ORDER BY entry_date DESC, created_at DESC
       LIMIT $2`,
      [req.user.id, limit],
    );
    res.json({ entries: result.rows });
  } catch (error) {
    next(error);
  }
});

app.post("/api/v1/entries", requireUser, async (req, res, next) => {
  const parsed = entrySchema.safeParse(req.body);
  if (!parsed.success) {
    return res.status(400).json({ error: "invalid_entry", details: parsed.error.flatten() });
  }
  try {
    const v = parsed.data;
    const result = await pool.query(
      `INSERT INTO daily_entries
       (user_id, entry_date, day_number, theme, mood, mood_intensity, energy_level, reflection, gratitude, obstacles, next_step)
       VALUES ($1, COALESCE($2::date, CURRENT_DATE), $3, $4, $5, $6, $7, $8, $9, $10, $11)
       RETURNING id, entry_date, day_number, theme, mood,
                 mood_intensity AS intensity, energy_level AS energy,
                 reflection, gratitude, obstacles, next_step, created_at`,
      [req.user.id, v.entry_date ?? null, v.day_number, v.theme, v.mood ?? null,
       v.intensity ?? null, v.energy ?? null, v.reflection ?? null, v.gratitude ?? null,
       v.obstacles ?? null, v.next_step ?? null],
    );
    res.status(201).json({ entry: result.rows[0] });
  } catch (error) {
    next(error);
  }
});

app.use((error, _req, res, _next) => {
  // Avoid returning SQL, tokens, or infrastructure details to clients.
  console.error("request_failed", { name: error?.name || "Error" });
  res.status(500).json({ error: "internal_server_error" });
});

const server = app.listen(port, "0.0.0.0", () => {
  console.log(`DGM API listening on port ${port}`);
});

async function shutdown() {
  server.close(async () => {
    await pool.end();
    process.exit(0);
  });
}
process.on("SIGTERM", shutdown);
process.on("SIGINT", shutdown);
