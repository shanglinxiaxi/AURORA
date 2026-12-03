import tempfile
from pathlib import Path

import pytest
from fastapi.testclient import TestClient

from app import store
from app.main import app


@pytest.fixture
def client(tmp_path):
    original_path = store.DB_PATH
    store.DB_PATH = Path(tempfile.mkdtemp(dir=tmp_path)) / "test.sqlite3"
    try:
        yield TestClient(app)
    finally:
        store.DB_PATH = original_path


def test_health(client):
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "ok"


def test_create_and_list_task(client):
    created = client.post("/api/v1/tasks", json={"title": "  Review architecture  "})
    assert created.status_code == 201
    assert created.json()["title"] == "Review architecture"

    listed = client.get("/api/v1/tasks")
    assert listed.status_code == 200
    assert any(row["id"] == created.json()["id"] for row in listed.json()["items"])


def test_reject_blank_task(client):
    response = client.post("/api/v1/tasks", json={"title": "   "})
    assert response.status_code == 422


def test_task_status_lifecycle(client):
    created = client.post("/api/v1/tasks", json={"title": "Test lifecycle"})
    task_id = created.json()["id"]

    updated = client.patch(f"/api/v1/tasks/{task_id}", json={"status": "done"})
    assert updated.status_code == 200
    assert updated.json()["status"] == "done"

    deleted = client.delete(f"/api/v1/tasks/{task_id}")
    assert deleted.status_code == 204
    assert client.get("/api/v1/tasks").json()["items"] == []


def test_update_missing_task_returns_404(client):
    response = client.patch(
        "/api/v1/tasks/missing", json={"status": "done"}
    )
    assert response.status_code == 404


def test_create_and_list_memory(client):
    created = client.post(
        "/api/v1/memories",
        json={"content": "Keep local-first", "tags": ["architecture"]},
    )
    assert created.status_code == 201
    assert created.json()["tags"] == ["architecture"]

    listed = client.get("/api/v1/memories")
    assert listed.status_code == 200
    assert listed.json()["items"][0]["tags"] == ["architecture"]


def test_reject_blank_memory(client):
    response = client.post("/api/v1/memories", json={"content": "   "})
    assert response.status_code == 422
