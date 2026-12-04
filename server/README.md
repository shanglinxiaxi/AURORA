# AURORA API service

FastAPI service for the early AURORA prototype.

## Run locally

```bash
cd server
python -m venv .venv
# Activate the virtual environment, then:
pip install -r requirements.txt
uvicorn app.main:app --reload
```

The API listens on `http://127.0.0.1:8000`. Interactive API documentation is available at `/docs`.

## Current endpoints

| Method | Path | Purpose |
|---|---|---|
| GET | `/health` | Service health |
| GET | `/api/v1/tasks` | List tasks |
| POST | `/api/v1/tasks` | Create task |
| PATCH | `/api/v1/tasks/{task_id}` | Change task status to `open` or `done` |
| DELETE | `/api/v1/tasks/{task_id}` | Delete task |
| GET | `/api/v1/memories` | List memories |
| POST | `/api/v1/memories` | Create memory |\n| POST | `/api/v1/intelligence/execute` | Run deterministic intelligence flow; memory retrieval is opt-in |

## Test

```bash
PYTHONPATH=. python -m pytest -q
```

Set `AURORA_DB_PATH` to select a SQLite file. The default database is for local development only.

## Important limitations

This API currently has no authentication or authorization and must not be exposed to the public internet with real user data. SQLite is a development store, not the production database. Before deployment, implement authentication, authorization, request throttling, migration management, backups, observability, and PostgreSQL persistence.
\n\n## Intelligence request\n\nThe request may set `include_memory_context: true` to retrieve up to 10 relevant records from the development SQLite memory store. This defaults to `false`. Retrieval is lexical and bounded to the latest 500 records; it is not semantic search. The response includes retrieved context and provenance (`memory_read`). No model inference, network call, tool execution, or memory write occurs in this baseline.\n

## Runtime provider registry

Intelligence requests are dispatched through an injectable provider registry backed by the shared candidate-routing policy. The default registry registers only the deterministic local baseline. Network providers require both `allow_network: true` and `allow_cloud: true`; both are false by default. Consent alone does not register or execute a remote provider. If no provider satisfies hard constraints, the API returns an explicit unavailable status. This layer does not yet include an LLM engine or remote transport.
