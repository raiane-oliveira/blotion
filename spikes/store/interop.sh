#!/bin/sh
# Writes a database with the benchmark program and checks it with the system sqlite3.
set -eu
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
blood run --release spike.store.bench.main -- "$dir/pages.db"
ls "$dir"
sqlite3 --version
sqlite3 -bail "$dir/pages.db" <<'SQL'
PRAGMA integrity_check;
PRAGMA journal_mode;
SELECT count(*) FROM page;
SELECT title, body FROM page WHERE id = 1;
SELECT count(*) FROM page_fts WHERE page_fts MATCH 'programacao';
INSERT INTO page_fts(page_fts, rank) VALUES('integrity-check', 1);
SELECT 'fts5 integrity-check ok';
SQL
