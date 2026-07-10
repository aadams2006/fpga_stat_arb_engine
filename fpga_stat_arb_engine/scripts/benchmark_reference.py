"""Benchmark only the Python reference model; this is not an FPGA throughput claim."""
from __future__ import annotations

import argparse
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "sim"))

from generate_market_data import generate_feed  # noqa: E402
from reference_model import StatArbEngine  # noqa: E402


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--events", type=int, default=1_000_000)
    args = parser.parse_args()

    engine = StatArbEngine()
    start = time.perf_counter()
    outputs = sum(engine.process(msg) is not None for msg in generate_feed(args.events))
    elapsed = time.perf_counter() - start
    rate = args.events / elapsed
    print(f"processed_messages={args.events}")
    print(f"valid_outputs={outputs}")
    print(f"elapsed_seconds={elapsed:.6f}")
    print(f"python_reference_messages_per_second={rate:,.0f}")
    print("NOTE: This measures Python software only, not synthesized RTL.")


if __name__ == "__main__":
    main()
