from app.intelligence.routing import (
    Candidate, Constraints, Weights, choose_candidate, pareto_frontier,
)


def candidate(name, **overrides):
    values = dict(
        name=name, quality=0.8, reliability=0.95, latency_ms=500,
        memory_mb=400, energy_mwh=10, cost_usd=0.0,
        privacy_penalty=0.0, modalities=frozenset({"text"}),
        requires_network=False, license_verified=True, available=True,
    )
    values.update(overrides)
    return Candidate(**values)


def test_hard_privacy_constraint_excludes_cloud():
    local = candidate("local", quality=0.7)
    cloud = candidate("cloud", quality=0.99, requires_network=True)
    result = choose_candidate([local, cloud], Constraints(allow_network=False, allow_cloud=False))
    assert result.selected == local


def test_memory_budget_is_a_hard_constraint():
    too_large = candidate("large", memory_mb=1800)
    small = candidate("small", memory_mb=500)
    result = choose_candidate([too_large, small], Constraints(max_memory_mb=1000))
    assert result.selected == small


def test_pareto_removes_strictly_dominated_candidate():
    best = candidate("best", quality=0.9, latency_ms=400)
    worse = candidate("worse", quality=0.8, latency_ms=600)
    assert pareto_frontier([best, worse]) == [best]


def test_pareto_keeps_tradeoff_candidates():
    fast = candidate("fast", quality=0.7, latency_ms=200)
    smart = candidate("smart", quality=0.95, latency_ms=900)
    assert {item.name for item in pareto_frontier([fast, smart])} == {"fast", "smart"}


def test_no_candidate_returns_explicit_no_route():
    result = choose_candidate(
        [candidate("unlicensed", license_verified=False)],
        Constraints(require_verified_license=True),
    )
    assert result.selected is None
    assert "No candidate" in result.reason


def test_weighted_selection_is_deterministic():
    fast = candidate("fast", quality=0.72, latency_ms=150, memory_mb=300)
    smart = candidate("smart", quality=0.94, latency_ms=800, memory_mb=700)
    limits = Constraints(max_latency_ms=2000, max_memory_mb=1000)
    weights = Weights(quality=0.2, reliability=0.2, latency=0.3, memory=0.2, energy=0.05, cost=0.025, privacy=0.025)
    assert choose_candidate([fast, smart], limits, weights).selected.name == "fast"
