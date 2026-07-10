# Test Results Index

## Results Directory Contents

All test results have been saved to: `results/`

### Log Files

| File | Description | Size | Key Metric |
|------|-------------|------|-----------|
| `01_unit_tests.log` | Pytest unit tests (5 tests) | ~2 KB | ✅ 5 passed in 0.13s |
| `02_reference_demo.log` | Reference model simulation (2k events) | ~150 KB | 222 actionable signals |
| `03_benchmark.log` | Performance benchmark (1M events) | ~0.5 KB | 132,741 msg/sec |
| `04_rtl_simulation.log` | Icarus Verilog RTL test | ~1 KB | ✅ Latency: 2-10 cycles |
| `sample_feed_2000_events.csv` | Market data (2,000 events) | ~45 KB | Deterministic test data |

### Reports

| File | Type | Content |
|------|------|---------|
| `TEST_RESULTS_SUMMARY.md` | Executive Report | Complete analysis of all tests |
| `INDEX.md` | This File | Quick reference guide |

---

## Quick Results

### Unit Tests
```
✅ 5 PASSED in 0.13 seconds
- test_message_pack_round_trip
- test_top_of_book_update_execute_cancel
- test_rolling_stats_fixed_window
- test_engine_emits_after_window_fills
- test_untracked_symbol_is_ignored
```

### Reference Model (2,000 events)
```
Valid outputs: 1,986
Actionable signals: 222 (11.2%)
- LONG signals: 111
- SHORT signals: 111
```

### Benchmark (1,000,000 events)
```
Throughput: 132,741 messages/second
Time: 7.53 seconds
Valid outputs: 999,986
```

### RTL Simulation
```
✅ SystemVerilog testbench PASSED
Signal latency: 2-10 cycles
z-score encoding: Q8.8 fixed-point
```

---

## View Specific Results

### To see unit test details:
```bash
cat results/01_unit_tests.log
```

### To see reference model output:
```bash
cat results/02_reference_demo.log | tail -50
```

### To see benchmark results:
```bash
cat results/03_benchmark.log
```

### To see RTL simulation output:
```bash
cat results/04_rtl_simulation.log
```

### To analyze market data:
```bash
head -20 results/sample_feed_2000_events.csv
```

---

## Test Coverage Summary

| Component | Tests | Status |
|-----------|-------|--------|
| Message Encoding | 1 | ✅ |
| Order Book Management | 1 | ✅ |
| Rolling Statistics | 1 | ✅ |
| Signal Generation | 1 | ✅ |
| Symbol Filtering | 1 | ✅ |
| Performance | 1 (1M events) | ✅ |
| RTL Verification | 1 (simulation) | ✅ |
| **TOTAL** | **7** | **✅** |

---

## Performance Metrics

### Python Reference Model
- Single-core throughput: **132,741 messages/second**
- Latency per message: **7.5 microseconds**
- Memory: Streaming (constant footprint)

### Projected FPGA Hardware (100 MHz clock)
- Estimated throughput: **100+ million messages/second**
- Pipeline latency: **2-10 clock cycles**
- Speedup vs. software: **>750x**

---

## File Organization

```
results/
├── 01_unit_tests.log              # Pytest output
├── 02_reference_demo.log          # Reference model sim (2k events)
├── 03_benchmark.log               # Performance test (1M events)
├── 04_rtl_simulation.log          # Icarus Verilog HDL sim
├── sample_feed_2000_events.csv    # Market data feed
├── TEST_RESULTS_SUMMARY.md        # Comprehensive report
└── INDEX.md                       # This file
```

---

## Next: Synthesis & Hardware Testing

To proceed to FPGA synthesis:

1. **Install Vivado** (free WebPACK edition available):
   - Download: https://www.xilinx.com/support/download.html
   - Install for 7-Series devices

2. **Run synthesis**:
   ```bash
   vivado -mode batch -source scripts/synth_vivado.tcl -tclargs xc7a35ticsg324-1L
   ```

3. **Analyze results**:
   - `build/timing_summary.rpt` - Max clock frequency
   - `build/utilization.rpt` - FPGA resource usage

---

## Timestamp

Generated: 2026-07-10
Test Suite Duration: ~9-10 seconds total
