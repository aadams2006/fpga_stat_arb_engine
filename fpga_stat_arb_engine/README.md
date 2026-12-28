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
