"""Minimal end-to-end intelligence vertical slice.

This first implementation is deliberately deterministic and side-effect free.
It proves the request lifecycle without pretending that a real LLM or tool
executor is already connected.
"""
from __future__ import annotations

from dataclasses import asdict, dataclass
from datetime import datetime, timezone
from typing import Literal, Protocol
from uuid import uuid4

from pydantic import BaseModel, Field


class IntelligenceRequest(BaseModel):
    text: str = Field(min_length=1, max_length=8000)
    session_id: str | None = Field(default=None, max_length=128)
    locale: str = Field(default="zh-CN", max_length=20)
    allow_network: bool = False
    permissions: list[str] = Field(default_factory=list, max_length=20)


@dataclass(frozen=True)
class Intent:
    name: str
    confidence: float
    reason: str


@dataclass(frozen=True)
class PlanStep:
    step_id: str
    action: str
    description: str
    requires_approval: bool = False


@dataclass(frozen=True)
class ExecutionPlan:
    plan_id: str
    steps: tuple[PlanStep, ...]
    execution_mode: Literal["deterministic", "model", "tool"]
    side_effects: bool = False


class MemoryRetriever(Protocol):\n    def search(self, query: str, limit: int = 5) -> list[dict]: ...\n\n\nclass DeterministicRuntime:
    """Safe baseline runtime used until real model adapters are integrated."""

    name = "deterministic-baseline"
    version = "0.1.0"

    def generate(\n        self, text: str, intent: Intent, plan: ExecutionPlan,\n        memory_context: list[dict] | None = None,\n    ) -> str:
        if intent.name == "task":
            return "已识别为任务类请求。当前版本可生成执行计划，尚未自动创建或修改任务。"
        if intent.name == "memory":
            return "已识别为记忆类请求。当前版本已具备独立本地记忆模块，尚未在此链路中自动写入记忆。"
        if intent.name == "explain":
            return "已识别为信息处理请求。当前使用确定性基础运行时，尚未连接生成式模型。"
        return "请求已进入 AURORA 智能中枢。当前基础运行时仅完成意图识别与计划生成。"


def classify_intent(text: str) -> Intent:
    normalized = text.strip().lower()
    if normalized.startswith(("task:", "任务:", "任务：")) or any(
        token in normalized for token in ("帮我安排", "创建任务", "添加任务")
    ):
        return Intent("task", 0.90, "Matched task-related command patterns.")
    if normalized.startswith(("remember:", "记住:", "记住：")) or any(
        token in normalized for token in ("记住", "保存这条记忆", "记下来")
    ):
        return Intent("memory", 0.90, "Matched memory-related command patterns.")
    if normalized.startswith(("explain:", "解释:", "解释：")) or any(
        token in normalized for token in ("解释一下", "分析一下", "总结一下")
    ):
        return Intent("explain", 0.85, "Matched information-processing patterns.")
    return Intent("general", 0.50, "No specialized deterministic intent matched.")


def build_plan(intent: Intent) -> ExecutionPlan:
    action = {
        "task": "prepare_task",
        "memory": "prepare_memory",
        "explain": "prepare_response",
        "general": "prepare_response",
    }[intent.name]
    description = {
        "task": "Validate task intent and prepare a task operation for a later task service.",
        "memory": "Identify memory intent and prepare a memory operation for a later memory service.",
        "explain": "Prepare an information-processing response.",
        "general": "Prepare a safe general response.",
    }[intent.name]
    return ExecutionPlan(
        plan_id=str(uuid4()),
        steps=(PlanStep("step-1", action, description),),
        execution_mode="deterministic",
        side_effects=False,
    )


def execute_request(\n    payload: IntelligenceRequest, memory_retriever: MemoryRetriever | None = None,\n) -> dict:
    text = payload.text.strip()
    if not text:
        raise ValueError("text must not be blank")

    request_id = str(uuid4())
    intent = classify_intent(text)
    plan = build_plan(intent)
    runtime = DeterministicRuntime()
    output = runtime.generate(text, intent, plan)

    return {
        "request_id": request_id,
        "session_id": payload.session_id,
        "status": "completed",
        "created_at": datetime.now(timezone.utc).isoformat(),
        "intent": asdict(intent),
        "plan": {
            "plan_id": plan.plan_id,
            "execution_mode": plan.execution_mode,
            "side_effects": plan.side_effects,
            "steps": [asdict(step) for step in plan.steps],
        },
        "result": {
            "text": output,
            "runtime": runtime.name,
            "runtime_version": runtime.version,
        },
        "provenance": {
            "mode": "local-deterministic",
            "network_used": False,
            "tools_executed": [],
            "memory_written": False,
        },
    }
