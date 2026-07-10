from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "sim"))

from reference_model import (  # noqa: E402
    MarketMessage,
    MessageType,
    RollingStats,
    Signal,
    StatArbEngine,
    TopOfBook,
)


def test_message_pack_round_trip() -> None:
    message = MarketMessage(MessageType.ASK_UPDATE, 17, 123_456, 900, 42, 3)
    assert MarketMessage.unpack(message.pack()) == message


def test_top_of_book_update_execute_cancel() -> None:
    book = TopOfBook.empty()
    book.update(MarketMessage(MessageType.BID_UPDATE, 1, 100, 50))
    book.update(MarketMessage(MessageType.ASK_UPDATE, 1, 102, 60))
    assert book.complete
    assert book.midpoint == 101

    book.update(MarketMessage(MessageType.BID_EXEC, 1, quantity=20))
    assert book.bid.quantity == 30
    book.update(MarketMessage(MessageType.BID_EXEC, 1, quantity=30))
    assert not book.bid.valid


def test_rolling_stats_fixed_window() -> None:
    stats = RollingStats(window_size=4)
    results = [stats.update(value) for value in (1, 2, 3, 4)]
    mean, variance, stddev, _, valid = results[-1]
    assert valid
    assert mean == 2
    assert variance == 3  # integer second moment: 7 - 4
    assert stddev == 1

    mean, *_ = stats.update(8)
    assert list(stats.samples) == [2, 3, 4, 8]
    assert mean == 4


def seed_books(engine: StatArbEngine) -> None:
    for message in (
        MarketMessage(MessageType.BID_UPDATE, 1, 99, 100),
        MarketMessage(MessageType.ASK_UPDATE, 1, 101, 100),
        MarketMessage(MessageType.BID_UPDATE, 2, 99, 100),
        MarketMessage(MessageType.ASK_UPDATE, 2, 101, 100),
    ):
        engine.process(message)


def test_engine_emits_after_window_fills() -> None:
    engine = StatArbEngine(window_size=4, entry_z_x100=100)
    seed_books(engine)
    result = None
    for price in (100, 100, 100, 110):
        result = engine.process(MarketMessage(MessageType.BID_UPDATE, 1, price - 1, 100))
    assert result is not None
    assert result.sample_count == 4
    assert result.signal in (Signal.FLAT, Signal.SHORT)


def test_untracked_symbol_is_ignored() -> None:
    engine = StatArbEngine()
    assert engine.process(MarketMessage(MessageType.BID_UPDATE, 999, 10, 1)) is None
