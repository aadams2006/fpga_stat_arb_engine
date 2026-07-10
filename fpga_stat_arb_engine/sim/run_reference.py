"""Run the reference engine over a generated feed and print signal events."""
from __future__ import annotations

import argparse
from generate_market_data import generate_feed
from reference_model import Signal, StatArbEngine


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--events", type=int, default=2_000)
    parser.add_argument("--window", type=int, default=16)
    parser.add_argument("--entry-z", type=float, default=2.0)
    args = parser.parse_args()

    engine = StatArbEngine(window_size=args.window, entry_z_x100=round(args.entry_z * 100))
    outputs = 0
    actionable = 0
    for index, message in enumerate(generate_feed(args.events)):
        result = engine.process(message)
        if result is None:
            continue
        outputs += 1
        if result.signal != Signal.FLAT:
            actionable += 1
            print(
                f"event={index:5d} spread={result.spread:4d} mean={result.mean:4d} "
                f"z={result.zscore_q / 256:6.2f} signal={result.signal.name}"
            )
    print(f"valid outputs={outputs}, actionable signals={actionable}")


if __name__ == "__main__":
    main()
