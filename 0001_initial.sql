PRAGMA foreign_keys = ON;
CREATE TABLE IF NOT EXISTS admins (
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 name TEXT NOT NULL,
 email TEXT NOT NULL UNIQUE COLLATE NOCASE,
 password_hash TEXT NOT NULL,
 password_salt TEXT NOT NULL,
 role TEXT NOT NULL DEFAULT 'editor' CHECK(role IN ('admin','editor')),
 active INTEGER NOT NULL DEFAULT 1,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS categories (
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 name_bn TEXT NOT NULL,
 name_en TEXT,
 slug TEXT NOT NULL UNIQUE,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS posts (
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 title_bn TEXT NOT NULL,
 title_en TEXT,
 excerpt_bn TEXT,
 excerpt_en TEXT,
 body_bn TEXT,
 body_en TEXT,
 cover_url TEXT,
 category_id INTEGER REFERENCES categories(id) ON DELETE SET NULL,
 author_id INTEGER REFERENCES admins(id) ON DELETE SET NULL,
 status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN ('draft','published')),
 views INTEGER NOT NULL DEFAULT 0,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 published_at TEXT
);
CREATE TABLE IF NOT EXISTS analytics_events (
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 visitor_id TEXT NOT NULL,
 event_type TEXT NOT NULL CHECK(event_type IN ('pageview','read')),
 post_id INTEGER REFERENCES posts(id) ON DELETE SET NULL,
 language TEXT,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_posts_status_published ON posts(status,published_at DESC);
CREATE INDEX IF NOT EXISTS idx_posts_category ON posts(category_id);
CREATE INDEX IF NOT EXISTS idx_events_created ON analytics_events(created_at);
CREATE INDEX IF NOT EXISTS idx_events_visitor ON analytics_events(visitor_id);
INSERT OR IGNORE INTO categories(name_bn,name_en,slug) VALUES
('প্রযুক্তি','Technology','technology'),
('শিক্ষা','Education','education'),
('জীবনযাপন','Lifestyle','lifestyle'),
('ইতিহাস','History','history'),
('বিজ্ঞান','Science','science'),
('সাহিত্য','Literature','literature');
