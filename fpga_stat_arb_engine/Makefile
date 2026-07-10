PYTHON ?= python3

.PHONY: test feed demo benchmark sim lint clean

test:
	$(PYTHON) -m pytest -q

feed:
	cd sim && $(PYTHON) generate_market_data.py --events 2000 --output sample_feed.csv

demo:
	cd sim && $(PYTHON) run_reference.py --events 2000

benchmark:
	$(PYTHON) scripts/benchmark_reference.py --events 1000000

sim:
	@command -v iverilog >/dev/null || (echo "iverilog is required for RTL simulation" && exit 1)
	mkdir -p build
	iverilog -g2012 -o build/fpga_stat_arb_tb \
		rtl/market_msg_pkg.sv rtl/top_of_book.sv rtl/pair_spread.sv \
		rtl/rolling_stats.sv rtl/signal_engine.sv rtl/fpga_stat_arb_top.sv \
		tb/fpga_stat_arb_top_tb.sv
	vvp build/fpga_stat_arb_tb

clean:
	rm -rf build .pytest_cache tests/__pycache__ sim/__pycache__ scripts/__pycache__
