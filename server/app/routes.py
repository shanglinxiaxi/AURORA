from datetime import datetime, timezone
from typing import Literal
from uuid import uuid4
import json

from fastapi import APIRouter, HTTPException, Response, status
from pydantic import BaseModel, Field

from . import store
from .intelligence.orchestrator import IntelligenceRequest, execute_request
from .providers.sqlite_memory import SQLiteMemoryContextProvider

router = APIRouter()\nmemory_context_provider = SQLiteMemoryContextProvider()


def now_iso() -> str:
    return datetime.now(timezone.utc).isoformat()


class TaskCreate(BaseModel):
    title: str = Field(min_length=1, max_length=160)


class TaskStatusUpdate(BaseModel):
    status: Literal["open", "done"]


class MemoryCreate(BaseModel):
    content: str = Field(min_length=1, max_length=8000)
    tags: list[str] = Field(default_factory=list, max_length=20)


@router.get("/tasks")
def get_tasks():
    return {"items": store.list_rows("tasks")}


@router.post("/tasks", status_code=status.HTTP_201_CREATED)
def create_task(payload: TaskCreate):
    title = payload.title.strip()
    if not title:
        raise HTTPException(status_code=422, detail="title must not be blank")
    return store.insert_task(str(uuid4()), title, now_iso())


@router.patch("/tasks/{task_id}")
def update_task(task_id: str, payload: TaskStatusUpdate):
    task = store.update_task_status(task_id, payload.status)
    if task is None:
        raise HTTPException(status_code=404, detail="task not found")
    return task


@router.delete("/tasks/{task_id}", status_code=status.HTTP_204_NO_CONTENT)
def remove_task(task_id: str):
    if not store.delete_task(task_id):
        raise HTTPException(status_code=404, detail="task not found")
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@router.get("/memories")
def get_memories():
    items = store.list_rows("memories")
    for item in items:
        item["tags"] = json.loads(item["tags"])
    return {"items": items}


@router.post("/memories", status_code=status.HTTP_201_CREATED)
def create_memory(payload: MemoryCreate):
    content = payload.content.strip()
    if not content:
        raise HTTPException(status_code=422, detail="content must not be blank")
    tags = [tag.strip()[:40] for tag in payload.tags if tag.strip()]
    return store.insert_memory(str(uuid4()), content, tags, now_iso())


@router.post("/intelligence/execute")
def execute_intelligence_request(payload: IntelligenceRequest):
    """Run the safe deterministic request lifecycle; no external side effects."""
    try:
        return execute_request(payload, memory_context_provider)
    except ValueError as exc:
        raise HTTPException(status_code=422, detail=str(exc)) from exc
