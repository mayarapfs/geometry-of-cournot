# What is machine-checked, and what is not

80 theorems in four files, compiled with Lean 4.36.0 and Mathlib v4.36.0. No `sorry`; every
theorem depends only on `propext`, `Classical.choice` and `Quot.sound` (see
`axioms_report.txt`, produced by `./check_axioms.sh`).

- `CournotGeometry/Basic.lean` (36 theorems, November 22-23, 2026): the identities and
  inequalities behind each proposition.
- `CournotGeometry/Attainment.lean` (21 theorems, November 24 and December 2, 2026): the bounds are
  attained, the converse directions, the zero-price region and the shutdown case, the
  direction of a failure, the test with an unknown level of costs, buyers, and the
  ad valorem first-order condition.
- `CournotGeometry/Subset.lean` (3 theorems, November 24 and December 2, 2026): the cost-floor and
  cost-dispersion conditions for a subset of the sellers in a market.
- `CournotGeometry/InverseBounds.lean` (20 theorems, December 5, 2026): the test read
  backwards (Section `sec:inverse`): the HHI ceiling for shares within a spread, its
  attainment, the smallest band of marginal costs under Cournot, the conduct plane, and the
  accounting markup identities.

Proposition numbers are those of the draft of November 23, 2026; Proposition `prop:inverse`
was added on December 5, 2026.

| Result in the paper | Lean theorems | Still not formalized |
|---|---|---|
| Prop. `prop:sphere` (HHI is a radius) | `hhi_radius`, `sum_sq_centered`, `hhi_ge_inv_card` | none |
| Prop. `prop:support` (boundary and support) | `hhi_support`; **new** `boundary_attained` | none |
| Lemma `lem:capped` (capped sums) | `capped_sum`, `extremal_attains` | none |
| Prop. `prop:largest` (largest share) | `exists_share_ge_hhi`, `exists_share_ge_closed_form`, `share_le_upper`, `share_le_upper_sqrt`; **new** `smin_solves`, `smin_range`, `smin_attained`, `smax_attained` (December 2: the upper bound is attained with nonnegative shares), `quantity_range_attained` | the equality case of s_min(H) >= H (equality iff 1/H is an integer); checked numerically |
| Prop. `prop:cap` (cap on shares) | `hhi_le_of_cap`, `exists_share_gt_cap`, `extremal_attains` | none |
| Prop. `prop:nocost` (no cost information) | `rationalize_any` | none |
| Prop. `prop:test` (cost-floor test) | `cournot_share_cap`, `cournot_markup_bound`, `cournot_cost_floor_test`, `cost_floor_sufficient`; **new** `cost_floor_converse`, `cournot_cost_floor_smin` (December 2: necessity in the form stated in the paper) | none |
| Prop. `prop:gains` (deviation gains) | `gain_le`, `gain_eq`, `sum_gains_identity`; **new** `best_response_trunc`, `shutdown_best_response`, `shutdown_gain` | the capacity `K` is assumed not to bind, as in the text |
| Direction of a failure (Section 4.2) | **new** `deviation_direction`, `conduct_direction` | none (the classification itself applies Prop. `prop:lower` to one-sided intervals) |
| Prop. `prop:lower` (lower bound on the gain) | `box_total`, `box_sum_sq`, `sum_sq_ge`, `box_intermediate`, `extremal_attains` | convexity of the gain in own quantity outside the region of Prop. `prop:gains` (used to say that the admissible quantities form an interval) |
| Prop. `prop:upper` (upper bound on the gain) | `quantity_range`, `convex_le_max_endpoints`; **new** `quantity_range_attained` | none beyond the convexity item above |
| Prop. `prop:permute` (reassignment) | `permute_invariant` | the statement about distributions |
| Prop. `prop:policy` (common cost changes) | `dispersion_identity`, `required_cost_change`, `required_cost_change_general` | none |
| Cor. `cor:advalorem` (ad valorem tax) | `centered_foc`, `ad_valorem_scaling`; **new** `advalorem_foc_optimal` | none |
| Prop. `prop:range` (costs at an unknown level) | `range_dispersion_bound`, `cournot_cost_range`; **new** `cournot_cost_range_hhi`, `quantities_in_interval`, `interval_rationalized`, `two_point_dispersion`; **new December 5** `sumsq_ceiling` (only the positions l = Q/n - kW/n and the interval with its bottom at zero need to be checked, for nonnegative quantities) | quantities are not required to be nonnegative in `interval_rationalized` |
| Prop. `prop:inverse` (smallest cost difference; December 5) | **new** `sumsq_ceiling`, `hhi_ceiling`, `hhi_ceiling_spread` (the ceiling H-bar(n, delta)); `range_dispersion_sharp`, `hhi_spread_sharp`, `int_mul_sub_le_half` (the bound with floor(n/2) ceil(n/2)); `two_point_attains`, `zero_floor_attains` (the ceiling is attained); `cournot_min_cost_range`, `cournot_cost_gap` (under Cournot) | solving the ceiling for delta to get the closed form Delta(n, H) (monotonicity step); checked numerically in `additional_analyses/inverse_bounds/code/00_checks.py` |
| Conduct plane and accounting markups (Section `sec:inverse`) | **new** `conduct_cost_gap_cv`, `conduct_cost_gap_pw`, `conduct_lerner_cv`, `conduct_lerner_pw`, `accounting_lerner`, `accounting_lerner_weighted`, `accounting_band` | none |
| Prop. `prop:subset` (a subset of sellers) | **new** `subset_cost_floor`, `subset_cost_range` | the exact interval characterization for the subset (same step as in Prop. `prop:range`); the remark that binding capacity leaves the cost-floor condition valid is argued in the text only |
| Buyers (Section 4.4) | **new** `buyer_payoff`, `buyer_gain_le` | none (the rest is the sellers' results under a change of notation) |
| Two firms (Section 2) | `two_firms_identified` | none |

## How the unformalized statements are checked

Numerically, in `code/06_checks.py` (distribution of a share against simulation; attainment
of the bounds by brute force), in the assertions inside `code/01_experiments.py` and
`code/10_maize.py` (no market that passes with firm-level data is ever rejected with
market-level data, and none that fails is certified), in
`packages/python/tests/test_core.py` (the exact smallest cost gap against brute force), and
in `additional_analyses/inverse_bounds/code/00_checks.py` (the closed form Delta(n, H) against
the paper's search over interval positions and against random share vectors).
These are tests on examples, not proofs.

## What a reader should and should not conclude

Lean checks that each theorem, as stated in the `.lean` files, follows from its
hypotheses. It does not check that the statements are the right formalization of the
paper's prose, that the paper's assumptions (linear demand at the observed point, the cost
function) fit a given market, or anything about the data and the code. The table above is
the place to compare each formal statement with the paper.

## In the paper

Appendix B of the paper has the same lists: Tables "Results verified in Lean" and "Results
of Section `sec:inverse` verified in Lean", and Table "Statements not verified in Lean", the
latter with the way each statement is checked. Two numerical checks
were added to `code/06_checks.py` on November 24, 2026 for that table: convexity of the
deviation gain in own quantity, and the equality case of the smallest largest share.

## Check of December 2, 2026

All three files were rebuilt from source against Mathlib v4.36.0 and `check_axioms.sh` was
run again: 60 theorems, no `sorry`, standard axioms only. Each Lean statement was read
against the proposition it supports in the current draft. Findings:

- Proposition numbers in four Lean comments were out of date after the paper was
  reorganized (the converse of the cost-floor test belongs to Proposition 6). Comments
  corrected; results outside Propositions 1 to 10 are now cited by label, not number, so
  later reordering does not make them stale. No statement changed.
- Proposition 3 claims the upper bound on the largest share is attained on the simplex.
  `quantity_range_attained` gave the division but did not assert nonnegative shares.
  `smax_attained` now does, for `1/n ≤ H ≤ 1`.
- Proposition 6 states necessity as `smin(H) ≤ η(1 − c/P)`. Lean had it in two equivalent
  forms (`cournot_cost_floor_test`, and `subset_cost_floor` with the subset equal to all
  sellers). `cournot_cost_floor_smin` now states it directly.
- The attainment theorems `smin_attained` and `cost_floor_converse` require `j < n`. When
  `H = 1/n` exactly the paper's `j = ⌊1/H⌋` equals `n`; the theorems apply with `j = n − 1`,
  at which the closed form takes the same value `1/n`. More generally, at `H = 1/j` the
  closed form is the same at `j` and `j − 1`.
- Two sanity checks of the toolchain: a false strengthening of `cournot_cost_range_hhi`
  (constant 3 in place of 2) is rejected by Lean, and `exists_share_ge_closed_form`
  instantiates correctly at three firms and `H = 0.38`.
- An independent replay of the compiled files with `leanchecker` could not be completed
  on this machine (it ran out of memory loading Mathlib).

## Check of December 5, 2026

`CournotGeometry/InverseBounds.lean` added (20 theorems), and the "positions" step of
Proposition `prop:range`, previously checked numerically only, is now `sumsq_ceiling`.
All four files were compiled against Mathlib v4.36.0: 80 theorems, no `sorry`, standard
axioms only (`axioms_report.txt`). The precompiled Mathlib download was not reachable from
the machine used, so for this check `import Mathlib` was replaced by the Mathlib modules the
proofs use (real square roots, floors, convexity, normed spaces, the big-operator order
lemmas, and `Mathlib.Tactic`), which avoids compiling all of Mathlib. The files in this
folder are unchanged and still `import Mathlib`; running `./check_axioms.sh` after
`lake exe cache get` repeats the check with the full import.

## Check of December 7, 2026

The four files were built again from scratch with Lean 4.36.0 and `./check_axioms.sh` was
run again: 80 theorems, no `sorry`, standard axioms only; the axioms report is identical to
the one of December 5. The statements in `InverseBounds.lean` were read against Section 8
of the paper. The closed form for the smallest spread (the inversion of the ceiling, which
is not formalized) was also checked against a constrained numerical minimization for three
to six firms, with no difference above 1e-12.
