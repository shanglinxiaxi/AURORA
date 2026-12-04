"""Provider registry for deterministic and future inference runtimes.

The registry selects only registered, available providers. It never loads a model
or performs network access itself; provider implementations own execution.
"""
from __future__ import annotations

from dataclasses import dataclass
from typing import Protocol

from .routing import Candidate, Constraints, Decision, choose_candidate
from .orchestrator import ExecutionPlan, Intent


@dataclass(frozen=True)
class RuntimeInput:
    text: str
    intent: Intent
    plan: ExecutionPlan
    memory_context: list[dict]


class RuntimeProvider(Protocol):
    @property
    def candidate(self) -> Candidate: ...

    def generate(self, request: RuntimeInput) -> str: ...


@dataclass(frozen=True)
class RuntimeSelection:
    provider: RuntimeProvider | None
    decision: Decision


class RuntimeRegistry:
    """Small injectable registry; routing policy remains centralized."""

    def __init__(self, providers: list[RuntimeProvider] | None = None) -> None:
        self._providers: dict[str, RuntimeProvider] = {}
        for provider in providers or []:
            self.register(provider)

    def register(self, provider: RuntimeProvider) -> None:
        name = provider.candidate.name
        if name in self._providers:
            raise ValueError(f"runtime provider already registered: {name}")
        self._providers[name] = provider

    def resolve(self, constraints: Constraints | None = None) -> RuntimeSelection:
        limits = constraints or Constraints()
        decision = choose_candidate(
            (provider.candidate for provider in self._providers.values()),
            limits,
        )
        selected = (
            self._providers.get(decision.selected.name)
            if decision.selected is not None
            else None
        )
        return RuntimeSelection(selected, decision)

    def describe(self) -> list[dict]:
        return [
            {
                "name": item.name,
                "available": item.available,
                "requires_network": item.requires_network,
                "modalities": sorted(item.modalities),
                "memory_mb": item.memory_mb,
                "latency_ms": item.latency_ms,
                "license_verified": item.license_verified,
            }
            for item in (provider.candidate for provider in self._providers.values())
        ]
