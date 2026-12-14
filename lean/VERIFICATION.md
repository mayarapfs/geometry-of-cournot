# The Geometry of Cournot Competition • verification record

December 13, 2026 • Master manuscript `paper/geometry_of_cournot_2026-12-13.tex`

The fresh build checks 90 named theorems. The original 80 declarations and proof bodies match the working Dropbox snapshot after ignoring comments and whitespace. Four more proofs come from the handoff. Six additional proofs appear in Applications.lean. The script regenerates Axioms.lean and axioms_report.txt. It rejects unknown axioms, duplicate names, missing outputs and unexpected output. The line numbers below refer to this release.

## Scope of the results

- **Costs and equilibrium.** Propositions 6, 10 and 11 distinguish necessity, first-order rationalization and global best responses. Under truncated demand an unrestricted negative intercept can make producing at zero price profitable. For example, take P(Q)=max(3−Q,0), Q=2.5, H=1/2, n=2, d=0.25 and K=10. The first-order conditions require intercepts −1.0625. Both firms sell 1.25 and earn 1.7578125, but a deviation to 4.25 earns 2.2578125. This is a counterexample to the unrestricted equilibrium converse, even when capacity is slack. The revised statement concerns the equalities.
- **Sharpness.** For positive spread, the ceiling, feasible candidate formulas and interpolation are checked. The equivalence explicitly assumes a feasible candidate attaining a bound on both families. The manuscript selects the maximum and inverts it. The zero-spread theorem treats the lower endpoint without dividing by the spread.
- **Boundary conditions.** Pairwise identities apply to firms satisfying equalities. The inactive proxy is an existence construction. The buyer bound becomes exact for a feasible unconstrained optimizer. Tax scaling is multiplicative and permits zero baseline dispersion.
- **What remains analytic.** Selection and inversion of the ceiling, floor-index substitutions and edge constructions, the reciprocal-integer equality criterion, convexity of the full gain function, assembly of the gain extrema, constrained endpoint feasibility, disclosure projection, the distributional reassignment argument, and economic conditions guaranteeing global optimality. The appendix distinguishes these steps from numerical checks. No empirical program was rerun as part of the proof build.

## Theorem map

### Basic.lean · 36

| Line | Theorem | Scope in the manuscript |
|---:|---|---|
| 33 | `sum_sq_centered` | Centered second moment, with positive firm count. |
| 48 | `hhi_radius` | Exact HHI decomposition. |
| 55 | `hhi_ge_inv_card` | Lower HHI bound from unit sum. |
| 63 | `hhi_support` | Cauchy bound on any supporting set. Apply to positive shares. |
| 79 | `exists_share_ge_hhi` | Witness for max share ≥ H. |
| 92 | `share_le_upper` | Squared upper bound on each share. |
| 113 | `share_le_upper_sqrt` | Explicit upper bound. |
| 129 | `capped_sum` | Capped inequality for every integer, including negative m. |
| 156 | `hhi_le_of_cap` | Cap bound for any integer. Choose the floor in prose. |
| 170 | `exists_share_gt_cap` | Contrapositive witness for cap violation. |
| 180 | `box_sum_sq` | Shifted square bound, algebraically equivalent to the box expression. |
| 203 | `rationalize_any` | Set d=0. Substitution only, as in the proposition. |
| 210 | `cournot_share_cap` | Quantity cap under all-firm FOCs. Divide by BQ. |
| 217 | `cournot_markup_bound` | Weighted necessary inequality from equality FOCs. |
| 227 | `cournot_cost_floor_test` | Cap inequality for normalized quantities. Requires all-firm FOCs. |
| 242 | `cost_floor_sufficient` | Constructs costs for given capped quantities. |
| 254 | `gain_le` | Quadratic upper bound for untruncated profit. |
| 263 | `gain_eq` | Quadratic equality at the unconstrained optimizer. |
| 274 | `sum_gains_identity` | Sum of squared residuals. Substitute a=P−c and k=B+d, then divide. |
| 288 | `box_total` | Necessary total in the box. |
| 296 | `sum_sq_ge` | Lower second moment at fixed total. |
| 306 | `box_intermediate` | Existence of every intermediate second moment in the same box. |
| 363 | `quantity_range` | Squared version of the quantity range. |
| 396 | `convex_le_max_endpoints` | Requires convexity as a hypothesis. |
| 405 | `permute_invariant` | Preserves total and second moment. No probability statement. |
| 411 | `dispersion_identity` | Squared dispersion identity conditional on common-slope FOCs. |
| 431 | `required_cost_change` | Reverse triangle inequality in a normed space. Use Euclidean norm. |
| 442 | `exists_share_ge_closed_form` | Lower witness for any admissible j. The floor selection is external. |
| 479 | `extremal_sum` | Summation helper for the cap construction. |
| 503 | `extremal_attains` | Feasible unshifted extremizer for m&lt;n. Shift and handle m=n separately. |
| 519 | `two_firms_identified` | Identification up to swapping, given both moments. |
| 534 | `centered_foc` | Centered identity with multiplier m=1+t. |
| 553 | `ad_valorem_scaling` | The cross-multiplied coordinate rule feeds tax_radius_scaling. |
| 571 | `required_cost_change_general` | Reverse triangle inequality with different nonnegative slopes. |
| 581 | `range_dispersion_bound` | Midpoint bound on centered squares. |
| 616 | `cournot_cost_range` | Squared cost-band inequality under all-firm FOCs. |

### Attainment.lean · 21

| Line | Theorem | Scope in the manuscript |
|---:|---|---|
| 22 | `smin_solves` | Quadratic identity for the lower endpoint. |
| 36 | `smin_range` | Bounds on the remainder, equivalent to the displayed range for positive j. |
| 64 | `smin_attained` | Requires j&lt;n. At H=1/n take j=n−1 in the weak hypotheses. |
| 90 | `boundary_attained` | Requires j+2≤n. Covers n≥3 with an appropriate j. The n=2 case needs (1,0). |
| 103 | `cost_floor_converse` | Constructs quantities and FOC costs. Use j=n−1 at equality. No optimization claim. |
| 132 | `oneLarge_sum` | Summation helper for one exceptional firm. |
| 146 | `quantity_range_attained` | Signed R gives both constructions. The theorem omits membership in [0,K]. |
| 180 | `smax_attained` | Upper share attainment including nonnegativity for n=m+1≥2. |
| 225 | `profitTrunc_eq` | Truncated and linear profits coincide at nonnegative raw price. |
| 234 | `best_response_trunc` | Global optimum over y≥0. Only weak price positivity follows. |
| 266 | `shutdown_best_response` | Zero is optimal when the numerator is nonpositive. |
| 281 | `shutdown_gain` | Linear-price identity. Substitute observed truncated price separately if raw price is negative. |
| 290 | `deviation_direction` | Unconstrained change in output, before clipping. |
| 300 | `conduct_direction` | Sign equivalences conditional on positive output and the conduct FOC. |
| 326 | `quantities_in_interval` | Maps a cost band into an interval. Its lower endpoint can be negative. |
| 337 | `interval_rationalized` | Constructs real intercepts satisfying FOCs. No sign or optimality guarantee. |
| 350 | `cournot_cost_range_hhi` | Exact displayed necessary inequality under all-firm FOCs. |
| 376 | `two_point_dispersion` | Dispersion identity for two levels. Specialize to an even split. |
| 407 | `buyer_payoff` | Exact payoff identity for affine inverse supply. |
| 414 | `buyer_gain_le` | Upper bound for every deviation under affine inverse supply. See buyer_gain_attained. |
| 431 | `advalorem_foc_optimal` | FOC implies optimality for untruncated affine demand and positive tax factor. |

### Subset.lean · 3

| Line | Theorem | Scope in the manuscript |
|---:|---|---|
| 23 | `subset_cost_floor` | Subset quantity bound before division by market Q. |
| 47 | `subset_cost_range` | Subset inequality only. Exact interval equivalence requires further argument. |
| 60 | `cournot_cost_floor_smin` | Full-market normalized floor inequality under all-firm FOCs. |

### InverseBounds.lean · 24

| Line | Theorem | Scope in the manuscript |
|---:|---|---|
| 42 | `int_mul_sub_le_half` | Integer maximum attained at floor(n/2). |
| 68 | `chord_core` | Chord inequality for the quadratic between transitions. |
| 85 | `centered_from_floor` | Translation identity for centered dispersion. |
| 101 | `floor_box_bound` | Shifted box bound with integer m. |
| 116 | `range_dispersion_sharp` | Positive width and a supplied integer upper bound K. |
| 170 | `hhi_spread_sharp` | Sharp coefficient for positive spread without imposing nonnegativity. |
| 195 | `sumsq_ceiling` | Upper bound given domination of both candidate families, W>0. |
| 325 | `hhi_ceiling` | Unit-sum specialization for a supplied interval, δ>0. |
| 336 | `hhi_ceiling_spread` | Derives the interval from pairwise differences, δ>0. |
| 355 | `two_point_attains` | Moment identities for the proposed shares. See two_point_feasible for the feasibility restrictions. |
| 384 | `zero_floor_attains` | Full zero-floor construction for m&lt;n under the floor inequalities. |
| 395 | `two_point_feasible` | Adds nonnegativity and all pairwise spread inequalities to the two-level moments under kδ≤1 and δ≥0. |
| 415 | `hhi_intermediate_spread` | From any feasible allocation, realizes every H between 1/n and its HHI inside the same spread bound. Uses the interval starting at the minimum share. |
| 435 | `hhi_feasible_iff_of_ceiling_witness` | For δ>0, given a feasible maximizer and a ceiling dominating both candidate families, H is feasible iff H≤B for H≥1/n. Selection of the maximizing branch is analytic. |
| 456 | `cournot_foc_cost_band_witness` | Assigns real costs satisfying the equalities with all ordered cost gaps ≤ρP. Does not impose a cost floor or global optimality. |
| 475 | `cournot_min_cost_range` | Ceiling necessity for positive band width given FOCs and candidate bounds. See foc_band_iff_spread for the fixed-share converse. |
| 515 | `cournot_cost_gap` | Pairwise normalized gap under FOC equality for both firms. |
| 529 | `conduct_cost_gap_cv` | Pairwise scaling conditional on the lower conduct branch. |
| 540 | `conduct_cost_gap_pw` | Pairwise scaling conditional on the upper conduct branch. |
| 549 | `conduct_lerner_cv` | Weighted Lerner identity from normalized lower-branch FOCs. |
| 558 | `conduct_lerner_pw` | Weighted Lerner identity from upper-branch FOCs and unit sum. |
| 571 | `accounting_lerner` | Firm identity given γ times AVC and nonzero price. |
| 577 | `accounting_lerner_weighted` | Weighted algebra for arbitrary unit-sum weights. See accounting_totals for the revenue cancellation. |
| 586 | `accounting_band` | Band with nonnegative lower elasticity and nonnegative minimum variable share. |

### Applications.lean · 6

| Line | Theorem | Scope in the manuscript |
|---:|---|---|
| 12 | `zero_spread_hhi` | Unit sum and zero spread imply every share equals 1/n and HHI equals 1/n. Uniform shares give the converse directly. |
| 34 | `foc_band_iff_spread` | For P,η positive and fixed shares, existence of unrestricted FOC costs with ordered gaps ≤ρP is equivalent to all share gaps ≤ηρ. Includes ρ=0. |
| 48 | `inactive_band_proxy` | Given a positive-output firm, positive slope, active equalities, shutdown inequalities and a cost band, produces equality proxies in the same band preserving all active intercepts. |
| 67 | `tax_radius_scaling` | Derives the cross-multiplied radius law from the coordinate identity and nonnegative Euclidean radii. Allows zero radii. |
| 77 | `accounting_totals` | Aggregates firm margins using positive firm revenues and common elasticity. The economic relation between marginal and average cost is assumed. |
| 94 | `buyer_gain_attained` | Given the affine-supply optimizer inside [0,K], a feasible deviation achieves the upper bound. Strict concavity gives necessity on paper. |

