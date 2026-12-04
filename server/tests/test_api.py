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


def test_intelligence_request_lifecycle_is_deterministic_and_side_effect_free(client):
    response = client.post(
        "/api/v1/intelligence/execute",
        json={"text": "帮我创建任务：检查设备", "session_id": "session-1"},
    )
    assert response.status_code == 200
    body = response.json()
    assert body["status"] == "completed"
    assert body["session_id"] == "session-1"
    assert body["intent"]["name"] == "task"
    assert body["plan"]["execution_mode"] == "deterministic"
    assert body["plan"]["side_effects"] is False
    assert body["provenance"]["network_used"] is False
    assert body["result"]["runtime"] == "deterministic-baseline"
    assert body["provenance"]["selected_runtime"] == "deterministic-baseline"
    assert body["provenance"]["routing_reason"]
    assert body["provenance"]["tools_executed"] == []
    assert body["provenance"]["memory_written"] is False


def test_intelligence_general_request_returns_typed_envelope(client):
    response = client.post(
        "/api/v1/intelligence/execute",
        json={"text": "你好", "allow_network": True},
    )
    assert response.status_code == 200
    body = response.json()
    assert body["intent"]["name"] == "general"
    # Consent is not equivalent to authorization or a network call.
    assert body["provenance"]["network_used"] is False
    assert body["provenance"]["selected_runtime"] == "deterministic-baseline"


def test_intelligence_request_rejects_blank_text(client):
    response = client.post(
        "/api/v1/intelligence/execute",
        json={"text": "   "},
    )
    assert response.status_code == 422


def test_intelligence_memory_context_is_opt_in_and_retrieved(client):
    saved = client.post(
        "/api/v1/memories",
        json={"content": "AURORA uses a local-first architecture", "tags": ["platform"]},
    )
    assert saved.status_code == 201

    without_opt_in = client.post(
        "/api/v1/intelligence/execute",
        json={"text": "解释一下 local-first architecture"},
    )
    assert without_opt_in.status_code == 200
    assert without_opt_in.json()["result"]["memory_context"] == []
    assert without_opt_in.json()["provenance"]["memory_read"] is False

    with_opt_in = client.post(
        "/api/v1/intelligence/execute",
        json={
            "text": "解释一下 local-first architecture",
            "include_memory_context": True,
            "memory_limit": 3,
        },
    )
    assert with_opt_in.status_code == 200
    context = with_opt_in.json()["result"]["memory_context"]
    assert len(context) == 1
    assert context[0]["id"] == saved.json()["id"]
    assert with_opt_in.json()["provenance"]["memory_read"] is True
    assert with_opt_in.json()["provenance"]["memory_written"] is False


def test_intelligence_memory_limit_is_bounded(client):
    response = client.post(
        "/api/v1/intelligence/execute",
        json={"text": "test", "include_memory_context": True, "memory_limit": 11},
    )
    assert response.status_code == 422
