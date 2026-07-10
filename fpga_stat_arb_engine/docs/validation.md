# Validation status

Validated in the generated project environment:

- Python 3.13 reference model imports successfully.
- Five unit tests pass.
- Market-message packing round-trips correctly.
- Bid/ask updates, executions, and cancellations behave as expected.
- Rolling-window replacement and integer statistics are tested.
- A deterministic 100-message CSV feed is included.
- A 200,000-message Python reference benchmark completed at approximately 200,788 messages/second in the generation environment.

The software benchmark is not an FPGA performance result. RTL compilation, simulation, synthesis, place-and-route, timing closure, and board measurements require an HDL toolchain such as Icarus Verilog/Verilator and AMD Vivado. The repository includes commands and CI configuration for those steps, but no unmeasured hardware metric should be placed on a résumé.
