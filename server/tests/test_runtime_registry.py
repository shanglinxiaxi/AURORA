from app.intelligence.routing import Candidate, Constraints
from app.intelligence.runtime_registry import RuntimeInput, RuntimeRegistry


class FakeProvider:
    def __init__(self, name, *, network=False, memory=64, quality=0.8, available=True):
        self._candidate = Candidate(
            name=name,
            quality=quality,
            reliability=0.95,
            latency_ms=100,
            memory_mb=memory,
            energy_mwh=1,
            cost_usd=0,
            privacy_penalty=0 if not network else 0.2,
            modalities=frozenset({"text"}),
            requires_network=network,
            license_verified=True,
            available=available,
        )

    @property
    def candidate(self):
        return self._candidate

    def generate(self, request: RuntimeInput):
        return self._candidate.name


def test_registry_selects_available_local_provider():
    local = FakeProvider("local")
    cloud = FakeProvider("cloud", network=True, quality=0.99)
    registry = RuntimeRegistry([local, cloud])

    result = registry.resolve()

    assert result.provider is local
    assert result.decision.selected.name == "local"


def test_cloud_requires_both_network_and_cloud_permission():
    cloud = FakeProvider("cloud", network=True)
    registry = RuntimeRegistry([cloud])

    assert registry.resolve(Constraints(allow_network=True)).provider is None
    assert registry.resolve(Constraints(allow_cloud=True)).provider is None
    assert registry.resolve(
        Constraints(allow_network=True, allow_cloud=True)
    ).provider is cloud


def test_registry_returns_no_provider_when_hard_limits_fail():
    oversized = FakeProvider("oversized", memory=2048)
    registry = RuntimeRegistry([oversized])

    result = registry.resolve(Constraints(max_memory_mb=1024))

    assert result.provider is None
    assert result.decision.selected is None


def test_registry_rejects_duplicate_provider_names():
    registry = RuntimeRegistry([FakeProvider("same")])

    try:
        registry.register(FakeProvider("same"))
    except ValueError as exc:
        assert "already registered" in str(exc)
    else:
        raise AssertionError("duplicate provider should be rejected")


def test_registry_description_does_not_claim_execution_for_missing_providers():
    registry = RuntimeRegistry([FakeProvider("local")])

    description = registry.describe()

    assert len(description) == 1
    assert description[0]["name"] == "local"
    assert description[0]["available"] is True
