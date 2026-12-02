# cournotsphere (Python)

```
pip install .            # from this folder;  pip install .[frame] adds pandas
```

```python
from cournotsphere import floor_test, band_test, sphere_test

# Cost-floor test: HHI 0.26, elasticity at most 0.25, marginal cost at least 20% of price
floor_test(hhi=0.26, elasticity=0.25, cost_ratio=0.2)
# {'bound': 0.2789, 'required_elasticity': 0.3486, 'reject': True, 'direction': 'more competitive'}

# Band test: five sellers, demand slope 1, marginal cost between 8 and 12, tolerance 5
band_test(price=40, quantity=60, hhi=0.26, n=5, cost_low=8, cost_high=12, slope=1, tol=5)
# result 'fail', direction 'less competitive', min_gain 92.99, max_gain 196.0

band_test(price=18, quantity=82, hhi=0.26, n=5, cost_low=8, cost_high=12, slope=1, tol=5)
# result 'fail', direction 'more competitive'

# The HHI matters: total sales are at the Cournot level, but sales are unequal
band_test(price=25, quantity=75, hhi=0.21, n=5, cost_low=10, cost_high=10, slope=1, tol=1)
# result 'fail', direction 'undetermined'; with use_hhi=False the result is 'unresolved'

# Level of costs unknown: smallest cost difference between sellers consistent with Cournot
from cournotsphere import min_cost_gap
min_cost_gap(quantity=100, hhi=0.26, n=5, slope=1)
# {'gap': 22.36, 'simple_bound': 21.91, 'width': 22.36}; reject Cournot if costs differ by less

# A whole table (column names or constants)
sphere_test(df, hhi="h", price="p", quantity="q", n=5, cost_low="lo", cost_high="hi", slope=1, tol=5)
```

For buyers of a homogeneous good, see the "Buyers" section of `../README.md`: for
example, five buyers with marginal value 100, purchase price 55, total purchases 45, and
supply slope 1 give `band_test(price=100, quantity=45, hhi=0.2, n=5, cost_low=55,
cost_high=55, slope=1, tol=1)`, which fails in the "less competitive" direction.

`help(cournotsphere)`, `help(floor_test)` and `help(band_test)` document every argument
and returned value. Other functions: `smallest_largest_share(hhi)`,
`largest_share_bound(hhi, n)`, `quantity_interval(quantity, hhi, n)`.

Tests: `python tests/test_core.py` (or `pytest tests`).
