# FPGA-Accelerated Statistical Arbitrage Engine

A correctness-first, synthesizable SystemVerilog project that consumes a compact market-data stream, maintains top-of-book state for two symbols, computes a beta-adjusted pair spread, tracks rolling statistics, calculates a fixed-point z-score, and emits LONG/FLAT/SHORT signals.

> **Status:** working educational MVP. The Python reference model and automated tests run now. FPGA timing, resource utilization, and nanosecond latency must be measured from your own synthesis and board runs; no fabricated hardware metrics are claimed.

## What is implemented

- 128-bit binary market-message format
- Bid/ask update, cancel, and execution events
- Two independent top-of-book state machines
- Q16.16 hedge-ratio multiplication
- Rolling mean, variance, integer standard deviation, and Q8.8 z-score
- Configurable z-score entry threshold
- Cycle-tag propagation and latency reporting
- Python bit-packing and cycle-equivalent reference model
- Deterministic synthetic feed generator
- Pytest unit tests
- Self-contained SystemVerilog testbench
- Vivado batch-synthesis script

## Repository layout

```text
rtl/       synthesizable SystemVerilog
sim/       Python reference model and feed tools
tb/        SystemVerilog testbench
tests/     automated Python tests
scripts/   benchmark and Vivado synthesis scripts
docs/      architecture and design tradeoffs
```

## Run it

```bash
python -m pip install -r requirements.txt
make test
make feed
make demo
make benchmark
```

For RTL simulation with Icarus Verilog:

```bash
make sim
```

For Vivado synthesis:

```bash
mkdir -p build
vivado -mode batch -source scripts/synth_vivado.tcl -tclargs xc7a35ticsg324-1L
```

Then inspect:

- `build/timing_summary.rpt`
- `build/utilization.rpt`

## Message format

| Bits | Field |
|---:|---|
| 127:120 | message type |
| 119:104 | symbol ID |
| 103:72 | price in ticks |
| 71:40 | quantity |
| 39:8 | source timestamp or sequence tag |
| 7:0 | flags |

Message types are bid update, ask update, bid cancel, ask cancel, bid execution, and ask execution.

## Signal convention

| Value | Meaning |
|---:|---|
| `00` | FLAT |
| `01` | LONG spread: buy A / sell beta-adjusted B |
| `10` | SHORT spread: sell A / buy beta-adjusted B |

The default threshold is `|z| >= 2.0`. The z-score output uses Q8.8 fixed point, so divide the integer by 256 when displaying it.

## Honest résumé wording today

Until you synthesize and benchmark on a real target, use wording such as:

- Developed a synthesizable SystemVerilog statistical-arbitrage pipeline that maintains two-symbol top-of-book state and computes rolling fixed-point z-scores from streaming market updates.
- Built a Python reference model, packed-message generator, and automated tests to validate book updates, rolling-window behavior, and trading-signal logic.
- Implemented configurable Q16.16 hedge-ratio arithmetic and cycle-tag propagation for post-synthesis latency measurement.

After synthesis, replace generic wording with measured clock frequency, LUT/FF/BRAM utilization, initiation interval, and end-to-end cycle latency.

## Recommended next engineering steps

1. Replace inferred `/` and combinational square root with pipelined arithmetic IP or a squared-threshold formulation.
2. Add cocotb or Verilator differential testing against the Python model over 1M+ packed messages.
3. Add AXI-Stream wrappers and DMA/PCIe host integration.
4. Implement multi-level book state with order IDs and sequence-gap detection.
5. Run place-and-route on a specific board and publish reproducible timing/resource reports.

## License

MIT

## Convert Vivado reports into metrics

After synthesis, generate a compact JSON summary:

```bash
python scripts/parse_vivado_reports.py
cat build/metrics.json
```

Keep the raw reports in a release or benchmark artifact so every résumé metric remains reproducible.
