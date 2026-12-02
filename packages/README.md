# cournotsphere

Software for the tests in "The Geometry of Cournot Competition": does a market's price,
total sales, number of sellers, and Herfindahl index (HHI) fit Cournot competition?

| Folder | Language | Install |
|---|---|---|
| `python/` | Python 3.8+ (no dependencies; pandas optional) | `pip install ./python` |
| `R/cournotsphere/` | R (base only) | `install.packages("R/cournotsphere", repos = NULL, type = "source")` |
| `stata/` | Stata 14+ | copy `cournotsphere.ado` and `cournotsphere.sthlp` to your PERSONAL ado folder, or `adopath + "…/packages/stata"` |

The three implement the same three calculations with the same conventions.

**Cost-floor test** (`floor_test`; Stata `cournotsphere floor`). Inputs: the HHI, an upper
bound on the absolute demand elasticity, and optionally a floor on marginal cost as a
fraction of price. Cournot is rejected if the elasticity is below
`smallest_largest_share(HHI) / (1 - cost_ratio)`. A rejection is always in the more
competitive direction: some seller sells more than a Cournot best response. The test
cannot detect collusion.

**Band test** (`band_test`; Stata `cournotsphere band`). Inputs: price, total sales, number
of sellers, HHI, the slope of inverse demand (or the elasticity), a band for marginal
cost, and a tolerance in profit units. Output: `fail`, `certified`, or `unresolved`; for
failures the direction (`more competitive`, `less competitive`, `both`, `undetermined`);
and the smallest and largest possible value of the largest deviation gain.

Conventions: HHI on the 0-1 scale; elasticity entered as a positive number; seller i has
marginal cost a_i + d q_i with a_i in [cost_low, cost_high]; demand is treated as linear
at the observed outcome; sellers are not capacity constrained (with binding capacity, the
gains from selling more are overstated).

**Smallest cost difference** (`min_cost_gap`; Stata `cournotsphere gap`). For markets
where the level of costs is unknown. Inputs: total sales, number of sellers, HHI, and the
slope of inverse demand. Output: the smallest difference in marginal cost between sellers
that is consistent with Cournot. Cournot is rejected if costs are known to differ by less.
A rejection of this kind has no direction. This is the version used for the Kenyan maize
markets in the paper.

## Buyers

The same functions apply to buyers that compete in quantities for a homogeneous good
(Section 4.4 of the paper). Use the buyers' shares of purchases for the HHI, total
purchases for the quantity, and the slope of inverse supply for the slope. With `W` the
price of the good and buyers' marginal values between `v_low` and `v_high`:

- **Band test:** enter `price = v_high`, `cost_low = W`, `cost_high = W + (v_high - v_low)`,
  and `slope =` the slope of supply. A failure labelled "less competitive" means that at
  every division some buyer would gain by buying more, as when buyers hold down the
  price they pay; "more competitive" means some buyer would gain by buying less.
- **Smallest difference in marginal values:** `min_cost_gap` with the slope of supply.
- **Ceiling on marginal value:** Cournot is rejected if `smallest_largest_share(hhi)`
  exceeds `elasticity_of_supply * (v_high / W - 1)`. `floor_test` is written for sellers
  and does not take these inputs directly.

## Status

`test_cases.csv` holds 300 markets with the Python results. The Python package passes its
own tests against brute force (`python python/tests/test_core.py`). The R and Stata code
are line-by-line ports that have not been executed: neither R nor Stata was available
where they were written. Each ships with a script that checks it against
`test_cases.csv`; run these before relying on the ports.

- R: `Rscript R/test_cases.R`
- Stata: `do stata/cournotsphere_test.do`

The name `cournotsphere` is provisional.
