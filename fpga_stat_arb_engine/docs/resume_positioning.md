# Résumé positioning

## Accurate bullets before hardware synthesis

**FPGA Statistical Arbitrage Engine | SystemVerilog, Python, Fixed-Point DSP**

- Developed a synthesizable SystemVerilog pipeline that maintains two-symbol top-of-book state and computes a beta-adjusted statistical-arbitrage spread from streaming 128-bit market messages.
- Implemented rolling fixed-point mean, variance, integer standard deviation, and Q8.8 z-score calculations with configurable signal thresholds and cycle-tag propagation.
- Built a Python reference model, deterministic market-feed generator, and automated tests covering message packing, book updates, rolling-window behavior, and trading decisions.

## Template after you obtain real FPGA results

Replace every bracketed field with a measured value from synthesis or board testing:

- Synthesized the design at **[FMAX] MHz** on **[FPGA/PART]**, sustaining an initiation interval of **[II] cycle(s)** and **[THROUGHPUT] million messages/second**.
- Achieved **[LATENCY] cycles / [NANOSECONDS] ns** from accepted market update to registered signal while using **[LUTS] LUTs, [FFS] flip-flops, [BRAM] BRAM tiles, and [DSPS] DSP blocks**.
- Differentially verified **[MESSAGE COUNT]** packed market events against the Python model with **[ERROR COUNT] mismatches**.

Do not use the second set until the figures are reproducible from checked-in reports or scripts.
