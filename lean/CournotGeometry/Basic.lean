module
/-
  The Geometry of Cournot Competition — machine-checked proofs.

  Notation.  `ι` indexes the firms of one market, `n = Fintype.card ι`.
  `q i` is firm i's quantity, `s i` its share, `Q = ∑ q i` total sales and
  `H = ∑ s i ^ 2` the Herfindahl-Hirschman index.
-/
public import Mathlib.Algebra.BigOperators.Field
public import Mathlib.Analysis.Convex.Jensen
public import Mathlib.Analysis.Normed.Module.Basic
public import Mathlib.Analysis.Real.Sqrt
public import Mathlib.Algebra.Order.BigOperators.Ring.Finset
public import Mathlib.Tactic.FieldSimp
public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.LinearCombination
public import Mathlib.Tactic.NormNum
public import Mathlib.Tactic.Positivity
public import Mathlib.Tactic.Push
public import Mathlib.Tactic.Ring

open Finset

@[expose] public section

namespace CournotGeometry

variable {ι : Type*} [Fintype ι]

/-! ## 1. The geometry of concentration -/

/-- Sum of squared deviations from the mean. -/
theorem sum_sq_centered (q : ι → ℝ) (hn : 0 < Fintype.card ι) :
    ∑ i, (q i - (∑ j, q j) / (Fintype.card ι : ℝ)) ^ 2
      = ∑ i, q i ^ 2 - (∑ j, q j) ^ 2 / (Fintype.card ι : ℝ) := by
  have hn' : (Fintype.card ι : ℝ) ≠ 0 := by positivity
  set Q := ∑ j, q j with hQ
  have h1 : ∑ i, (q i - Q / (Fintype.card ι : ℝ)) ^ 2
      = ∑ i, (q i ^ 2 - 2 * (Q / (Fintype.card ι : ℝ)) * q i + (Q / (Fintype.card ι : ℝ)) ^ 2) := by
    apply Finset.sum_congr rfl; intro i _; ring
  rw [h1, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum, ← hQ,
    Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  field_simp
  ring

/-- **Proposition 1 (HHI is a radius).**  For shares that sum to one,
`H = 1/n + ‖s - u‖²`, where `u` is the vector of equal shares. -/
theorem hhi_radius (s : ι → ℝ) (hs : ∑ i, s i = 1) (hn : 0 < Fintype.card ι) :
    ∑ i, s i ^ 2 = 1 / (Fintype.card ι : ℝ) + ∑ i, (s i - 1 / (Fintype.card ι : ℝ)) ^ 2 := by
  have h := sum_sq_centered s hn
  rw [hs] at h
  rw [h]; ring

/-- Equal shares minimise HHI: `H ≥ 1/n`. -/
theorem hhi_ge_inv_card (s : ι → ℝ) (hs : ∑ i, s i = 1) (hn : 0 < Fintype.card ι) :
    1 / (Fintype.card ι : ℝ) ≤ ∑ i, s i ^ 2 := by
  rw [hhi_radius s hs hn]
  have : 0 ≤ ∑ i, (s i - 1 / (Fintype.card ι : ℝ)) ^ 2 := Finset.sum_nonneg (fun i _ => sq_nonneg _)
  linarith

/-- **Proposition 2 (support).**  If the firms with positive sales are contained in a
set of `k` firms, then `H ≥ 1/k`.  Equivalently at least `1/H` firms are active. -/
theorem hhi_support (s : ι → ℝ) (hs : ∑ i, s i = 1) (A : Finset ι)
    (hA : ∀ i, i ∉ A → s i = 0) :
    1 ≤ (A.card : ℝ) * ∑ i, s i ^ 2 := by
  classical
  have hsum : ∑ i ∈ A, s i = 1 := by
    rw [← hs]
    exact Finset.sum_subset (Finset.subset_univ A) (fun i _ hi => hA i hi)
  have hsq : ∑ i ∈ A, s i ^ 2 = ∑ i, s i ^ 2 := by
    apply Finset.sum_subset (Finset.subset_univ A)
    intro i _ hi; rw [hA i hi]; ring
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq A (fun _ => (1 : ℝ)) s
  simp only [one_mul, one_pow, Finset.sum_const, nsmul_eq_mul, mul_one] at hcs
  rw [hsum, hsq] at hcs
  linarith

/-- **Proposition 3(i).**  Some firm has a share of at least `H`. -/
theorem exists_share_ge_hhi [Nonempty ι] (s : ι → ℝ) (h0 : ∀ i, 0 ≤ s i) (hs : ∑ i, s i = 1) :
    ∃ i, ∑ j, s j ^ 2 ≤ s i := by
  obtain ⟨i, _, hi⟩ := Finset.exists_max_image Finset.univ s Finset.univ_nonempty
  refine ⟨i, ?_⟩
  calc ∑ j, s j ^ 2 ≤ ∑ j, s i * s j := by
        apply Finset.sum_le_sum; intro j _
        have := hi j (Finset.mem_univ j)
        nlinarith [h0 j]
    _ = s i := by rw [← Finset.mul_sum, hs, mul_one]

/-- **Proposition 3(ii).**  No firm's share exceeds
`U(H,n) = (1 + √((n-1)(nH-1)))/n`.  Stated without the square root:
`(n s_i - 1)² ≤ (n-1)(nH-1)`. -/
theorem share_le_upper (s : ι → ℝ) (hs : ∑ i, s i = 1) (i : ι) :
    ((Fintype.card ι : ℝ) * s i - 1) ^ 2
      ≤ ((Fintype.card ι : ℝ) - 1) * ((Fintype.card ι : ℝ) * ∑ j, s j ^ 2 - 1) := by
  classical
  have hsplit : ∑ j, s j = s i + ∑ j ∈ Finset.univ.erase i, s j := by
    rw [Finset.add_sum_erase _ _ (Finset.mem_univ i)]
  have hsplit2 : ∑ j, s j ^ 2 = s i ^ 2 + ∑ j ∈ Finset.univ.erase i, s j ^ 2 := by
    rw [Finset.add_sum_erase _ (fun j => s j ^ 2) (Finset.mem_univ i)]
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ.erase i) (fun _ => (1 : ℝ)) s
  simp only [one_mul, one_pow, Finset.sum_const, nsmul_eq_mul, mul_one] at hcs
  have hcard : ((Finset.univ.erase i).card : ℝ) = (Fintype.card ι : ℝ) - 1 := by
    rw [Finset.card_erase_of_mem (Finset.mem_univ i), Finset.card_univ]
    have : 1 ≤ Fintype.card ι := Fintype.card_pos_iff.mpr ⟨i⟩
    push_cast [Nat.cast_sub this]; ring
  rw [hcard] at hcs
  have h1 : ∑ j ∈ Finset.univ.erase i, s j = 1 - s i := by linarith
  rw [h1] at hcs
  rw [hsplit2]
  nlinarith

/-- With the square root: `s_i ≤ (1 + √((n-1)(nH-1)))/n`. -/
theorem share_le_upper_sqrt (s : ι → ℝ) (hs : ∑ i, s i = 1) (i : ι) :
    s i ≤ (1 + Real.sqrt (((Fintype.card ι : ℝ) - 1) * ((Fintype.card ι : ℝ) * ∑ j, s j ^ 2 - 1)))
        / (Fintype.card ι : ℝ) := by
  have hn : (0 : ℝ) < Fintype.card ι := by
    have : 0 < Fintype.card ι := Fintype.card_pos_iff.mpr ⟨i⟩
    exact_mod_cast this
  have h := share_le_upper s hs i
  have h2 : (Fintype.card ι : ℝ) * s i - 1
      ≤ Real.sqrt (((Fintype.card ι : ℝ) - 1) * ((Fintype.card ι : ℝ) * ∑ j, s j ^ 2 - 1)) :=
    Real.le_sqrt_of_sq_le h
  rw [le_div_iff₀ hn]
  linarith

omit [Fintype ι] in
/-- **Lemma (capped sums).**  For numbers `x i ∈ [0, w]` with total `T` and any integer `m`,
`(T - m w)((m+1) w - T) ≤ ∑ x i (w - x i)`. -/
theorem capped_sum (S : Finset ι) (x : ι → ℝ) (w : ℝ)
    (h0 : ∀ i ∈ S, 0 ≤ x i) (hw : ∀ i ∈ S, x i ≤ w) (m : ℤ) :
    (∑ i ∈ S, x i - m * w) * ((m + 1) * w - ∑ i ∈ S, x i) ≤ ∑ i ∈ S, x i * (w - x i) := by
  classical
  induction S using Finset.induction_on generalizing m with
  | empty =>
    simp only [Finset.sum_empty]
    have hm : (0 : ℝ) ≤ (m : ℝ) * ((m : ℝ) + 1) := by
      have : (0 : ℤ) ≤ m * (m + 1) := by
        rcases le_or_gt 0 m with h | h <;> nlinarith
      exact_mod_cast this
    nlinarith [sq_nonneg w, mul_nonneg hm (sq_nonneg w)]
  | insert a S ha ih =>
    rw [Finset.sum_insert ha, Finset.sum_insert ha]
    have h0a := h0 a (Finset.mem_insert_self a S)
    have hwa := hw a (Finset.mem_insert_self a S)
    have h0' : ∀ i ∈ S, 0 ≤ x i := fun i hi => h0 i (Finset.mem_insert_of_mem hi)
    have hw' : ∀ i ∈ S, x i ≤ w := fun i hi => hw i (Finset.mem_insert_of_mem hi)
    have ih1 := ih h0' hw' m
    have ih2 := ih h0' hw' (m - 1)
    push_cast at ih2
    rcases le_total 0 (∑ i ∈ S, x i - m * w) with hu | hu
    · nlinarith
    · nlinarith

/-- **Proposition 4 (HHI under a cap on shares).**  If every share is at most `κ`, then for
every integer `m`, `H ≤ m κ² + (1 - m κ)²`.  The bound is tightest at `m = ⌊1/κ⌋`. -/
theorem hhi_le_of_cap (s : ι → ℝ) (κ : ℝ) (h0 : ∀ i, 0 ≤ s i) (hκ : ∀ i, s i ≤ κ)
    (hs : ∑ i, s i = 1) (m : ℤ) :
    ∑ i, s i ^ 2 ≤ m * κ ^ 2 + (1 - m * κ) ^ 2 := by
  have h := capped_sum Finset.univ s κ (fun i _ => h0 i) (fun i _ => hκ i) m
  rw [hs] at h
  have h2 : ∑ i, s i * (κ - s i) = κ - ∑ i, s i ^ 2 := by
    have : ∑ i, s i * (κ - s i) = ∑ i, (κ * s i - s i ^ 2) := by
      apply Finset.sum_congr rfl; intro i _; ring
    rw [this, Finset.sum_sub_distrib, ← Finset.mul_sum, hs, mul_one]
  rw [h2] at h
  nlinarith

/-- Contrapositive used by the test: if `H` exceeds the capped bound for some `m`,
some firm's share exceeds the cap. -/
theorem exists_share_gt_cap (s : ι → ℝ) (κ : ℝ) (h0 : ∀ i, 0 ≤ s i) (hs : ∑ i, s i = 1)
    (m : ℤ) (hH : m * κ ^ 2 + (1 - m * κ) ^ 2 < ∑ i, s i ^ 2) :
    ∃ i, κ < s i := by
  by_contra hcon
  simp only [not_exists, not_lt] at hcon
  exact absurd (hhi_le_of_cap s κ h0 hcon hs m) (not_le.mpr hH)

/-- The same bound for quantities in a box `[l, u]` with total `Q` (used for
approximate Cournot): `∑ (q i - l)² ≤ w R - (R - m w)((m+1) w - R)` with
`w = u - l`, `R = Q - n l`. -/
theorem box_sum_sq (q : ι → ℝ) (l u : ℝ) (hl : ∀ i, l ≤ q i) (hu : ∀ i, q i ≤ u) (m : ℤ) :
    ∑ i, (q i - l) ^ 2
      ≤ (u - l) * (∑ i, q i - Fintype.card ι * l)
        - ((∑ i, q i - Fintype.card ι * l) - m * (u - l))
          * ((m + 1) * (u - l) - (∑ i, q i - Fintype.card ι * l)) := by
  have h := capped_sum Finset.univ (fun i => q i - l) (u - l)
    (fun i _ => by linarith [hl i]) (fun i _ => by linarith [hu i]) m
  have hT : ∑ i, (q i - l) = ∑ i, q i - Fintype.card ι * l := by
    rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  have h2 : ∑ i, (q i - l) * ((u - l) - (q i - l))
      = (u - l) * ∑ i, (q i - l) - ∑ i, (q i - l) ^ 2 := by
    have : ∑ i, (q i - l) * ((u - l) - (q i - l)) = ∑ i, ((u - l) * (q i - l) - (q i - l) ^ 2) := by
      apply Finset.sum_congr rfl; intro i _; ring
    rw [this, Finset.sum_sub_distrib, ← Finset.mul_sum]
  rw [h2, hT] at h
  linarith

/-! ## 2. Cournot and the cost floor -/

omit [Fintype ι] in
/-- **Proposition 5 (no restriction without cost information).**  For any division of sales
and any conduct coefficient `lam`, the cost intercepts `a i = P - (d + lam B) q i` satisfy
the first-order conditions. -/
theorem rationalize_any (P B d lam : ℝ) (q : ι → ℝ) :
    ∀ i, P - (P - (d + lam * B) * q i) = (d + lam * B) * q i := by
  intro i; ring

omit [Fintype ι] in
/-- **Proposition 6 (share cap).**  Under the Cournot first-order condition
`P - B q i = mc i` with `mc i ≥ c`, every quantity satisfies `B q i ≤ P - c`. -/
theorem cournot_share_cap (P B c : ℝ) (q mc : ι → ℝ)
    (hfoc : ∀ i, P - B * q i = mc i) (hc : ∀ i, c ≤ mc i) (i : ι) :
    B * q i ≤ P - c := by
  have := hfoc i; have := hc i; linarith

/-- The classical aggregate implication: `B Q H ≤ P - c`, written as
`B ∑ q i² ≤ (P - c) Q`. -/
theorem cournot_markup_bound (P B c : ℝ) (q mc : ι → ℝ) (hq : ∀ i, 0 ≤ q i)
    (hfoc : ∀ i, P - B * q i = mc i) (hc : ∀ i, c ≤ mc i) :
    B * ∑ i, q i ^ 2 ≤ (P - c) * ∑ i, q i := by
  rw [Finset.mul_sum, Finset.mul_sum]
  apply Finset.sum_le_sum; intro i _
  have := cournot_share_cap P B c q mc hfoc hc i
  nlinarith [hq i]

/-- **Proposition 6 (test).**  Cournot with marginal costs of at least `c` implies, for every
integer `m`, `H ≤ m κ² + (1 - m κ)²` with `κ = (P - c)/(B Q)`. -/
theorem cournot_cost_floor_test (P B c Q : ℝ) (hB : 0 < B) (hQ : 0 < Q) (q mc : ι → ℝ)
    (hq : ∀ i, 0 ≤ q i) (hsum : ∑ i, q i = Q)
    (hfoc : ∀ i, P - B * q i = mc i) (hc : ∀ i, c ≤ mc i) (m : ℤ) :
    ∑ i, (q i / Q) ^ 2 ≤ m * ((P - c) / (B * Q)) ^ 2 + (1 - m * ((P - c) / (B * Q))) ^ 2 := by
  apply hhi_le_of_cap (fun i => q i / Q) ((P - c) / (B * Q))
  · intro i; exact div_nonneg (hq i) hQ.le
  · intro i
    have h := cournot_share_cap P B c q mc hfoc hc i
    rw [div_le_div_iff₀ hQ (mul_pos hB hQ)]
    nlinarith
  · rw [← Finset.sum_div, hsum, div_self hQ.ne']

omit [Fintype ι] in
/-- Converse: any division in which every firm satisfies the cap is supported by
marginal costs of at least `c`. -/
theorem cost_floor_sufficient (P B c : ℝ) (q : ι → ℝ) (hcap : ∀ i, B * q i ≤ P - c) :
    ∃ mc : ι → ℝ, (∀ i, P - B * q i = mc i) ∧ ∀ i, c ≤ mc i :=
  ⟨fun i => P - B * q i, fun _ => rfl, fun i => by linarith [hcap i]⟩

/-! ## 3. Deviation gains -/

/-- Profit of a firm selling `y` when rivals sell `R`: linear demand `A - B(R+y)` and cost
`c y + d y²/2` (region where the price is positive). -/
noncomputable def profit (A B c d R y : ℝ) : ℝ := y * (A - B * (R + y)) - c * y - d * y ^ 2 / 2

/-- **Proposition 7 (gain from the best deviation).**  No deviation gains more than
`(P - c - (B+d) q)² / (2(2B+d))`, where `P = A - B(R+q)`. -/
theorem gain_le (A B c d R q y : ℝ) (hB : 0 < B) (hd : 0 ≤ d) :
    profit A B c d R y - profit A B c d R q
      ≤ (A - B * (R + q) - c - (B + d) * q) ^ 2 / (2 * (2 * B + d)) := by
  have hk : 0 < 2 * (2 * B + d) := by linarith
  rw [le_div_iff₀ hk]
  unfold profit
  nlinarith [sq_nonneg ((2 * B + d) * y - (A - c - B * R))]

/-- ...and the deviation `y* = (A - c - B R)/(2B+d)` attains it. -/
theorem gain_eq (A B c d R q : ℝ) (hB : 0 < B) (hd : 0 ≤ d) :
    profit A B c d R ((A - c - B * R) / (2 * B + d)) - profit A B c d R q
      = (A - B * (R + q) - c - (B + d) * q) ^ 2 / (2 * (2 * B + d)) := by
  have hk : (2 * B + d) ≠ 0 := by linarith
  unfold profit
  field_simp
  ring

/-- **Proposition 7 (sum of gains).**  With `e i = a - k q i`,
`∑ e i² = n (a - k Q/n)² + k² (∑ q i² - Q²/n)`; take `a = P - c`, `k = B + d`.
Dividing by `2(2B+d)` gives the sum of deviation gains as a function of `(P, Q, H, n)`. -/
theorem sum_gains_identity (a k : ℝ) (q : ι → ℝ) (hn : 0 < Fintype.card ι) :
    ∑ i, (a - k * q i) ^ 2
      = (Fintype.card ι : ℝ) * (a - k * (∑ i, q i) / (Fintype.card ι : ℝ)) ^ 2
        + k ^ 2 * (∑ i, q i ^ 2 - (∑ i, q i) ^ 2 / (Fintype.card ι : ℝ)) := by
  have hn' : (Fintype.card ι : ℝ) ≠ 0 := by positivity
  have h1 : ∑ i, (a - k * q i) ^ 2 = ∑ i, (a ^ 2 - 2 * a * k * q i + k ^ 2 * q i ^ 2) := by
    apply Finset.sum_congr rfl; intro i _; ring
  rw [h1, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum, ← Finset.mul_sum,
    Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  field_simp
  ring

/-- **Proposition 8 (necessity of the box test).**  If every quantity lies in `[l, u]`, then
`n l ≤ Q ≤ n u`, `Q²/n ≤ ∑ q i²`, and `∑ q i²` is bounded above as in `box_sum_sq`. -/
theorem box_total (q : ι → ℝ) (l u : ℝ) (hl : ∀ i, l ≤ q i) (hu : ∀ i, q i ≤ u) :
    Fintype.card ι * l ≤ ∑ i, q i ∧ ∑ i, q i ≤ Fintype.card ι * u := by
  constructor
  · have := Finset.sum_le_sum (fun i (_ : i ∈ Finset.univ) => hl i)
    simpa [Finset.sum_const, Finset.card_univ, nsmul_eq_mul] using this
  · have := Finset.sum_le_sum (fun i (_ : i ∈ Finset.univ) => hu i)
    simpa [Finset.sum_const, Finset.card_univ, nsmul_eq_mul] using this

theorem sum_sq_ge (q : ι → ℝ) (hn : 0 < Fintype.card ι) :
    (∑ i, q i) ^ 2 / (Fintype.card ι : ℝ) ≤ ∑ i, q i ^ 2 := by
  have h := sum_sq_centered q hn
  have : 0 ≤ ∑ i, (q i - (∑ j, q j) / (Fintype.card ι : ℝ)) ^ 2 :=
    Finset.sum_nonneg (fun i _ => sq_nonneg _)
  linarith

/-- **Proposition 8 (intermediate values).**  If an allocation `p` in the box has total `Q` and
sum of squares `M`, every value `S` between `Q²/n` and `M` is the sum of squares of an
allocation in the box with total `Q`. -/
theorem box_intermediate (p : ι → ℝ) (l u S : ℝ) (hn : 0 < Fintype.card ι)
    (hl : ∀ i, l ≤ p i) (hu : ∀ i, p i ≤ u)
    (hS1 : (∑ i, p i) ^ 2 / (Fintype.card ι : ℝ) ≤ S) (hS2 : S ≤ ∑ i, p i ^ 2) :
    ∃ q : ι → ℝ, (∀ i, l ≤ q i) ∧ (∀ i, q i ≤ u) ∧ ∑ i, q i = ∑ i, p i ∧ ∑ i, q i ^ 2 = S := by
  have hn' : (Fintype.card ι : ℝ) ≠ 0 := by positivity
  have hnpos : (0 : ℝ) < Fintype.card ι := by positivity
  set Q := ∑ i, p i with hQ
  set μ := Q / (Fintype.card ι : ℝ) with hμ
  set V := ∑ i, (p i - μ) ^ 2 with hV
  have hVeq : V = ∑ i, p i ^ 2 - Q ^ 2 / (Fintype.card ι : ℝ) := sum_sq_centered p hn
  have hV0 : 0 ≤ V := Finset.sum_nonneg (fun i _ => sq_nonneg _)
  -- bounds on the mean
  have hbt := box_total p l u hl hu
  have hμl : l ≤ μ := by rw [hμ, le_div_iff₀ hnpos]; linarith [hbt.1]
  have hμu : μ ≤ u := by rw [hμ, div_le_iff₀ hnpos]; linarith [hbt.2]
  by_cases hVz : V = 0
  · -- p is already the equal allocation
    refine ⟨p, hl, hu, rfl, ?_⟩
    have : S = Q ^ 2 / (Fintype.card ι : ℝ) := by
      apply le_antisymm _ hS1; rw [hVeq] at hVz; linarith
    rw [this]; rw [hVeq] at hVz; linarith
  · have hVpos : 0 < V := lt_of_le_of_ne hV0 (Ne.symm hVz)
    set t := Real.sqrt ((S - Q ^ 2 / (Fintype.card ι : ℝ)) / V) with ht
    have harg0 : 0 ≤ (S - Q ^ 2 / (Fintype.card ι : ℝ)) / V := div_nonneg (by linarith) hVpos.le
    have harg1 : (S - Q ^ 2 / (Fintype.card ι : ℝ)) / V ≤ 1 := by
      rw [div_le_one hVpos]; rw [hVeq]; linarith
    have ht0 : 0 ≤ t := Real.sqrt_nonneg _
    have ht1 : t ≤ 1 := by
      rw [ht]; calc Real.sqrt _ ≤ Real.sqrt 1 := Real.sqrt_le_sqrt harg1
        _ = 1 := Real.sqrt_one
    have htsq : t ^ 2 = (S - Q ^ 2 / (Fintype.card ι : ℝ)) / V := Real.sq_sqrt harg0
    refine ⟨fun i => μ + t * (p i - μ), ?_, ?_, ?_, ?_⟩
    · intro i; nlinarith [hl i, mul_nonneg ht0 (sub_nonneg.mpr hμl)]
    · intro i; nlinarith [hu i, mul_nonneg ht0 (sub_nonneg.mpr hμu)]
    · have hsum0 : ∑ i, (p i - μ) = 0 := by
        rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, nsmul_eq_mul, hμ]
        field_simp; ring
      rw [Finset.sum_add_distrib, ← Finset.mul_sum, hsum0, Finset.sum_const, Finset.card_univ,
        nsmul_eq_mul, hμ]
      field_simp
      ring
    · have hsum0 : ∑ i, (p i - μ) = 0 := by
        rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, nsmul_eq_mul, hμ]
        field_simp; ring
      have hexp : ∑ i, (μ + t * (p i - μ)) ^ 2
          = (Fintype.card ι : ℝ) * μ ^ 2 + 2 * μ * t * ∑ i, (p i - μ) + t ^ 2 * V := by
        have : ∑ i, (μ + t * (p i - μ)) ^ 2
            = ∑ i, (μ ^ 2 + 2 * μ * t * (p i - μ) + t ^ 2 * (p i - μ) ^ 2) := by
          apply Finset.sum_congr rfl; intro i _; ring
        rw [this, Finset.sum_add_distrib, Finset.sum_add_distrib, ← Finset.mul_sum,
          ← Finset.mul_sum, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
      rw [hexp, hsum0, htsq, hμ]
      field_simp
      ring

/-- **Proposition 9 (range of one firm's quantity).**  Given total sales and HHI,
`(q i - Q/n)² ≤ ((n-1)/n) ∑ (q j - Q/n)²`. -/
theorem quantity_range (q : ι → ℝ) (i : ι) :
    (q i - (∑ j, q j) / (Fintype.card ι : ℝ)) ^ 2
      ≤ ((Fintype.card ι : ℝ) - 1) / (Fintype.card ι : ℝ)
        * ∑ j, (q j - (∑ k, q k) / (Fintype.card ι : ℝ)) ^ 2 := by
  classical
  have hn : 0 < Fintype.card ι := Fintype.card_pos_iff.mpr ⟨i⟩
  have hnpos : (0 : ℝ) < Fintype.card ι := by exact_mod_cast hn
  have hn' : (Fintype.card ι : ℝ) ≠ 0 := hnpos.ne'
  set μ := (∑ j, q j) / (Fintype.card ι : ℝ) with hμ
  set x : ι → ℝ := fun j => q j - μ with hx
  have hsum0 : ∑ j, x j = 0 := by
    simp only [hx]
    rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, nsmul_eq_mul, hμ]
    field_simp; ring
  have hsplit : ∑ j, x j = x i + ∑ j ∈ Finset.univ.erase i, x j := by
    rw [Finset.add_sum_erase _ _ (Finset.mem_univ i)]
  have hsplit2 : ∑ j, x j ^ 2 = x i ^ 2 + ∑ j ∈ Finset.univ.erase i, x j ^ 2 := by
    rw [Finset.add_sum_erase _ (fun j => x j ^ 2) (Finset.mem_univ i)]
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ.erase i) (fun _ => (1 : ℝ)) x
  simp only [one_mul, one_pow, Finset.sum_const, nsmul_eq_mul, mul_one] at hcs
  have hcard : ((Finset.univ.erase i).card : ℝ) = (Fintype.card ι : ℝ) - 1 := by
    rw [Finset.card_erase_of_mem (Finset.mem_univ i), Finset.card_univ]
    push_cast [Nat.cast_sub hn]; ring
  rw [hcard] at hcs
  have h1 : ∑ j ∈ Finset.univ.erase i, x j = - x i := by linarith
  rw [h1] at hcs
  have hgoal : x i ^ 2 ≤ ((Fintype.card ι : ℝ) - 1) / (Fintype.card ι : ℝ) * ∑ j, x j ^ 2 := by
    rw [div_mul_eq_mul_div, le_div_iff₀ hnpos, hsplit2]
    nlinarith
  exact hgoal

/-- **Proposition 9 (upper bound on the gain).**  A convex function on an interval is bounded by
its values at the endpoints; applied to the deviation gain as a function of own quantity. -/
theorem convex_le_max_endpoints (f : ℝ → ℝ) (a b x : ℝ) (hf : ConvexOn ℝ (Set.Icc a b) f)
    (hx : x ∈ Set.Icc a b) : f x ≤ max (f a) (f b) :=
  hf.le_max_of_mem_Icc (Set.left_mem_Icc.mpr (le_trans hx.1 hx.2))
    (Set.right_mem_Icc.mpr (le_trans hx.1 hx.2)) hx

/-! ## 4. What market data cannot see, and policy comparisons -/

/-- **Reassigning quantities (Proposition `prop:permute`).**  Reassigning the same quantities to different
firms leaves total sales and the sum of squares, hence HHI, unchanged. -/
theorem permute_invariant (q : ι → ℝ) (σ : Equiv.Perm ι) :
    ∑ i, q (σ i) = ∑ i, q i ∧ ∑ i, q (σ i) ^ 2 = ∑ i, q i ^ 2 :=
  ⟨Equiv.sum_comp σ q, Equiv.sum_comp σ (fun i => q i ^ 2)⟩

/-- **Dispersion identity (Proposition `prop:policy`, two dates).**  If `P - a i = k q i` for every firm, then
`∑ (a i - ā)² = k² ∑ (q i - Q/n)² = k² Q² (H - 1/n)`. -/
theorem dispersion_identity (P k : ℝ) (a q : ι → ℝ) (hfoc : ∀ i, P - a i = k * q i) :
    ∑ i, (a i - (∑ j, a j) / (Fintype.card ι : ℝ)) ^ 2
      = k ^ 2 * ∑ i, (q i - (∑ j, q j) / (Fintype.card ι : ℝ)) ^ 2 := by
  have ha : ∀ i, a i = P - k * q i := fun i => by linarith [hfoc i]
  by_cases hn : Fintype.card ι = 0
  · have : IsEmpty ι := Fintype.card_eq_zero_iff.mp hn
    simp
  · have hn' : (Fintype.card ι : ℝ) ≠ 0 := by exact_mod_cast hn
    have hmean : (∑ j, a j) / (Fintype.card ι : ℝ) = P - k * ((∑ j, q j) / (Fintype.card ι : ℝ)) := by
      have : ∑ j, a j = (Fintype.card ι : ℝ) * P - k * ∑ j, q j := by
        simp only [ha]
        rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, nsmul_eq_mul, ← Finset.mul_sum]
      rw [this]; field_simp
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl; intro i _
    rw [hmean, ha i]; ring

/-- **Required cost change (Proposition `prop:policy`, two dates).**  If the first-order conditions hold at two dates
with the same coefficient `k`, the centered cost intercepts `x₀ = -k y₀`, `x₁ = -k y₁` satisfy
`‖x₁ - x₀‖ ≥ k |‖y₁‖ - ‖y₀‖|`, where `y` are centered quantities and `‖y‖ = Q √(H - 1/n)`. -/
theorem required_cost_change {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (k : ℝ) (hk : 0 ≤ k) (y0 y1 : E) :
    k * |‖y1‖ - ‖y0‖| ≤ ‖(-k) • y1 - (-k) • y0‖ := by
  rw [← smul_sub, norm_smul, norm_neg, Real.norm_of_nonneg hk]
  exact mul_le_mul_of_nonneg_left (abs_norm_sub_norm_le y1 y0) hk

/-! ## 5. Closed form for the smallest largest share, and attainment -/

/-- **Proposition 3(i), closed form.**  If `1/(j+1) < H` for a positive integer `j`, some firm
has a share of at least `(1 + √(((j+1)H - 1)/j))/(j+1)`.  With `j = ⌊1/H⌋` this is the smallest
value the largest share can take. -/
theorem exists_share_ge_closed_form [Nonempty ι] (s : ι → ℝ) (h0 : ∀ i, 0 ≤ s i)
    (hs : ∑ i, s i = 1) (j : ℕ) (hj : 0 < j)
    (hH : 1 / ((j : ℝ) + 1) < ∑ i, s i ^ 2) :
    ∃ i, (1 + Real.sqrt ((((j : ℝ) + 1) * ∑ k, s k ^ 2 - 1) / j)) / ((j : ℝ) + 1) ≤ s i := by
  obtain ⟨i, _, hi⟩ := Finset.exists_max_image Finset.univ s Finset.univ_nonempty
  refine ⟨i, ?_⟩
  have hjpos : (0 : ℝ) < j := by exact_mod_cast hj
  have hj1 : (0 : ℝ) < (j : ℝ) + 1 := by linarith
  set H := ∑ k, s k ^ 2 with hHdef
  -- the largest share is at least H
  have hxH : H ≤ s i := by
    calc H ≤ ∑ k, s i * s k := by
          apply Finset.sum_le_sum; intro k _
          have := hi k (Finset.mem_univ k)
          nlinarith [h0 k]
      _ = s i := by rw [← Finset.mul_sum, hs, mul_one]
  -- cap bound with κ = s i and m = j
  have hcap := hhi_le_of_cap s (s i) h0 (fun k => hi k (Finset.mem_univ k)) hs (j : ℤ)
  push_cast at hcap
  have hpos : 0 < ((j : ℝ) + 1) * s i - 1 := by
    have : 1 < ((j : ℝ) + 1) * H := by
      rw [div_lt_iff₀ hj1] at hH; linarith
    nlinarith
  have hD : (((j : ℝ) + 1) * H - 1) / j ≤ (((j : ℝ) + 1) * s i - 1) ^ 2 := by
    rw [div_le_iff₀ hjpos]
    nlinarith
  have hsqrt : Real.sqrt ((((j : ℝ) + 1) * H - 1) / j) ≤ ((j : ℝ) + 1) * s i - 1 := by
    calc Real.sqrt ((((j : ℝ) + 1) * H - 1) / j)
        ≤ Real.sqrt ((((j : ℝ) + 1) * s i - 1) ^ 2) := Real.sqrt_le_sqrt hD
      _ = ((j : ℝ) + 1) * s i - 1 := Real.sqrt_sq hpos.le
  rw [div_le_iff₀ hj1]
  linarith

/-- The extremal vector: `m` coordinates equal to `w`, one equal to `T - m w`, the rest zero. -/
noncomputable def extremal (m : ℕ) (w T : ℝ) (i : ℕ) : ℝ :=
  if i < m then w else if i = m then T - m * w else 0

theorem extremal_sum (n m : ℕ) (hmn : m < n) (w T : ℝ) (g : ℝ → ℝ) (hg : g 0 = 0) :
    ∑ i ∈ Finset.range n, g (extremal m w T i) = m * g w + g (T - m * w) := by
  have hsub : Finset.range (m + 1) ⊆ Finset.range n :=
    Finset.range_subset_range.mpr (Nat.succ_le_of_lt hmn)
  rw [← Finset.sum_subset hsub]
  · rw [Finset.sum_range_succ]
    have h1 : ∑ i ∈ Finset.range m, g (extremal m w T i) = m * g w := by
      have hc : ∀ i ∈ Finset.range m, g (extremal m w T i) = g w := by
        intro i hi
        have : i < m := Finset.mem_range.mp hi
        simp [extremal, this]
      rw [Finset.sum_congr rfl hc, Finset.sum_const, Finset.card_range, nsmul_eq_mul]
    rw [h1]
    simp [extremal]
  · intro i _ hi
    have hi' : ¬ i < m + 1 := by simpa [Finset.mem_range] using hi
    have h1 : ¬ i < m := by omega
    have h2 : ¬ i = m := by omega
    simp [extremal, h1, h2, hg]

/-- **Attainment.**  If `0 ≤ T - m w ≤ w` and there are more than `m` firms, the extremal vector
lies in `[0, w]`, has total `T`, and its sum of squares equals the bound `m w² + (T - m w)²`.
With `w = κ`, `T = 1` this shows that the bound in Proposition 4 is attained; translated by `l`,
it shows that the upper endpoint of the box test (Proposition 8) is attained. -/
theorem extremal_attains (n m : ℕ) (hmn : m < n) (w T : ℝ) (hw : 0 ≤ w)
    (h1 : 0 ≤ T - m * w) (h2 : T - m * w ≤ w) :
    (∀ i, 0 ≤ extremal m w T i ∧ extremal m w T i ≤ w)
      ∧ ∑ i ∈ Finset.range n, extremal m w T i = T
      ∧ ∑ i ∈ Finset.range n, extremal m w T i ^ 2 = m * w ^ 2 + (T - m * w) ^ 2 := by
  refine ⟨?_, ?_, ?_⟩
  · intro i
    unfold extremal
    split_ifs <;> constructor <;> linarith
  · have h := extremal_sum n m hmn w T (fun x => x) rfl
    rw [h]; ring
  · have := extremal_sum n m hmn w T (fun x => x ^ 2) (by norm_num)
    simpa using this

/-- **Two firms.**  Total sales and the sum of squares (hence the HHI) determine the two
quantities up to which firm sells which. -/
theorem two_firms_identified (q1 q2 p1 p2 : ℝ) (hsum : q1 + q2 = p1 + p2)
    (hsq : q1 ^ 2 + q2 ^ 2 = p1 ^ 2 + p2 ^ 2) :
    (q1 = p1 ∧ q2 = p2) ∨ (q1 = p2 ∧ q2 = p1) := by
  have hq2 : q2 = p1 + p2 - q1 := by linarith
  have h : (q1 - p1) * (q1 - p2) = 0 := by
    have e : (q1 - p1) * (q1 - p2) = ((q1 ^ 2 + (p1 + p2 - q1) ^ 2) - (p1 ^ 2 + p2 ^ 2)) / 2 := by ring
    rw [e, ← hq2, hsq]; ring
  rcases mul_eq_zero.mp h with h1 | h1
  · left; constructor <;> linarith
  · right; constructor <;> linarith

/-! ## 6. Common tariffs -/

/-- First-order conditions in deviations from the mean: if `P - m a i = B q i` for every firm
(`m = 1 + t` is the tariff factor), then `B (q i - q̄) = -m (a i - ā)`. -/
theorem centered_foc (P m B : ℝ) (a q : ι → ℝ) (hfoc : ∀ i, P - m * a i = B * q i) (i : ι) :
    B * (q i - (∑ j, q j) / (Fintype.card ι : ℝ))
      = -m * (a i - (∑ j, a j) / (Fintype.card ι : ℝ)) := by
  have hn : (Fintype.card ι : ℝ) ≠ 0 := by
    have : 0 < Fintype.card ι := Fintype.card_pos_iff.mpr ⟨i⟩
    positivity
  have hsum : B * ∑ j, q j = (Fintype.card ι : ℝ) * P - m * ∑ j, a j := by
    rw [Finset.mul_sum, Finset.mul_sum]
    have : ∑ j, B * q j = ∑ j, (P - m * a j) := Finset.sum_congr rfl (fun j _ => (hfoc j).symm)
    rw [this, Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  have h1 : B * ((∑ j, q j) / (Fintype.card ι : ℝ))
      = P - m * ((∑ j, a j) / (Fintype.card ι : ℝ)) := by
    rw [← mul_div_assoc, hsum]; field_simp
  have := hfoc i
  linarith

/-- **Corollary (common ad valorem tariff).**  With constant marginal costs `a i`, a demand
slope `B` that is the same at both dates, and tariff factors `m0`, `m1`, sales in deviation
from their mean scale with the tariff factor: `m0 (q1 i - q̄1) = m1 (q0 i - q̄0)`. -/
theorem ad_valorem_scaling (P0 P1 m0 m1 B : ℝ) (hB : B ≠ 0) (a q0 q1 : ι → ℝ)
    (h0 : ∀ i, P0 - m0 * a i = B * q0 i) (h1 : ∀ i, P1 - m1 * a i = B * q1 i) (i : ι) :
    m0 * (q1 i - (∑ j, q1 j) / (Fintype.card ι : ℝ))
      = m1 * (q0 i - (∑ j, q0 j) / (Fintype.card ι : ℝ)) := by
  have e0 := centered_foc P0 m0 B a q0 h0 i
  have e1 := centered_foc P1 m1 B a q1 h1 i
  have : B * (m0 * (q1 i - (∑ j, q1 j) / (Fintype.card ι : ℝ)))
      = B * (m1 * (q0 i - (∑ j, q0 j) / (Fintype.card ι : ℝ))) := by
    calc B * (m0 * (q1 i - (∑ j, q1 j) / (Fintype.card ι : ℝ)))
        = m0 * (B * (q1 i - (∑ j, q1 j) / (Fintype.card ι : ℝ))) := by ring
      _ = m0 * (-m1 * (a i - (∑ j, a j) / (Fintype.card ι : ℝ))) := by rw [e1]
      _ = m1 * (-m0 * (a i - (∑ j, a j) / (Fintype.card ι : ℝ))) := by ring
      _ = m1 * (B * (q0 i - (∑ j, q0 j) / (Fintype.card ι : ℝ))) := by rw [e0]
      _ = B * (m1 * (q0 i - (∑ j, q0 j) / (Fintype.card ι : ℝ))) := by ring
  exact mul_left_cancel₀ hB this

/-- **Required cost change with different slopes.**  If centered costs are `-k0 y0` and
`-k1 y1`, their difference has norm at least `|k1 ‖y1‖ - k0 ‖y0‖|`. -/
theorem required_cost_change_general {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (k0 k1 : ℝ) (hk0 : 0 ≤ k0) (hk1 : 0 ≤ k1) (y0 y1 : E) :
    |k1 * ‖y1‖ - k0 * ‖y0‖| ≤ ‖(-k1) • y1 - (-k0) • y0‖ := by
  have h := abs_norm_sub_norm_le ((-k1) • y1) ((-k0) • y0)
  rwa [norm_smul, norm_smul, norm_neg, norm_neg, Real.norm_of_nonneg hk1,
    Real.norm_of_nonneg hk0] at h


/-- If all quantities lie in an interval of width `W`, their squared deviations from the
mean add up to at most `n W² / 4`. -/
theorem range_dispersion_bound (q : ι → ℝ) (l W : ℝ) (hl : ∀ i, l ≤ q i)
    (hu : ∀ i, q i ≤ l + W) :
    ∑ i, (q i - (∑ j, q j) / (Fintype.card ι : ℝ)) ^ 2
      ≤ (Fintype.card ι : ℝ) * W ^ 2 / 4 := by
  by_cases hn : Fintype.card ι = 0
  · have : IsEmpty ι := Fintype.card_eq_zero_iff.mp hn
    simp
  have hpos : 0 < Fintype.card ι := Nat.pos_of_ne_zero hn
  have hn' : (0 : ℝ) < (Fintype.card ι : ℝ) := by exact_mod_cast hpos
  rw [sum_sq_centered q hpos]
  set S := ∑ j, q j with hS
  set c := l + W / 2 with hc
  have hi : ∀ i, q i ^ 2 ≤ W ^ 2 / 4 + 2 * c * q i - c ^ 2 := by
    intro i
    have h1 := mul_nonneg (sub_nonneg.2 (hl i)) (sub_nonneg.2 (hu i))
    rw [hc]
    nlinarith [h1]
  have hsum : ∑ i, q i ^ 2 ≤ ∑ i, (W ^ 2 / 4 + 2 * c * q i - c ^ 2) :=
    Finset.sum_le_sum (fun i _ => hi i)
  have hexp : ∑ i, (W ^ 2 / 4 + 2 * c * q i - c ^ 2)
      = (Fintype.card ι : ℝ) * (W ^ 2 / 4) + 2 * c * S - (Fintype.card ι : ℝ) * c ^ 2 := by
    rw [Finset.sum_sub_distrib, Finset.sum_add_distrib, ← Finset.mul_sum]
    simp [Finset.sum_const, Finset.card_univ, hS]
  have hsq : S ^ 2 / (Fintype.card ι : ℝ)
      = 2 * c * S - (Fintype.card ι : ℝ) * c ^ 2
        + (S - (Fintype.card ι : ℝ) * c) ^ 2 / (Fintype.card ι : ℝ) := by
    field_simp
    ring
  have hnn : 0 ≤ (S - (Fintype.card ι : ℝ) * c) ^ 2 / (Fintype.card ι : ℝ) :=
    div_nonneg (sq_nonneg _) hn'.le
  linarith

/-- Cournot with costs in a band of width `w` at an unknown level: if every firm satisfies
`P - a i = k * q i` and all `a i` lie in `[a₀, a₀ + w]`, then the dispersion of quantities
is bounded by the width of the band. -/
theorem cournot_cost_range (P k a₀ w : ℝ) (a q : ι → ℝ) (hfoc : ∀ i, P - a i = k * q i)
    (hlo : ∀ i, a₀ ≤ a i) (hhi : ∀ i, a i ≤ a₀ + w) :
    k ^ 2 * ∑ i, (q i - (∑ j, q j) / (Fintype.card ι : ℝ)) ^ 2
      ≤ (Fintype.card ι : ℝ) * w ^ 2 / 4 := by
  rw [← dispersion_identity P k a q hfoc]
  exact range_dispersion_bound a a₀ w hlo hhi

end CournotGeometry
