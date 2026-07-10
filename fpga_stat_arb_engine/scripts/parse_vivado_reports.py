"""Extract a small, résumé-friendly metrics summary from Vivado text reports."""
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path


def first_match(text: str, patterns: list[str]) -> str | None:
    for pattern in patterns:
        match = re.search(pattern, text, flags=re.MULTILINE)
        if match:
            return match.group(1).strip()
    return None


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--timing", type=Path, default=Path("build/timing_summary.rpt"))
    parser.add_argument("--utilization", type=Path, default=Path("build/utilization.rpt"))
    parser.add_argument("--output", type=Path, default=Path("build/metrics.json"))
    args = parser.parse_args()

    timing = args.timing.read_text(errors="replace")
    utilization = args.utilization.read_text(errors="replace")

    metrics = {
        "worst_negative_slack_ns": first_match(timing, [r"WNS\(ns\)\s+TNS\(ns\).*?\n\s*([-+]?\d+(?:\.\d+)?)"]),
        "slice_luts": first_match(utilization, [r"\|\s*Slice LUTs\s*\|\s*([\d,]+)"]),
        "slice_registers": first_match(utilization, [r"\|\s*Slice Registers\s*\|\s*([\d,]+)"]),
        "block_ram_tiles": first_match(utilization, [r"\|\s*Block RAM Tile\s*\|\s*([\d.]+)"]),
        "dsp_blocks": first_match(utilization, [r"\|\s*DSPs\s*\|\s*([\d,]+)"]),
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(metrics, indent=2) + "\n")
    print(json.dumps(metrics, indent=2))


if __name__ == "__main__":
    main()
