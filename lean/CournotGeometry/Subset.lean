module
/-
  Proposition on a subset of sellers: the tests applied to a subset of the sellers in a market,
  for example the exporters of one origin country selling on a world market.  The data are
  the subset's total sales `Qc`, its number of firms and its HHI (computed within the
  subset), together with the market's price `P`, total sales `Q`, and demand slope `B`.
-/
public import CournotGeometry.Attainment

open Finset BigOperators

@[expose] public section

namespace CournotGeometry

variable {ι : Type*} [Fintype ι]

/-- **Cost floor, subset of sellers.**  Let `q` be the quantities of a subset of the sellers
in a market, with total `Qc > 0` and within-subset HHI `H = Σ (q_i/Qc)²`.  If every firm in
the subset satisfies the Cournot first-order condition `P − B q_i = mc_i` with `mc_i ≥ c`,
then `smin(H) · Qc ≤ (P − c)/B`.  Dividing by the market total `Q`, this reads
`smin(H) · S ≤ η (1 − c/P)` with `S = Qc/Q` the subset's market share and `η = P/(BQ)`. -/
theorem subset_cost_floor [Nonempty ι] (P B c Qc : ℝ) (hB : 0 < B) (hQc : 0 < Qc)
    (q mc : ι → ℝ) (hq : ∀ i, 0 ≤ q i) (hsum : ∑ i, q i = Qc)
    (hfoc : ∀ i, P - B * q i = mc i) (hc : ∀ i, c ≤ mc i)
    (j : ℕ) (hj : 0 < j) (hH : 1 / ((j : ℝ) + 1) < ∑ i, (q i / Qc) ^ 2) :
    (1 + Real.sqrt ((((j : ℝ) + 1) * ∑ k, (q k / Qc) ^ 2 - 1) / j)) / ((j : ℝ) + 1) * Qc
      ≤ (P - c) / B := by
  have hs0 : ∀ i, 0 ≤ q i / Qc := fun i => div_nonneg (hq i) hQc.le
  have hs1 : ∑ i, q i / Qc = 1 := by
    rw [← Finset.sum_div, hsum]; exact div_self hQc.ne'
  obtain ⟨i, hi⟩ := exists_share_ge_closed_form (fun i => q i / Qc) hs0 hs1 j hj hH
  have hcap := cournot_share_cap P B c q mc hfoc hc i
  have h1 : (1 + Real.sqrt ((((j : ℝ) + 1) * ∑ k, (q k / Qc) ^ 2 - 1) / j)) / ((j : ℝ) + 1) * Qc
      ≤ q i := by
    have := mul_le_mul_of_nonneg_right hi hQc.le
    simpa [div_mul_cancel₀ _ hQc.ne'] using this
  have h2 : q i ≤ (P - c) / B := by
    rw [le_div_iff₀ hB]; linarith
  exact le_trans h1 h2

/-- **Cost dispersion, subset of sellers.**  If the firms of a subset satisfy the Cournot
first-order conditions `P − a_i = k q_i` (`k = B + d`) with costs in a band of width `w`,
then `w ≥ 2 k Qc √((H − 1/n)/n)`, with `Qc`, `n`, `H` the subset's total sales, number of
firms and within-subset HHI.  This is `cournot_cost_range_hhi` read on the subset: that
result never uses that the firms are all the sellers in the market. -/
theorem subset_cost_range (P k a₀ w Qc H : ℝ) (hk : 0 < k) (hQc : 0 < Qc) (hw : 0 ≤ w)
    (hn : 0 < Fintype.card ι) (a q : ι → ℝ)
    (hfoc : ∀ i, P - a i = k * q i)
    (hlo : ∀ i, a₀ ≤ a i) (hhi : ∀ i, a i ≤ a₀ + w)
    (hsum : ∑ i, q i = Qc) (hH : ∑ i, q i ^ 2 = Qc ^ 2 * H) :
    2 * k * Qc * Real.sqrt ((H - 1 / (Fintype.card ι : ℝ)) / (Fintype.card ι : ℝ)) ≤ w :=
  cournot_cost_range_hhi P k a₀ w Qc H hk hQc hw hn a q hfoc hlo hhi hsum hH

/-- **Proposition 6, necessity, as stated in the paper.**  If every firm in the market
satisfies the Cournot first-order condition `P − B q_i = mc_i` with `mc_i ≥ c`, then
`smin(H) ≤ (P − c)/(B Q) = η (1 − c/P)`, where `H` is the HHI and `smin` is evaluated at
any positive integer `j` with `1/(j+1) < H` (in the paper, `j = ⌊1/H⌋`).  This is
`subset_cost_floor` with the subset equal to all sellers. -/
theorem cournot_cost_floor_smin [Nonempty ι] (P B c Q : ℝ) (hB : 0 < B) (hQ : 0 < Q)
    (q mc : ι → ℝ) (hq : ∀ i, 0 ≤ q i) (hsum : ∑ i, q i = Q)
    (hfoc : ∀ i, P - B * q i = mc i) (hc : ∀ i, c ≤ mc i)
    (j : ℕ) (hj : 0 < j) (hH : 1 / ((j : ℝ) + 1) < ∑ i, (q i / Q) ^ 2) :
    (1 + Real.sqrt ((((j : ℝ) + 1) * ∑ k, (q k / Q) ^ 2 - 1) / j)) / ((j : ℝ) + 1)
      ≤ (P - c) / (B * Q) := by
  have h := subset_cost_floor P B c Q hB hQ q mc hq hsum hfoc hc j hj hH
  rw [← div_div, le_div_iff₀ hQ]
  exact h

end CournotGeometry
