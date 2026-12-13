CREATE TABLE IF NOT EXISTS history (
 path TEXT PRIMARY KEY,
 name TEXT NOT NULL,
 position REAL NOT NULL,
 duration REAL NOT NULL,
 updated_at INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS history_recent ON history(updated_at DESC);
