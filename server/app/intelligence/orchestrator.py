"""Deterministic intelligence request lifecycle with optional memory context."""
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
    allow_cloud: bool = False
    permissions: list[str] = Field(default_factory=list, max_length=20)
    include_memory_context: bool = False
    memory_limit: int = Field(default=5, ge=1, le=10)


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


class MemoryRetriever(Protocol):
    def search(self, query: str, limit: int = 5) -> list[dict]: ...


class DeterministicRuntime:
    """Safe baseline runtime used until real model adapters are integrated."""

    name = "deterministic-baseline"
    version = "0.2.0"

    def generate(
        self,
        text: str,
        intent: Intent,
        plan: ExecutionPlan,
        memory_context: list[dict] | None = None,
    ) -> str:
        if intent.name == "task":
            return "已识别为任务类请求。当前版本可生成执行计划，尚未自动创建或修改任务。"
        if intent.name == "memory":
            return "已识别为记忆类请求。当前版本不会在此链路中自动写入记忆。"
        if intent.name == "explain":
            if memory_context:
                return (
                    f"已识别为信息处理请求，并检索到 {len(memory_context)} 条相关记忆。"
                    "当前确定性运行时尚未进行生成式综合。"
                )
            return "已识别为信息处理请求。当前使用确定性基础运行时，尚未连接生成式模型。"
        return "请求已进入 AURORA 智能中枢。当前基础运行时仅完成意图识别与计划生成。"



class DeterministicProvider:
    """Registered local provider wrapping the safe deterministic baseline."""

    def __init__(self) -> None:
        from .routing import Candidate

        self._candidate = Candidate(
            name="deterministic-baseline",
            quality=0.55,
            reliability=1.0,
            latency_ms=5,
            memory_mb=32,
            energy_mwh=0.1,
            cost_usd=0.0,
            privacy_penalty=0.0,
            modalities=frozenset({"text"}),
            requires_network=False,
            license_verified=True,
            available=True,
        )
        self._runtime = DeterministicRuntime()

    @property
    def candidate(self):
        return self._candidate

    def generate(self, request) -> str:
        return self._runtime.generate(
            request.text, request.intent, request.plan, request.memory_context
        )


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


def execute_request(
    payload: IntelligenceRequest,
    memory_retriever: MemoryRetriever | None = None,
) -> dict:
    text = payload.text.strip()
    if not text:
        raise ValueError("text must not be blank")

    intent = classify_intent(text)
    plan = build_plan(intent)
    memory_context: list[dict] = []
    if payload.include_memory_context and memory_retriever is not None:
        memory_context = memory_retriever.search(text, payload.memory_limit)

    # Import lazily to keep provider contracts independent from orchestration types.
    from .routing import Constraints
    from .runtime_registry import RuntimeInput, RuntimeRegistry

    registry = RuntimeRegistry([DeterministicProvider()])
    selection = registry.resolve(
        Constraints(
            allow_network=payload.allow_network,
            allow_cloud=payload.allow_cloud,
        )
    )
    if selection.provider is None:
        output = "当前设备与权限条件下没有可用运行时，未执行请求。"
        runtime_name = None
        runtime_version = None
        status = "unavailable"
    else:
        output = selection.provider.generate(
            RuntimeInput(text, intent, plan, memory_context)
        )
        runtime_name = selection.provider.candidate.name
        runtime_version = DeterministicRuntime.version
        status = "completed"

    return {
        "request_id": str(uuid4()),
        "session_id": payload.session_id,
        "status": status,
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
            "runtime": runtime_name,
            "runtime_version": runtime_version,
            "memory_context": memory_context,
        },
        "provenance": {
            "mode": "local-deterministic" if runtime_name else "unavailable",
            "selected_runtime": runtime_name,
            "routing_reason": selection.decision.reason,
            "network_used": False,
            "tools_executed": [],
            "memory_read": bool(memory_context),
            "memory_written": False,
        },
    }
