-- Persist official shared quota history snapshots for 24h/7d curve rendering.
CREATE TABLE IF NOT EXISTS quota_history (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  recorded_at INTEGER NOT NULL,
  plan_tier TEXT,
  gemini_5h_pct REAL,
  gemini_weekly_pct REAL,
  third_party_5h_pct REAL,
  third_party_weekly_pct REAL
);

CREATE INDEX IF NOT EXISTS idx_quota_history_recorded_at ON quota_history (recorded_at);
