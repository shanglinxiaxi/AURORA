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
| POST | `/api/v1/memories` | Create memory |

## Test

```bash
PYTHONPATH=. python -m pytest -q
```

Set `AURORA_DB_PATH` to select a SQLite file. The default database is for local development only.

## Important limitations

This API currently has no authentication or authorization and must not be exposed to the public internet with real user data. SQLite is a development store, not the production database. Before deployment, implement authentication, authorization, request throttling, migration management, backups, observability, and PostgreSQL persistence.
