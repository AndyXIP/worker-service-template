import pytest

from core.config import Settings, get_settings
from core.queue import InMemoryMessageQueue
from repositories.item import InMemoryItemRepository


@pytest.fixture
def item_repository() -> InMemoryItemRepository:
    """Fresh in-memory item store per test."""
    return InMemoryItemRepository()


@pytest.fixture
def queue() -> InMemoryMessageQueue:
    """Fresh in-memory queue per test."""
    return InMemoryMessageQueue()


@pytest.fixture
def dead_letter_queue() -> InMemoryMessageQueue:
    """Fresh in-memory dead-letter queue per test."""
    return InMemoryMessageQueue()


@pytest.fixture(autouse=True)
def _isolate_settings(monkeypatch: pytest.MonkeyPatch) -> None:
    """Run every test against Settings defaults.

    mise exports overrides from .mise/config.local.toml into the shell, so
    without this a developer's local config would leak into the tests.
    """
    for name in Settings.model_fields:
        monkeypatch.delenv(name.upper(), raising=False)
    get_settings.cache_clear()
