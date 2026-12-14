module
public import CournotGeometry.InverseBounds

open Finset
@[expose] public section

namespace CournotGeometry

variable {ι : Type*} [Fintype ι]

/-- Zero spread forces equal shares and hence the smallest HHI. -/
theorem zero_spread_hhi (s : ι → ℝ) (hs : ∑ i, s i = 1)
    (hz : ∀ i j, s i - s j ≤ 0) :
    (∀ i, s i = 1 / (Fintype.card ι : ℝ)) ∧
    ∑ i, s i ^ 2 = 1 / (Fintype.card ι : ℝ) := by
  have he : ∀ i, s i = 1 / (Fintype.card ι : ℝ) := by
    intro i
    have : Nonempty ι := ⟨i⟩
    have h : ∑ _j : ι, s i = 1 := by
      rw [← hs]
      exact Finset.sum_congr rfl (fun j _ => le_antisymm
        (sub_nonpos.mp (hz i j)) (sub_nonpos.mp (hz j i)))
    rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, mul_comm] at h
    exact (eq_div_iff (by positivity : (Fintype.card ι : ℝ) ≠ 0)).2 h
  refine ⟨he, ?_⟩
  calc
    ∑ i, s i ^ 2 = ∑ i, s i * (1 / (Fintype.card ι : ℝ)) :=
      Finset.sum_congr rfl (fun i _ => by rw [pow_two, he i])
    _ = _ := by rw [← Finset.sum_mul, hs, one_mul]

omit [Fintype ι] in
/-- At fixed shares an unrestricted FOC cost vector exists exactly when the
share differences obey the scaled bound, including zero width. -/
theorem foc_band_iff_spread (P η ρ : ℝ) (hP : 0 < P) (hη : 0 < η) (s : ι → ℝ) :
    (∃ mc : ι → ℝ, (∀ i, P - mc i = P * s i / η) ∧
      (∀ i j, mc j - mc i ≤ ρ * P)) ↔ ∀ i j, s i - s j ≤ η * ρ := by
  constructor
  · rintro ⟨mc, hf, hb⟩ i j
    have h := (div_le_iff₀ hP).2 (hb i j)
    rw [cournot_cost_gap P η hP s mc hf i j] at h
    rw [mul_comm η ρ]
    exact (div_le_iff₀ hη).1 h
  · exact cournot_foc_cost_band_witness P η ρ hP hη s

omit [Fintype ι] in
/-- For a seller with zero output the proxy intercept P stays in the band
if its shutdown inequality holds and an active seller is in the band. -/
theorem inactive_band_proxy (P k a w : ℝ) (q c : ι → ℝ) (hk : 0 < k)
    (hq : ∀ i, 0 ≤ q i) (ha : ∃ i, 0 < q i)
    (hb : ∀ i, a ≤ c i ∧ c i ≤ a + w)
    (hf : ∀ i, 0 < q i → P - c i = k * q i)
    (hz : ∀ i, q i = 0 → P ≤ c i) :
    ∃ c' : ι → ℝ, (∀ i, P - c' i = k * q i) ∧
      (∀ i, a ≤ c' i ∧ c' i ≤ a + w) ∧ (∀ i, 0 < q i → c' i = c i) := by
  obtain ⟨j, hj⟩ := ha
  have hl : a ≤ P := by linarith [(hb j).1, hf j hj, mul_pos hk hj]
  refine ⟨fun i => P - k * q i, fun i => by ring, ?_, fun i hi => by linarith [hf i hi]⟩
  intro i
  change a ≤ P - k * q i ∧ P - k * q i ≤ a + w
  rcases (hq i).eq_or_lt with hi | hi
  · rw [← hi, mul_zero, sub_zero]
    exact ⟨hl, (hz i hi.symm).trans (hb i).2⟩
  · rw [show P - k * q i = c i by linarith [hf i hi]]
    exact hb i

/-- Cross multiplication of the radii remains valid when both vanish. -/
theorem tax_radius_scaling (m₀ m₁ R₀ R₁ : ℝ) (hm₀ : 0 < m₀) (hm₁ : 0 < m₁)
    (h₀ : 0 ≤ R₀) (h₁ : 0 ≤ R₁) (x₀ x₁ : ι → ℝ)
    (hr₀ : R₀ ^ 2 = ∑ i, x₀ i ^ 2) (hr₁ : R₁ ^ 2 = ∑ i, x₁ i ^ 2)
    (hx : ∀ i, m₀ * x₁ i = m₁ * x₀ i) : m₀ * R₁ = m₁ * R₀ := by
  have hh : (m₀ * R₁) ^ 2 = (m₁ * R₀) ^ 2 := by
    rw [mul_pow, mul_pow, hr₀, hr₁, Finset.mul_sum, Finset.mul_sum]
    exact Finset.sum_congr rfl (fun i _ => by rw [← mul_pow, ← mul_pow, hx i])
  exact (sq_eq_sq₀ (by positivity) (by positivity)).mp hh

/-- Revenue weighting cancels each firm's revenue denominator. -/
theorem accounting_totals (r v : ι → ℝ) (hr : ∀ i, 0 < r i) (γ : ℝ)
    (ht : 0 < ∑ i, r i) :
    ∑ i, (r i / ∑ j, r j) * (1 - γ * (v i / r i)) =
      1 - γ * ((∑ i, v i) / ∑ i, r i) := by
  have hs : ∑ i, r i / (∑ j, r j) = 1 := by
    rw [← Finset.sum_div, div_self ht.ne']
  rw [accounting_lerner_weighted γ (fun i => r i / ∑ j, r j) (fun i => v i / r i) hs]
  have h : ∑ i, (r i / ∑ j, r j) * (v i / r i) = (∑ i, v i) / ∑ j, r j := by
    rw [Finset.sum_div]
    apply Finset.sum_congr rfl
    intro i _
    have hi := hr i
    field_simp
  rw [h]

/-- For affine inverse supply and a feasible unconstrained optimizer, the
gain bound is reached at that quantity. -/
theorem buyer_gain_attained (b W S d R q K : ℝ) (hS : 0 < S) (hd : 0 ≤ d)
    (hy : (b - W - S * R) / (2 * S + d) ∈ Set.Icc (0 : ℝ) K) :
    ∃ y ∈ Set.Icc (0 : ℝ) K,
      (b * y - d * y ^ 2 / 2 - y * (W + S * (R + y))) -
      (b * q - d * q ^ 2 / 2 - q * (W + S * (R + q))) =
      (b - (W + S * (R + q)) - (S + d) * q) ^ 2 / (2 * (2 * S + d)) := by
  refine ⟨_, hy, ?_⟩
  rw [buyer_payoff, buyer_payoff]
  have h := gain_eq (b - W) S 0 d R q hS hd
  simp only [sub_zero] at h
  rw [h, show b - W - S * (R + q) = b - (W + S * (R + q)) by ring]

end CournotGeometry
