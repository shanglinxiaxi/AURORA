"""Deterministic, measurable routing policy for AURORA model candidates.

This module chooses among already-available executors. It does not load models,
grant permissions, or perform network calls.
"""
from __future__ import annotations

from dataclasses import dataclass, field
from typing import FrozenSet, Iterable, Optional


@dataclass(frozen=True)
class Candidate:
    name: str
    quality: float
    reliability: float
    latency_ms: float
    memory_mb: float
    energy_mwh: float
    cost_usd: float
    privacy_penalty: float
    modalities: FrozenSet[str] = field(default_factory=lambda: frozenset({"text"}))
    requires_network: bool = False
    license_verified: bool = False
    available: bool = True


@dataclass(frozen=True)
class Constraints:
    modality: str = "text"
    max_latency_ms: float = 10_000
    max_memory_mb: float = 1_200
    max_energy_mwh: float = 100
    allow_network: bool = False
    allow_cloud: bool = False
    require_verified_license: bool = True


@dataclass(frozen=True)
class Weights:
    quality: float = 0.40
    reliability: float = 0.25
    latency: float = 0.10
    memory: float = 0.10
    energy: float = 0.05
    cost: float = 0.05
    privacy: float = 0.05


@dataclass(frozen=True)
class Decision:
    selected: Optional[Candidate]
    pareto_names: tuple[str, ...]
    reason: str


def _eligible(candidate: Candidate, limits: Constraints) -> bool:
    if not candidate.available or limits.modality not in candidate.modalities:
        return False
    if candidate.latency_ms > limits.max_latency_ms:
        return False
    if candidate.memory_mb > limits.max_memory_mb:
        return False
    if candidate.energy_mwh > limits.max_energy_mwh:
        return False
    if candidate.requires_network and not (limits.allow_network and limits.allow_cloud):
        return False
    if limits.require_verified_license and not candidate.license_verified:
        return False
    return True


def _dominates(a: Candidate, b: Candidate) -> bool:
    """True when a is no worse on every metric and strictly better on one."""
    a_values = (
        a.quality, a.reliability, -a.latency_ms, -a.memory_mb,
        -a.energy_mwh, -a.cost_usd, -a.privacy_penalty,
    )
    b_values = (
        b.quality, b.reliability, -b.latency_ms, -b.memory_mb,
        -b.energy_mwh, -b.cost_usd, -b.privacy_penalty,
    )
    return all(x >= y for x, y in zip(a_values, b_values)) and any(
        x > y for x, y in zip(a_values, b_values)
    )


def pareto_frontier(candidates: Iterable[Candidate]) -> list[Candidate]:
    items = list(candidates)
    return [
        candidate for candidate in items
        if not any(
            other.name != candidate.name and _dominates(other, candidate)
            for other in items
        )
    ]


def _utility(candidate: Candidate, limits: Constraints, weights: Weights) -> float:
    # Normalize against the caller's hard limits so unlike units are comparable.
    latency = min(candidate.latency_ms / max(limits.max_latency_ms, 1), 1.0)
    memory = min(candidate.memory_mb / max(limits.max_memory_mb, 1), 1.0)
    energy = min(candidate.energy_mwh / max(limits.max_energy_mwh, 1), 1.0)
    # Cost and privacy are dimensionless policy inputs in [0, 1].
    return (
        weights.quality * candidate.quality
        + weights.reliability * candidate.reliability
        - weights.latency * latency
        - weights.memory * memory
        - weights.energy * energy
        - weights.cost * candidate.cost_usd
        - weights.privacy * candidate.privacy_penalty
    )


def choose_candidate(
    candidates: Iterable[Candidate],
    limits: Constraints = Constraints(),
    weights: Weights = Weights(),
) -> Decision:
    eligible = [item for item in candidates if _eligible(item, limits)]
    if not eligible:
        return Decision(None, (), "No candidate satisfies the hard constraints.")

    frontier = pareto_frontier(eligible)
    # Stable tie-break: utility, then reliability, then lower latency, then name.
    selected = max(
        frontier,
        key=lambda item: (
            _utility(item, limits, weights),
            item.reliability,
            -item.latency_ms,
            item.name,
        ),
    )
    return Decision(
        selected=selected,
        pareto_names=tuple(sorted(item.name for item in frontier)),
        reason="Selected the highest-utility candidate from the eligible Pareto frontier.",
    )
