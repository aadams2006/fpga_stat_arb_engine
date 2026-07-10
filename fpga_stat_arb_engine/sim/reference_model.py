"""Cycle-oriented Python reference model for the FPGA statistical-arbitrage engine."""
from __future__ import annotations

from collections import deque
from dataclasses import dataclass
from enum import IntEnum
from math import isqrt
from typing import Deque, Optional


class MessageType(IntEnum):
    BID_UPDATE = 0x01
    ASK_UPDATE = 0x02
    BID_CANCEL = 0x03
    ASK_CANCEL = 0x04
    BID_EXEC = 0x05
    ASK_EXEC = 0x06


class Signal(IntEnum):
    FLAT = 0
    LONG = 1
    SHORT = 2


@dataclass(frozen=True)
class MarketMessage:
    msg_type: MessageType
    symbol_id: int
    price_ticks: int = 0
    quantity: int = 0
    source_timestamp: int = 0
    flags: int = 0

    def pack(self) -> int:
        """Pack the message into the RTL's 128-bit wire format."""
        fields = (
            (int(self.msg_type) & 0xFF) << 120,
            (self.symbol_id & 0xFFFF) << 104,
            (self.price_ticks & 0xFFFFFFFF) << 72,
            (self.quantity & 0xFFFFFFFF) << 40,
            (self.source_timestamp & 0xFFFFFFFF) << 8,
            self.flags & 0xFF,
        )
        return sum(fields)

    @staticmethod
    def unpack(value: int) -> "MarketMessage":
        return MarketMessage(
            msg_type=MessageType((value >> 120) & 0xFF),
            symbol_id=(value >> 104) & 0xFFFF,
            price_ticks=(value >> 72) & 0xFFFFFFFF,
            quantity=(value >> 40) & 0xFFFFFFFF,
            source_timestamp=(value >> 8) & 0xFFFFFFFF,
            flags=value & 0xFF,
        )


@dataclass
class BookSide:
    price: int = 0
    quantity: int = 0
    valid: bool = False


@dataclass
class TopOfBook:
    bid: BookSide
    ask: BookSide

    @classmethod
    def empty(cls) -> "TopOfBook":
        return cls(BookSide(), BookSide())

    def update(self, message: MarketMessage) -> None:
        if message.msg_type == MessageType.BID_UPDATE:
            self.bid = BookSide(message.price_ticks, message.quantity, message.quantity != 0)
        elif message.msg_type == MessageType.ASK_UPDATE:
            self.ask = BookSide(message.price_ticks, message.quantity, message.quantity != 0)
        elif message.msg_type == MessageType.BID_CANCEL:
            self.bid = BookSide()
        elif message.msg_type == MessageType.ASK_CANCEL:
            self.ask = BookSide()
        elif message.msg_type == MessageType.BID_EXEC and self.bid.valid:
            remaining = max(0, self.bid.quantity - message.quantity)
            self.bid.quantity = remaining
            self.bid.valid = remaining > 0
        elif message.msg_type == MessageType.ASK_EXEC and self.ask.valid:
            remaining = max(0, self.ask.quantity - message.quantity)
            self.ask.quantity = remaining
            self.ask.valid = remaining > 0

    @property
    def complete(self) -> bool:
        return self.bid.valid and self.ask.valid

    @property
    def midpoint(self) -> int:
        if not self.complete:
            raise ValueError("Midpoint requested for incomplete top of book")
        return (self.bid.price + self.ask.price) // 2


@dataclass(frozen=True)
class EngineOutput:
    spread: int
    mean: int
    variance: int
    stddev: int
    zscore_q: int
    signal: Signal
    sample_count: int


class RollingStats:
    def __init__(self, window_size: int = 16, z_frac_bits: int = 8) -> None:
        if window_size < 2:
            raise ValueError("window_size must be at least 2")
        self.window_size = window_size
        self.z_frac_bits = z_frac_bits
        self.samples: Deque[int] = deque(maxlen=window_size)
        self.total = 0
        self.total_sq = 0

    def update(self, sample: int) -> tuple[int, int, int, int, bool]:
        if len(self.samples) == self.window_size:
            old = self.samples[0]
            self.total -= old
            self.total_sq -= old * old
        self.samples.append(sample)
        self.total += sample
        self.total_sq += sample * sample

        count = len(self.samples)
        # Python // floors negatives, while SystemVerilog division truncates toward zero.
        mean = int(self.total / count)
        second_moment = self.total_sq // count
        variance = max(0, second_moment - mean * mean)
        stddev = isqrt(variance)
        zscore_q = int(((sample - mean) << self.z_frac_bits) / stddev) if stddev else 0
        return mean, variance, stddev, zscore_q, count == self.window_size


class StatArbEngine:
    def __init__(
        self,
        symbol_a: int = 1,
        symbol_b: int = 2,
        beta_q16: int = 1 << 16,
        window_size: int = 16,
        z_frac_bits: int = 8,
        entry_z_x100: int = 200,
    ) -> None:
        self.symbol_a = symbol_a
        self.symbol_b = symbol_b
        self.beta_q16 = beta_q16
        self.z_frac_bits = z_frac_bits
        self.entry_threshold_q = entry_z_x100 * (1 << z_frac_bits) // 100
        self.books = {symbol_a: TopOfBook.empty(), symbol_b: TopOfBook.empty()}
        self.stats = RollingStats(window_size, z_frac_bits)

    def process(self, message: MarketMessage) -> Optional[EngineOutput]:
        if message.symbol_id not in self.books:
            return None
        self.books[message.symbol_id].update(message)

        book_a = self.books[self.symbol_a]
        book_b = self.books[self.symbol_b]
        if not (book_a.complete and book_b.complete):
            return None

        beta_mid_b = (book_b.midpoint * self.beta_q16) >> 16
        spread = book_a.midpoint - beta_mid_b
        mean, variance, stddev, zscore_q, valid = self.stats.update(spread)
        if not valid:
            return None

        if zscore_q >= self.entry_threshold_q:
            signal = Signal.SHORT
        elif zscore_q <= -self.entry_threshold_q:
            signal = Signal.LONG
        else:
            signal = Signal.FLAT

        return EngineOutput(
            spread=spread,
            mean=mean,
            variance=variance,
            stddev=stddev,
            zscore_q=zscore_q,
            signal=signal,
            sample_count=len(self.stats.samples),
        )
