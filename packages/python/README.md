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

`help(cournotsphere)`, `help(floor_test)` and `help(band_test)` document every argument
and returned value. Other functions: `smallest_largest_share(hhi)`,
`largest_share_bound(hhi, n)`, `quantity_interval(quantity, hhi, n)`.

## Differentiated products and labor markets (`cournotsphere.differentiated`)

```python
from cournotsphere import (group_params, group_hhi_bounds, group_test, polytope_hhi_bounds,
                           min_cost_range, revenue_share_test, min_share_spread, conduct_index,
                           payroll_group_bounds, max_wedge_gap, coordination_weight_bounds)

# Four brands in two pairs (Appendix H): p_i = 2.70 - 0.5 Q - 0.5 Q_k - q_i, cost floor $1, Q = 1
t, A = group_params(intercept=2.70, g=0.5, h=0.5, d=1.0, cost_floor=1.0, quantity=1.0)   # (3.0, 1.2)
group_hhi_bounds([(2, t, 0.5, A), (2, t, 0.5, A)])               # pair totals unobserved: upper 0.2956
group_hhi_bounds([(2, t, 0.5, A)] * 2, shares=[0.59, 0.41])       # pair totals observed: upper 0.2903
group_test(0.30, [(2, t, 0.5, A)] * 2)                            # reject: HHI too high

# Any linear substitution pattern or common ownership, M = B + Omega o B' (small n, exact)
M = [[4, 1, .5, .5], [1, 4, .5, .5], [.5, .5, 4, 1], [.5, .5, 1, 4]]
polytope_hhi_bounds(M, b=[1.7] * 4)                               # lower 0.25, upper 0.2956
min_cost_range(hhi=0.29, quantity=1.0, M=M)                       # range 0.60, one low-cost brand per pair

# Owner revenue shares under CES demand
revenue_share_test(revenue_hhi=0.30, n_owners=4, sigma=5, epsilon=1, cost_ratio=0.56)   # ceiling 0.28, reject

# Labor: conduct index from the payroll or employment HHI and the mean markdown (Section 5)
conduct_index(hhi=0.46, mean_markdown=1.66, psi=1.009, n=3, a_bound=0.14)
# y (0 Cournot hiring, 1 joint hiring), a = psi*y (the differentiated-Cournot reading), the
# Cournot mean markdown, and the smallest markdown spread the model allows

# Group payroll totals: sharp bounds on each group's wedge, and the largest wedge gap
payroll_group_bounds(hhi=0.29, totals=[.5, .5], counts=[2, 2], a=0.2, b=0.8)
max_wedge_gap(hhi=0.29, totals=[.5, .5], counts=[2, 2], b=0.8)
```

`group_hhi_bounds` and `polytope_hhi_bounds` return sharp intervals in the closure of
the simplex. `polytope_hhi_bounds` enumerates vertices and is limited to eight products;
`min_cost_range` enumerates subsets and is limited to sixteen.

Tests: `python tests/test_core.py` and `python tests/test_differentiated.py` (or `pytest tests`).
The second checks the paper's worked examples and compares every function with brute force.
