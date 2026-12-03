"""SQLite development repository; not a production data layer."""
import json
import os
import sqlite3
from pathlib import Path
from typing import Any

DB_PATH = Path(os.getenv("AURORA_DB_PATH", "aurora-dev.sqlite3"))

def connect() -> sqlite3.Connection:
    DB_PATH.parent.mkdir(parents=True, exist_ok=True)
    db = sqlite3.connect(DB_PATH)
    db.row_factory = sqlite3.Row
    db.execute("""CREATE TABLE IF NOT EXISTS tasks (
        id TEXT PRIMARY KEY, title TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'open', created_at TEXT NOT NULL)""")
    db.execute("""CREATE TABLE IF NOT EXISTS memories (
        id TEXT PRIMARY KEY, content TEXT NOT NULL,
        tags TEXT NOT NULL DEFAULT '[]', created_at TEXT NOT NULL)""")
    db.commit()
    return db

def list_rows(table: str) -> list[dict[str, Any]]:
    if table not in {"tasks", "memories"}:
        raise ValueError("unsupported table")
    with connect() as db:
        return [dict(row) for row in db.execute(
            f"SELECT * FROM {table} ORDER BY created_at DESC")]

def insert_task(task_id: str, title: str, created_at: str) -> dict[str, Any]:
    with connect() as db:
        db.execute("INSERT INTO tasks(id,title,status,created_at) VALUES(?,?,'open',?)",
                   (task_id, title, created_at))
    return {"id": task_id, "title": title, "status": "open", "created_at": created_at}

def insert_memory(memory_id: str, content: str, tags: list[str], created_at: str):
    encoded = json.dumps(tags, ensure_ascii=False)
    with connect() as db:
        db.execute("INSERT INTO memories(id,content,tags,created_at) VALUES(?,?,?,?)",
                   (memory_id, content, encoded, created_at))
    return {"id": memory_id, "content": content, "tags": tags, "created_at": created_at}
