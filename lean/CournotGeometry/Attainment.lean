module
/-
  The Geometry of Cournot Competition — second file of machine-checked statements.

  `Basic.lean` contains the inequalities and identities of the paper.  This file adds
  the statements that say the bounds are *attained* (so the tests are sharp), the
  converse directions that assemble the "if and only if" statements, the region of
  zero price and the shutdown case in the deviation gain, the buyers' version, the
  direction of a failure, and the pieces of the test with an unknown level of costs.
-/
public import CournotGeometry.Basic

open Finset BigOperators

@[expose] public section

namespace CournotGeometry

/-! ### Proposition 3: the smallest largest share is attained -/

/-- The closed form `κ = (1 + √(((j+1)H − 1)/j)) / (j+1)` solves `j κ² + (1 − jκ)² = H`. -/
theorem smin_solves (j H : ℝ) (hj : 0 < j) (hH : 1 ≤ (j + 1) * H) :
    j * ((1 + Real.sqrt (((j + 1) * H - 1) / j)) / (j + 1)) ^ 2
      + (1 - j * ((1 + Real.sqrt (((j + 1) * H - 1) / j)) / (j + 1))) ^ 2 = H := by
  have hD : 0 ≤ ((j + 1) * H - 1) / j := div_nonneg (by linarith) hj.le
  have hr := Real.sq_sqrt hD
  set r := Real.sqrt (((j + 1) * H - 1) / j) with hrdef
  have hj1 : (j + 1) ≠ 0 := by positivity
  have hj0 : j ≠ 0 := hj.ne'
  have hr2 : j * r ^ 2 = (j + 1) * H - 1 := by
    rw [hr]; field_simp
  field_simp
  nlinarith [hr2]

/-- With `1/(j+1) ≤ H ≤ 1/j`, the closed form `κ` satisfies `0 ≤ 1 − jκ ≤ κ`. -/
theorem smin_range (j H : ℝ) (hj : 0 < j) (hH1 : 1 ≤ (j + 1) * H) (hH2 : j * H ≤ 1) :
    0 ≤ 1 - j * ((1 + Real.sqrt (((j + 1) * H - 1) / j)) / (j + 1))
      ∧ 1 - j * ((1 + Real.sqrt (((j + 1) * H - 1) / j)) / (j + 1))
          ≤ (1 + Real.sqrt (((j + 1) * H - 1) / j)) / (j + 1) := by
  have hD : 0 ≤ ((j + 1) * H - 1) / j := div_nonneg (by linarith) hj.le
  have hr := Real.sq_sqrt hD
  have hr0 := Real.sqrt_nonneg (((j + 1) * H - 1) / j)
  set r := Real.sqrt (((j + 1) * H - 1) / j) with hrdef
  have hj1 : (0 : ℝ) < j + 1 := by positivity
  have hr2 : j * r ^ 2 = (j + 1) * H - 1 := by
    rw [hr]; field_simp
  -- r ≤ 1/j, i.e. j r ≤ 1
  have hjr : j * r ≤ 1 := by
    by_contra hcon
    push Not at hcon
    have h1 : 1 < (j * r) ^ 2 := by nlinarith
    have h2 : (j * r) ^ 2 = j * ((j + 1) * H - 1) := by rw [← hr2]; ring
    nlinarith
  have hk : (1 + r) / (j + 1) * (j + 1) = 1 + r := by field_simp
  set κ := (1 + r) / (j + 1) with hκ
  constructor
  · nlinarith
  · nlinarith

/-- **Proposition 3, attainment.**  For `1/(j+1) ≤ H ≤ 1/j` and `j < n`, there are shares
of `n` firms, all between `0` and the closed form `κ`, that sum to one and have HHI `H`;
firms after the `(j+1)`-th sell nothing.  Hence the bound of `exists_share_ge_closed_form`
is the smallest possible largest share. -/
theorem smin_attained (n j : ℕ) (hj : 0 < j) (hjn : j < n) (H : ℝ)
    (hH1 : 1 ≤ ((j : ℝ) + 1) * H) (hH2 : (j : ℝ) * H ≤ 1) :
    ∃ s : ℕ → ℝ,
      (∀ i, 0 ≤ s i ∧ s i ≤ (1 + Real.sqrt ((((j : ℝ) + 1) * H - 1) / j)) / ((j : ℝ) + 1))
      ∧ (∀ i, j < i → s i = 0)
      ∧ ∑ i ∈ Finset.range n, s i = 1
      ∧ ∑ i ∈ Finset.range n, s i ^ 2 = H := by
  have hjR : (0 : ℝ) < j := by exact_mod_cast hj
  obtain ⟨h1, h2⟩ := smin_range (j : ℝ) H hjR hH1 hH2
  set κ := (1 + Real.sqrt ((((j : ℝ) + 1) * H - 1) / j)) / ((j : ℝ) + 1) with hκ
  have hκ0 : 0 ≤ κ := by linarith
  obtain ⟨hb, hs, hsq⟩ := extremal_attains n j hjn κ 1 hκ0 h1 h2
  refine ⟨extremal j κ 1, hb, ?_, hs, ?_⟩
  · intro i hi
    unfold extremal
    have h1' : ¬ i < j := by omega
    have h2' : ¬ i = j := by omega
    simp [h1', h2']
  · rw [hsq]
    exact smin_solves (j : ℝ) H hjR hH1

/-- **Proposition 2, boundary.**  If `1/(n−1) ≤ H ≤ 1` there is a division of sales among
`n ≥ 2` firms with HHI `H` in which the last firm sells nothing: for such `H` the sphere
reaches the boundary of the simplex.  (Stated with `j+2 ≤ n` and `1/(j+1) ≤ H ≤ 1/j`;
for `n ≥ 3` every `H ∈ [1/(n−1), 1]` satisfies this for some `0 < j ≤ n−2`.
For `n = 2`, the boundary is `(1, 0)` up to relabeling.) -/
theorem boundary_attained (n j : ℕ) (hj : 0 < j) (hjn : j + 2 ≤ n) (H : ℝ)
    (hH1 : 1 ≤ ((j : ℝ) + 1) * H) (hH2 : (j : ℝ) * H ≤ 1) :
    ∃ s : ℕ → ℝ, (∀ i, 0 ≤ s i) ∧ s (n - 1) = 0
      ∧ ∑ i ∈ Finset.range n, s i = 1 ∧ ∑ i ∈ Finset.range n, s i ^ 2 = H := by
  obtain ⟨s, hb, hz, hs, hsq⟩ := smin_attained n j hj (by omega) H hH1 hH2
  exact ⟨s, fun i => (hb i).1, hz (n - 1) (by omega), hs, hsq⟩

/-! ### Proposition 6: the converse of the cost-floor test -/

/-- **Proposition 6, converse.**  If the smallest largest share consistent with the HHI is
no larger than the Cournot cap `(P − c)/(BQ)`, then there are quantities with the observed
total and the observed HHI, and marginal costs no lower than the floor `c`, that satisfy
every firm's Cournot first-order condition. -/
theorem cost_floor_converse (n j : ℕ) (hj : 0 < j) (hjn : j < n) (H P B c Q : ℝ)
    (hB : 0 < B) (hQ : 0 < Q)
    (hH1 : 1 ≤ ((j : ℝ) + 1) * H) (hH2 : (j : ℝ) * H ≤ 1)
    (htest : (1 + Real.sqrt ((((j : ℝ) + 1) * H - 1) / j)) / ((j : ℝ) + 1)
        ≤ (P - c) / (B * Q)) :
    ∃ q mc : ℕ → ℝ, (∀ i, 0 ≤ q i)
      ∧ ∑ i ∈ Finset.range n, q i = Q
      ∧ ∑ i ∈ Finset.range n, q i ^ 2 = Q ^ 2 * H
      ∧ (∀ i, P - B * q i = mc i) ∧ ∀ i, c ≤ mc i := by
  obtain ⟨s, hb, _, hs, hsq⟩ := smin_attained n j hj hjn H hH1 hH2
  refine ⟨fun i => Q * s i, fun i => P - B * (Q * s i), ?_, ?_, ?_, fun _ => rfl, ?_⟩
  · intro i; exact mul_nonneg hQ.le (hb i).1
  · rw [← Finset.mul_sum, hs, mul_one]
  · have : ∀ i ∈ Finset.range n, (Q * s i) ^ 2 = Q ^ 2 * s i ^ 2 := fun i _ => by ring
    rw [Finset.sum_congr rfl this, ← Finset.mul_sum, hsq]
  · intro i
    have h1 : s i ≤ (P - c) / (B * Q) := le_trans (hb i).2 htest
    have hBQ : 0 < B * Q := mul_pos hB hQ
    have h2 : s i * (B * Q) ≤ P - c := by
      rwa [le_div_iff₀ hBQ] at h1
    show c ≤ P - B * (Q * s i)
    nlinarith

/-! ### Propositions 3 and 9: the largest quantity is attained -/

/-- One firm at `c + m t` and `m` firms at `c − t`. -/
noncomputable def oneLarge (m : ℕ) (c t : ℝ) (i : ℕ) : ℝ :=
  if i = 0 then c + m * t else c - t

theorem oneLarge_sum (m : ℕ) (c t : ℝ) (g : ℝ → ℝ) :
    ∑ i ∈ Finset.range (m + 1), g (oneLarge m c t i) = g (c + m * t) + m * g (c - t) := by
  rw [Finset.sum_range_succ']
  have : ∀ i ∈ Finset.range m, g (oneLarge m c t (i + 1)) = g (c - t) := by
    intro i _; simp [oneLarge]
  rw [Finset.sum_congr rfl this]
  simp [oneLarge]
  ring

/-- **Attainment of the largest quantity.**  Among `n = m+1` firms with average sales `c`
and dispersion `Σ (q_i − c)² = R²`, the division with one large firm and `m` equal small
ones has total `n c`, the required dispersion, and puts the large firm at distance
`R √(m/(m+1))` from the average — the bound of `quantity_range` (and, in shares, of
`share_le_upper`).  The same division reflected (`t < 0`) gives the smallest quantity. -/
theorem quantity_range_attained (m : ℕ) (hm : 0 < m) (c R : ℝ) :
    ∃ q : ℕ → ℝ, ∑ i ∈ Finset.range (m + 1), q i = ((m : ℝ) + 1) * c
      ∧ ∑ i ∈ Finset.range (m + 1), (q i - c) ^ 2 = R ^ 2
      ∧ (q 0 - c) ^ 2 = (m : ℝ) / ((m : ℝ) + 1) * R ^ 2
      ∧ ∀ i, 0 < i → q i = c - R / Real.sqrt ((m : ℝ) * ((m : ℝ) + 1)) := by
  have hmR : (0 : ℝ) < m := by exact_mod_cast hm
  have hpos : (0 : ℝ) < (m : ℝ) * ((m : ℝ) + 1) := by positivity
  have hsq := Real.sq_sqrt hpos.le
  have hsp : 0 < Real.sqrt ((m : ℝ) * ((m : ℝ) + 1)) := Real.sqrt_pos.mpr hpos
  set r := Real.sqrt ((m : ℝ) * ((m : ℝ) + 1)) with hr
  have ht : (R / r) ^ 2 * ((m : ℝ) * ((m : ℝ) + 1)) = R ^ 2 := by
    rw [div_pow, hsq]; field_simp
  refine ⟨oneLarge m c (R / r), ?_, ?_, ?_, ?_⟩
  · have := oneLarge_sum m c (R / r) (fun x => x)
    beta_reduce at this
    rw [this]; ring
  · have := oneLarge_sum m c (R / r) (fun x => (x - c) ^ 2)
    beta_reduce at this
    rw [this]
    nlinarith [ht]
  · simp only [oneLarge, ite_true]
    have hr0 : r ≠ 0 := hsp.ne'
    have hm1 : ((m : ℝ) + 1) ≠ 0 := by positivity
    rw [← ht]
    field_simp
    ring
  · intro i hi
    have : ¬ i = 0 := by omega
    simp [oneLarge, this]

/-- **Proposition 3, attainment of the upper bound.**  For `n = m + 1 ≥ 2` firms and
`1/n ≤ H ≤ 1`, there are nonnegative shares that sum to one, have HHI `H`, and in which
the first firm holds `(1 + √((n−1)(nH−1)))/n`, the bound of `share_le_upper_sqrt`; the
other firms split the rest equally.  Hence that bound is the largest possible share. -/
theorem smax_attained (m : ℕ) (hm : 0 < m) (H : ℝ)
    (hH1 : 1 ≤ ((m : ℝ) + 1) * H) (hH2 : H ≤ 1) :
    ∃ s : ℕ → ℝ, (∀ i, 0 ≤ s i)
      ∧ ∑ i ∈ Finset.range (m + 1), s i = 1
      ∧ ∑ i ∈ Finset.range (m + 1), s i ^ 2 = H
      ∧ s 0 = (1 + Real.sqrt ((m : ℝ) * (((m : ℝ) + 1) * H - 1))) / ((m : ℝ) + 1) := by
  have hmR : (0 : ℝ) < m := by exact_mod_cast hm
  have hn : (0 : ℝ) < (m : ℝ) + 1 := by positivity
  have hx : 0 ≤ (m : ℝ) * (((m : ℝ) + 1) * H - 1) := by nlinarith
  have hsq := Real.sq_sqrt hx
  have hr0 : 0 ≤ Real.sqrt ((m : ℝ) * (((m : ℝ) + 1) * H - 1)) := Real.sqrt_nonneg _
  have hrm : Real.sqrt ((m : ℝ) * (((m : ℝ) + 1) * H - 1)) ≤ m := by
    rw [Real.sqrt_le_left hmR.le]
    nlinarith
  set r := Real.sqrt ((m : ℝ) * (((m : ℝ) + 1) * H - 1)) with hr
  have hmne : (m : ℝ) ≠ 0 := hmR.ne'
  have hnne : ((m : ℝ) + 1) ≠ 0 := hn.ne'
  refine ⟨oneLarge m (1 / ((m : ℝ) + 1)) (r / ((m : ℝ) * ((m : ℝ) + 1))), ?_, ?_, ?_, ?_⟩
  · intro i
    by_cases hi : i = 0
    · simp only [oneLarge, hi, ite_true]
      have : 0 ≤ (m : ℝ) * (r / ((m : ℝ) * ((m : ℝ) + 1))) := by positivity
      have : 0 ≤ 1 / ((m : ℝ) + 1) := by positivity
      linarith
    · simp only [oneLarge, hi, ite_false]
      rw [sub_nonneg, div_le_div_iff₀ (by positivity) hn]
      nlinarith
  · have := oneLarge_sum m (1 / ((m : ℝ) + 1)) (r / ((m : ℝ) * ((m : ℝ) + 1))) (fun x => x)
    beta_reduce at this
    rw [this]; field_simp; ring
  · have := oneLarge_sum m (1 / ((m : ℝ) + 1)) (r / ((m : ℝ) * ((m : ℝ) + 1))) (fun x => x ^ 2)
    beta_reduce at this
    rw [this]
    field_simp
    nlinarith [hsq]
  · simp only [oneLarge, ite_true]
    field_simp

/-! ### Proposition 7: the region of zero price and the shutdown case -/

/-- Profit when the price cannot be negative: demand is `max (A − B(R+y), 0)`. -/
noncomputable def profitTrunc (A B c d R y : ℝ) : ℝ :=
  y * max (A - B * (R + y)) 0 - c * y - d * y ^ 2 / 2

/-- Where the price is positive, the two profit functions agree. -/
theorem profitTrunc_eq (A B c d R y : ℝ) (h : 0 ≤ A - B * (R + y)) :
    profitTrunc A B c d R y = profit A B c d R y := by
  unfold profitTrunc profit; rw [max_eq_left h]

/-- **Proposition 7, zero-price region.**  Suppose `c ≥ 0` and `A − c − B R ≥ 0` (which
holds when `P ≥ c`).  Then the interior best response `y* = (A − c − BR)/(2B + d)` is
nonnegative, the price at `y*` is nonnegative, and no nonnegative quantity — including
those that drive the price to zero — earns more than `y*`.  The deviation gain under the
truncated demand is therefore the quadratic of `gain_eq`. -/
theorem best_response_trunc (A B c d R : ℝ) (hB : 0 < B) (hd : 0 ≤ d) (hc : 0 ≤ c)
    (hA : 0 ≤ A - c - B * R) :
    0 ≤ (A - c - B * R) / (2 * B + d)
      ∧ 0 ≤ A - B * (R + (A - c - B * R) / (2 * B + d))
      ∧ ∀ y, 0 ≤ y →
          profitTrunc A B c d R y ≤ profitTrunc A B c d R ((A - c - B * R) / (2 * B + d)) := by
  have h2 : 0 < 2 * B + d := by linarith
  set ys := (A - c - B * R) / (2 * B + d) with hys
  have hys0 : 0 ≤ ys := div_nonneg hA h2.le
  have hmul : ys * (2 * B + d) = A - c - B * R := by rw [hys]; field_simp
  have hprice : 0 ≤ A - B * (R + ys) := by nlinarith
  refine ⟨hys0, hprice, ?_⟩
  intro y hy
  rw [profitTrunc_eq A B c d R ys hprice]
  have hstar : profit A B c d R ys = (2 * B + d) * ys ^ 2 / 2 := by
    unfold profit; nlinarith [hmul]
  by_cases hp : 0 ≤ A - B * (R + y)
  · rw [profitTrunc_eq A B c d R y hp]
    have h1 := gain_le A B c d R ys y hB hd
    have h3 : A - B * (R + ys) - c - (B + d) * ys = 0 := by nlinarith [hmul]
    rw [h3] at h1
    simp at h1
    linarith
  · push Not at hp
    unfold profitTrunc
    rw [max_eq_right hp.le, hstar]
    have : 0 ≤ (2 * B + d) * ys ^ 2 / 2 := by positivity
    nlinarith [mul_nonneg hc hy, mul_nonneg hd (sq_nonneg y)]

/-- **Shutdown.**  If `A − c − B R ≤ 0` (the price would be below the cost intercept even
if the firm sold nothing) and `c ≥ 0`, no nonnegative quantity earns a positive profit, so
the best response is to sell nothing. -/
theorem shutdown_best_response (A B c d R y : ℝ) (hB : 0 < B) (hd : 0 ≤ d) (hc : 0 ≤ c)
    (hA : A - c - B * R ≤ 0) (hy : 0 ≤ y) :
    profitTrunc A B c d R y ≤ profitTrunc A B c d R 0 := by
  have h0 : profitTrunc A B c d R 0 = 0 := by unfold profitTrunc; ring
  rw [h0]
  unfold profitTrunc
  rcases le_total 0 (A - B * (R + y)) with hp | hp
  · rw [max_eq_left hp]
    nlinarith [mul_nonneg hy hy, mul_nonneg hB.le (sq_nonneg y), mul_nonneg hd (sq_nonneg y),
      mul_nonneg hy (neg_nonneg.mpr hA)]
  · rw [max_eq_right hp]
    nlinarith [mul_nonneg hc hy, mul_nonneg hd (sq_nonneg y)]

/-- In the shutdown case the gain from the best deviation is minus the current profit,
`(c − P) q + d q²/2` with `P = A − B(R+q)`. -/
theorem shutdown_gain (A B c d R q : ℝ) :
    profit A B c d R 0 - profit A B c d R q
      = (c - (A - B * (R + q))) * q + d * q ^ 2 / 2 := by
  unfold profit; ring

/-! ### The direction of a failure -/

/-- The best response lies below the firm's quantity exactly when `(B+d) q > P − c`: a firm
that sells more than the Cournot quantity gains by selling less, and conversely. -/
theorem deviation_direction (A B c d R q : ℝ) (hB : 0 < B) (hd : 0 ≤ d) :
    (A - c - B * R) / (2 * B + d) - q
      = (A - B * (R + q) - c - (B + d) * q) / (2 * B + d) := by
  have h2 : (2 * B + d) ≠ 0 := by positivity
  field_simp
  ring

/-- If the quantity is rationalized by the conduct coefficient `lam`, i.e.
`P − c = (lam B + d) q`, then the firm sells more than its Cournot quantity
(`(B+d) q > P − c`) exactly when `lam < 1`, and less exactly when `lam > 1`. -/
theorem conduct_direction (P B c d lam q : ℝ) (hB : 0 < B) (hq : 0 < q)
    (hfoc : P - c = (lam * B + d) * q) :
    (P - c < (B + d) * q ↔ lam < 1) ∧ ((B + d) * q < P - c ↔ 1 < lam) := by
  have hBq : 0 < B * q := mul_pos hB hq
  have key : (B + d) * q - (P - c) = (1 - lam) * (B * q) := by rw [hfoc]; ring
  constructor
  · constructor
    · intro h
      by_contra hcon; push Not at hcon
      nlinarith [mul_nonneg (sub_nonneg.mpr hcon) hBq.le]
    · intro h
      nlinarith [mul_pos (sub_pos.mpr h) hBq]
  · constructor
    · intro h
      by_contra hcon; push Not at hcon
      nlinarith [mul_nonneg (sub_nonneg.mpr hcon) hBq.le]
    · intro h
      nlinarith [mul_pos (sub_pos.mpr h) hBq]

/-! ### Section 4.3: costs in a band at an unknown level -/

variable {ι : Type*} [Fintype ι]

omit [Fintype ι] in
/-- Under the first-order conditions `P − a_i = k q_i` with `k > 0`, costs in a band of
width `w` put all quantities in an interval of width `w/k`. -/
theorem quantities_in_interval (P k a₀ w : ℝ) (hk : 0 < k) (a q : ι → ℝ)
    (hfoc : ∀ i, P - a i = k * q i) (hlo : ∀ i, a₀ ≤ a i) (hhi : ∀ i, a i ≤ a₀ + w) (i : ι) :
    (P - a₀ - w) / k ≤ q i ∧ q i ≤ (P - a₀ - w) / k + w / k := by
  have h := hfoc i
  constructor
  · rw [div_le_iff₀ hk]; nlinarith [hhi i]
  · rw [← add_div, le_div_iff₀ hk]; nlinarith [hlo i]

omit [Fintype ι] in
/-- Conversely, quantities in an interval of width `W` are rationalized by costs in a band
of width `k W`. -/
theorem interval_rationalized (P k l W : ℝ) (hk : 0 ≤ k) (q : ι → ℝ)
    (hl : ∀ i, l ≤ q i) (hu : ∀ i, q i ≤ l + W) :
    ∃ a : ι → ℝ, (∀ i, P - a i = k * q i)
      ∧ (∀ i, P - k * (l + W) ≤ a i) ∧ ∀ i, a i ≤ P - k * (l + W) + k * W := by
  refine ⟨fun i => P - k * q i, fun i => by ring, fun i => ?_, fun i => ?_⟩
  · show P - k * (l + W) ≤ P - k * q i
    nlinarith [mul_le_mul_of_nonneg_left (hu i) hk]
  · show P - k * q i ≤ P - k * (l + W) + k * W
    nlinarith [mul_le_mul_of_nonneg_left (hl i) hk]

/-- **Proposition 10 in terms of the HHI** (equation `eq:costrange`).  If the Cournot
first-order conditions hold with costs in a band of width `w`, then
`w ≥ 2 k Q √((H − 1/n)/n)`, where `k = B + d`, `Q` is total sales and `H` the HHI. -/
theorem cournot_cost_range_hhi (P k a₀ w Q H : ℝ) (hk : 0 < k) (hQ : 0 < Q) (hw : 0 ≤ w)
    (hn : 0 < Fintype.card ι) (a q : ι → ℝ)
    (hfoc : ∀ i, P - a i = k * q i)
    (hlo : ∀ i, a₀ ≤ a i) (hhi : ∀ i, a i ≤ a₀ + w)
    (hsum : ∑ i, q i = Q) (hH : ∑ i, q i ^ 2 = Q ^ 2 * H) :
    2 * k * Q * Real.sqrt ((H - 1 / (Fintype.card ι : ℝ)) / (Fintype.card ι : ℝ)) ≤ w := by
  have hnR : (0 : ℝ) < Fintype.card ι := by exact_mod_cast hn
  have h := cournot_cost_range P k a₀ w a q hfoc hlo hhi
  rw [sum_sq_centered q hn, hsum, hH] at h
  have hkQ : 0 < 2 * k * Q := by positivity
  have hs : Real.sqrt ((H - 1 / (Fintype.card ι : ℝ)) / (Fintype.card ι : ℝ))
      ≤ w / (2 * k * Q) := by
    rw [Real.sqrt_le_iff]
    refine ⟨by positivity, ?_⟩
    rw [div_pow, div_le_div_iff₀ hnR (by positivity)]
    have e : Q ^ 2 * H - Q ^ 2 / (Fintype.card ι : ℝ)
        = Q ^ 2 * (H - 1 / (Fintype.card ι : ℝ)) := by ring
    rw [e] at h
    nlinarith [h]
  calc 2 * k * Q * Real.sqrt ((H - 1 / (Fintype.card ι : ℝ)) / (Fintype.card ι : ℝ))
      ≤ 2 * k * Q * (w / (2 * k * Q)) := mul_le_mul_of_nonneg_left hs hkQ.le
    _ = w := by field_simp

/-- **Sharpness of `eq:costrange`.**  With the firms in a set `S` at `l + W` and the others
at `l`, the dispersion of sales is `W² |S| (n − |S|) / n`.  With half of the firms in `S`
this is `n W² / 4`, the bound of `range_dispersion_bound`. -/
theorem two_point_dispersion [DecidableEq ι] (S : Finset ι) (l W : ℝ)
    (hn : 0 < Fintype.card ι) :
    ∑ i, ((if i ∈ S then l + W else l)
        - (∑ j, (if j ∈ S then l + W else l)) / (Fintype.card ι : ℝ)) ^ 2
      = W ^ 2 * (S.card : ℝ) * ((Fintype.card ι : ℝ) - S.card) / (Fintype.card ι : ℝ) := by
  have hnR : (Fintype.card ι : ℝ) ≠ 0 := by positivity
  have hq : ∀ i : ι, (if i ∈ S then l + W else l) = l + W * (if i ∈ S then (1 : ℝ) else 0) := by
    intro i; split_ifs <;> ring
  have hb : ∑ i : ι, (if i ∈ S then (1 : ℝ) else 0) = S.card := by
    simp
  have h1 : ∑ i : ι, (if i ∈ S then l + W else l) = (Fintype.card ι : ℝ) * l + W * S.card := by
    simp_rw [hq]
    rw [Finset.sum_add_distrib, ← Finset.mul_sum, hb]
    simp
  have h2 : ∑ i : ι, (if i ∈ S then l + W else l) ^ 2
      = (Fintype.card ι : ℝ) * l ^ 2 + (2 * l * W + W ^ 2) * S.card := by
    have : ∀ i : ι, (if i ∈ S then l + W else l) ^ 2
        = l ^ 2 + (2 * l * W + W ^ 2) * (if i ∈ S then (1 : ℝ) else 0) := by
      intro i; split_ifs <;> ring
    simp_rw [this]
    rw [Finset.sum_add_distrib, ← Finset.mul_sum, hb]
    simp
  rw [sum_sq_centered _ hn, h1, h2]
  field_simp
  ring

/-! ### Section 4.4: buyers -/

/-- A buyer who purchases `y` when the others purchase `R`, values the good at
`b y − d y²/2`, and pays the price `W₀ + S (R + y)` per unit, has the payoff of a seller
facing demand intercept `b − W₀`, demand slope `S`, and cost `d y²/2`. -/
theorem buyer_payoff (b W₀ S d R y : ℝ) :
    b * y - d * y ^ 2 / 2 - y * (W₀ + S * (R + y)) = profit (b - W₀) S 0 d R y := by
  unfold profit; ring

/-- **Buyers' deviation gain.**  With `W = W₀ + S (R + q)` the price paid at the observed
outcome, no deviation raises the buyer's payoff by more than
`(b − W − (S + d) q)² / (2 (2S + d))`. -/
theorem buyer_gain_le (b W₀ S d R q y : ℝ) (hS : 0 < S) (hd : 0 ≤ d) :
    (b * y - d * y ^ 2 / 2 - y * (W₀ + S * (R + y)))
      - (b * q - d * q ^ 2 / 2 - q * (W₀ + S * (R + q)))
      ≤ (b - (W₀ + S * (R + q)) - (S + d) * q) ^ 2 / (2 * (2 * S + d)) := by
  rw [buyer_payoff, buyer_payoff]
  have h := gain_le (b - W₀) S 0 d R q y hS hd
  have e : b - W₀ - S * (R + q) - 0 - (S + d) * q = b - (W₀ + S * (R + q)) - (S + d) * q := by
    ring
  rw [e] at h
  exact h

/-! ### Corollary (ad valorem tax): the first-order condition is sufficient -/

/-- A seller that pays an ad valorem tax at rate `t` keeps `P/(1+t)` per unit.  If
`P − (1+t) a = B q` at the observed outcome, with `P = A − B (R + q)`, then no other
quantity earns more: the first-order condition used in the corollary characterizes the
best response. -/
theorem advalorem_foc_optimal (A B a t R q y : ℝ) (hB : 0 < B) (ht : 0 < 1 + t)
    (hfoc : A - B * (R + q) - (1 + t) * a = B * q) :
    y * (A - B * (R + y)) / (1 + t) - a * y ≤ q * (A - B * (R + q)) / (1 + t) - a * q := by
  have h := gain_le A B ((1 + t) * a) 0 R q y hB le_rfl
  have e : A - B * (R + q) - (1 + t) * a - (B + 0) * q = 0 := by linarith
  rw [e] at h
  simp at h
  unfold profit at h
  have hy : y * (A - B * (R + y)) / (1 + t) - a * y
      = (y * (A - B * (R + y)) - (1 + t) * a * y) / (1 + t) := by field_simp
  have hq' : q * (A - B * (R + q)) / (1 + t) - a * q
      = (q * (A - B * (R + q)) - (1 + t) * a * q) / (1 + t) := by field_simp
  rw [hy, hq']
  apply div_le_div_of_nonneg_right _ ht.le
  linarith

end CournotGeometry
