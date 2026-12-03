import tempfile
from pathlib import Path
from fastapi.testclient import TestClient
from app import store
from app.main import app

def test_health():
    response = TestClient(app).get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "ok"

def test_create_and_list_task():
    with tempfile.TemporaryDirectory() as tmp:
        store.DB_PATH = Path(tmp) / "test.sqlite3"
        client = TestClient(app)
        created = client.post("/api/v1/tasks", json={"title": "  Review architecture  "})
        assert created.status_code == 201
        assert created.json()["title"] == "Review architecture"
        listed = client.get("/api/v1/tasks")
        assert any(row["id"] == created.json()["id"] for row in listed.json()["items"])

def test_reject_blank_task():
    with tempfile.TemporaryDirectory() as tmp:
        store.DB_PATH = Path(tmp) / "test.sqlite3"
        response = TestClient(app).post("/api/v1/tasks", json={"title": "   "})
        assert response.status_code == 422

def test_create_memory():
    with tempfile.TemporaryDirectory() as tmp:
        store.DB_PATH = Path(tmp) / "test.sqlite3"
        response = TestClient(app).post("/api/v1/memories",
            json={"content": "Keep local-first", "tags": ["architecture"]})
        assert response.status_code == 201
        assert response.json()["tags"] == ["architecture"]
