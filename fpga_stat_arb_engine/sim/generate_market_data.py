"""Generate a deterministic synthetic two-asset market feed."""
from __future__ import annotations

import argparse
import csv
import random
from pathlib import Path

from reference_model import MarketMessage, MessageType


def generate_feed(events: int, seed: int = 7):
    rng = random.Random(seed)
    mid_b = 10_000
    residual = 0
    seq = 0

    # Seed both sides of both books.
    for symbol, mid in ((1, mid_b), (2, mid_b)):
        yield MarketMessage(MessageType.BID_UPDATE, symbol, mid - 1, 100, seq)
        seq += 1
        yield MarketMessage(MessageType.ASK_UPDATE, symbol, mid + 1, 100, seq)
        seq += 1

    for index in range(events):
        mid_b += rng.choice((-1, 0, 0, 0, 1))
        residual += rng.choice((-1, 0, 0, 1))
        residual = max(-12, min(12, residual))
        if index and index % 250 == 0:
            residual += rng.choice((-18, 18))

        mid_a = mid_b + residual
        symbol = 1 if index % 2 == 0 else 2
        mid = mid_a if symbol == 1 else mid_b
        side = MessageType.BID_UPDATE if (index // 2) % 2 == 0 else MessageType.ASK_UPDATE
        price = mid - 1 if side == MessageType.BID_UPDATE else mid + 1
        yield MarketMessage(side, symbol, price, rng.randint(50, 250), seq)
        seq += 1


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--events", type=int, default=2_000)
    parser.add_argument("--seed", type=int, default=7)
    parser.add_argument("--output", type=Path, default=Path("sim/sample_feed.csv"))
    args = parser.parse_args()

    args.output.parent.mkdir(parents=True, exist_ok=True)
    with args.output.open("w", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(["msg_type", "symbol_id", "price_ticks", "quantity", "source_timestamp", "packed_hex"])
        for msg in generate_feed(args.events, args.seed):
            writer.writerow([
                int(msg.msg_type), msg.symbol_id, msg.price_ticks, msg.quantity,
                msg.source_timestamp, f"{msg.pack():032x}",
            ])
    print(f"wrote {args.output}")


if __name__ == "__main__":
    main()
