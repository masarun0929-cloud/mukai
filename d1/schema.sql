CREATE TABLE IF NOT EXISTS channels (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  code TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS artists (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  normalized_name TEXT NOT NULL UNIQUE,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS songs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  normalized_title TEXT NOT NULL,
  artist_id INTEGER REFERENCES artists(id) ON DELETE SET NULL,
  song_key TEXT NOT NULL UNIQUE,
  display_key TEXT NOT NULL DEFAULT '',
  genre TEXT NOT NULL DEFAULT '',
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS streams (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  channel_id INTEGER NOT NULL REFERENCES channels(id) ON DELETE CASCADE,
  source_index INTEGER,
  streamed_on TEXT NOT NULL,
  title TEXT,
  url TEXT,
  url_key TEXT NOT NULL DEFAULT '',
  song_count INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(channel_id, streamed_on, url_key)
);

CREATE TABLE IF NOT EXISTS stream_songs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  stream_id INTEGER NOT NULL REFERENCES streams(id) ON DELETE CASCADE,
  song_id INTEGER REFERENCES songs(id) ON DELETE SET NULL,
  position INTEGER NOT NULL,
  raw_text TEXT,
  title_snapshot TEXT NOT NULL,
  artist_snapshot TEXT,
  song_key_snapshot TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(stream_id, position)
);

CREATE TABLE IF NOT EXISTS song_channel_stats (
  song_id INTEGER NOT NULL REFERENCES songs(id) ON DELETE CASCADE,
  channel_id INTEGER NOT NULL REFERENCES channels(id) ON DELETE CASCADE,
  sing_count INTEGER NOT NULL DEFAULT 0,
  source_index INTEGER,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (song_id, channel_id)
);

CREATE INDEX IF NOT EXISTS idx_songs_artist_id ON songs(artist_id);
CREATE INDEX IF NOT EXISTS idx_songs_display_key ON songs(display_key);
CREATE INDEX IF NOT EXISTS idx_songs_genre ON songs(genre);
CREATE INDEX IF NOT EXISTS idx_streams_channel_date ON streams(channel_id, streamed_on DESC);
CREATE INDEX IF NOT EXISTS idx_stream_songs_stream_id ON stream_songs(stream_id);
CREATE INDEX IF NOT EXISTS idx_stream_songs_song_id ON stream_songs(song_id);
CREATE INDEX IF NOT EXISTS idx_song_channel_stats_channel_id ON song_channel_stats(channel_id);

-- コミュニティタイムスタンプ投稿テーブル
-- ユーザーが提案したタイムスタンプを蓄積し、管理者承認後に公開する

CREATE TABLE IF NOT EXISTS community_timestamps (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  channel_code    TEXT    NOT NULL,          -- 'new' | 'old'
  stream_index    INTEGER NOT NULL,          -- 枠番号
  song_index      INTEGER NOT NULL,          -- セットリスト内インデックス (0-based)
  time_seconds    INTEGER NOT NULL,          -- タイムスタンプ（秒）
  status          TEXT    NOT NULL DEFAULT 'pending', -- 'pending' | 'approved' | 'rejected'
  submitter_note  TEXT,                      -- 投稿者コメント（任意）
  created_at      TEXT    NOT NULL DEFAULT (datetime('now')),
  reviewed_at     TEXT,                      -- 審査日時
  reviewer_note   TEXT                       -- 管理者コメント
);

CREATE INDEX IF NOT EXISTS idx_ct_lookup
  ON community_timestamps (channel_code, stream_index, status);

CREATE INDEX IF NOT EXISTS idx_ct_status_created
  ON community_timestamps (status, created_at DESC);

INSERT INTO channels (code, name, sort_order)
VALUES
  ('new', '歌った曲リスト', 1)
ON CONFLICT(code) DO UPDATE SET
  name = excluded.name,
  sort_order = excluded.sort_order;
