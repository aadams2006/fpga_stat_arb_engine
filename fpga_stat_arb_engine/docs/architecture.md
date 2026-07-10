# Architecture

## Data path

```text
128-bit message stream
        |
        v
Field decode + symbol routing
        |
        +-------------------+
        |                   |
        v                   v
Top-of-book A          Top-of-book B
        |                   |
        +---------+---------+
                  v
       Midpoint + beta-adjusted spread
                  |
                  v
      Rolling sum / rolling sum of squares
                  |
                  v
       Mean, variance, integer square root
                  |
                  v
          Fixed-point z-score (Q8.8)
                  |
                  v
        LONG / FLAT / SHORT decision
```

## Numeric representation

- Prices and quantities are unsigned 32-bit integers.
- The hedge ratio is Q16.16 fixed point.
- Spread and mean are signed 32-bit integers.
- The z-score is signed Q8.8 by default, so `512` represents `+2.0`.
- Variance and sum-of-squares are integer approximations. The Python model mirrors RTL truncation.

## Latency semantics

The input stream is accepted whenever `s_valid` is asserted because `s_ready` is always high. A relevant message updates a book on one rising edge. The resulting spread is sampled into the statistics engine on the following rising edge. `latency_cycles` measures from accepted message to registered statistics output.

This MVP uses inferred division and a combinational integer square-root function. That is appropriate for correctness-first synthesis experiments, but a high-frequency production design should replace them with deeply pipelined divider and square-root units, or compare squared deviations against variance-scaled thresholds to avoid both operations.

## Scope limitations

This is not a complete exchange limit-order book. It tracks the best bid and best ask for two configured symbols. A production extension would add order IDs, price levels, packet protocol decoding, sequence-gap handling, replay, risk checks, and an outbound order-entry protocol.
