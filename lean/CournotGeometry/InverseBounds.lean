module
/-
  The Geometry of Cournot Competition — the test read backwards (inverse bounds).

  The forward test asks whether observed shares are compatible with Cournot conduct when
  marginal costs lie in a band of known width.  Read backwards, the same geometry gives the
  smallest width of that band that the observed shares require, and the largest HHI that a
  band of given width allows.  This file proves:

  * `int_mul_sub_le_half`     `j (n - j) ≤ ⌊n/2⌋ ⌈n/2⌉` for every integer `j`.
  * `range_dispersion_sharp`  values in an interval of width `W` have
                              `n ∑ (q - mean)² ≤ ⌊n/2⌋⌈n/2⌉ W²` (sharp form of
                              `range_dispersion_bound`).
  * `hhi_spread_sharp`        shares within a spread `δ` have `n H - 1 ≤ ⌊n/2⌋⌈n/2⌉ δ²`.
  * `sumsq_ceiling`           nonnegative values in an interval of width `W` with total `Q`:
                              the sum of squares is at most the largest of the two-point values
                              `Q²/n + k (n-k) W²/n` (`k W ≤ Q`) and the zero-floor value
                              `m W² + (Q - m W)²` (`m = ⌊Q/W⌋ < n`).  Only these positions of
                              the interval matter (the reduction behind Proposition `prop:range`).
  * `hhi_ceiling`             the same for shares: the HHI ceiling `H̄(n, δ)`.
  * `two_point_attains`, `zero_floor_attains`   the ceiling is attained, so it is sharp.
  * `cournot_min_cost_range`  under Cournot, marginal costs within a band of width `w` imply
                              `H ≤ H̄(n, η w / P)`; read backwards, the observed HHI fixes the
                              smallest band `ρ* = Δ(n, H)/η`, in units of price (Proposition `prop:inverse`).
  * `conduct_cost_gap_*`, `conduct_lerner_*`   the conduct plane: costs must differ by
                              `(1 - |y|)` times the Cournot gap; the sales-weighted Lerner index.
  * `accounting_lerner_*`     the accounting markup identity and its band.
-/
public import CournotGeometry.Attainment

open Finset BigOperators

@[expose] public section

namespace CournotGeometry

variable {ι : Type*} [Fintype ι]

/-! ## 1. Integer maximum of `j (n - j)` -/

/-- For every integer `j`, `j (n - j) ≤ ⌊n/2⌋ (n - ⌊n/2⌋)`. -/
theorem int_mul_sub_le_half (n : ℕ) (j : ℤ) :
    (j : ℝ) * ((n : ℝ) - j) ≤ ((n / 2 : ℕ) : ℝ) * ((n : ℝ) - ((n / 2 : ℕ) : ℝ)) := by
  generalize hk : n / 2 = k
  have key : j * ((n : ℤ) - j) ≤ (k : ℤ) * ((n : ℤ) - (k : ℤ)) := by
    obtain ⟨a, ha | ha⟩ := Nat.even_or_odd' n
    · subst ha
      have hka : k = a := by omega
      subst hka
      push_cast
      nlinarith [sq_nonneg (j - k)]
    · subst ha
      have hka : k = a := by omega
      subst hka
      push_cast
      rcases le_or_gt j k with h | h
      · nlinarith [mul_nonneg (sub_nonneg.2 h) (by linarith : (0 : ℤ) ≤ k + 1 - j)]
      · have h' : (k : ℤ) + 1 ≤ j := h
        nlinarith [mul_nonneg (sub_nonneg.2 h') (by linarith : (0 : ℤ) ≤ j - k)]
  have h := (Int.cast_le (R := ℝ)).mpr key
  push_cast at h
  exact h

/-! ## 2. Sharp dispersion bound for a band of width `W` -/

/-- The convexity step: on `[0, t₁]`, the quadratic `E(t) = W² m (N - m) - 2 m W t + (N - 1) t²`
lies below the chord through its endpoints. -/
theorem chord_core (N m W t t₁ : ℝ) (hN : 1 ≤ N) (ht0 : 0 ≤ t) (ht1 : t ≤ t₁) :
    t₁ * (W ^ 2 * m * (N - m) - 2 * m * W * t + (N - 1) * t ^ 2)
      ≤ (t₁ - t) * (W ^ 2 * m * (N - m))
        + t * (W ^ 2 * m * (N - m) - 2 * m * W * t₁ + (N - 1) * t₁ ^ 2) := by
  have key : (t₁ - t) * (W ^ 2 * m * (N - m))
        + t * (W ^ 2 * m * (N - m) - 2 * m * W * t₁ + (N - 1) * t₁ ^ 2)
      - t₁ * (W ^ 2 * m * (N - m) - 2 * m * W * t + (N - 1) * t ^ 2)
      = (N - 1) * t * (t₁ - t) * t₁ := by ring
  have hpos : 0 ≤ (N - 1) * t * (t₁ - t) * t₁ := by
    have h1 : 0 ≤ N - 1 := by linarith
    have h2 : 0 ≤ t₁ - t := by linarith
    have h3 : 0 ≤ t₁ := by linarith
    positivity
  linarith

/-- The centred sum of squares in terms of the sum of squares above the floor `l`:
`n ∑ (q - mean)² = n ∑ (q - l)² - R²`, where `R = ∑ q - n l`. -/
theorem centered_from_floor (q : ι → ℝ) (l : ℝ) (hn : 0 < Fintype.card ι) :
    (Fintype.card ι : ℝ) * ∑ i, (q i - (∑ j, q j) / (Fintype.card ι : ℝ)) ^ 2
      = (Fintype.card ι : ℝ) * ∑ i, (q i - l) ^ 2
        - (∑ i, q i - (Fintype.card ι : ℝ) * l) ^ 2 := by
  have hn' : (Fintype.card ι : ℝ) ≠ 0 := by positivity
  rw [sum_sq_centered q hn]
  have h : ∑ i, (q i - l) ^ 2 = ∑ i, q i ^ 2 - 2 * l * ∑ i, q i + (Fintype.card ι : ℝ) * l ^ 2 := by
    have : ∑ i, (q i - l) ^ 2 = ∑ i, (q i ^ 2 - 2 * l * q i + l ^ 2) := by
      apply Finset.sum_congr rfl; intro i _; ring
    rw [this, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum,
      Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  rw [h]
  field_simp
  ring

/-- The box bound of `box_sum_sq`, written with the width `W` and the mass `R` above the floor. -/
theorem floor_box_bound (q : ι → ℝ) (l W : ℝ) (hl : ∀ i, l ≤ q i) (hu : ∀ i, q i ≤ l + W)
    (m : ℤ) :
    ∑ i, (q i - l) ^ 2
      ≤ W * (∑ i, q i - (Fintype.card ι : ℝ) * l)
        - ((∑ i, q i - (Fintype.card ι : ℝ) * l) - m * W)
          * ((m + 1) * W - (∑ i, q i - (Fintype.card ι : ℝ) * l)) := by
  have h := box_sum_sq q l (l + W) hl hu m
  have e : l + W - l = W := by ring
  rw [e] at h
  exact h

/-- **Sharp form of `range_dispersion_bound`.**  If all values lie in `[l, l + W]` and `K`
bounds `j (n - j)` over the integers, then `n ∑ (q - mean)² ≤ K W²`.  With
`K = ⌊n/2⌋⌈n/2⌉` (`int_mul_sub_le_half`) the bound is attained by putting `⌊n/2⌋` values
at the top of the interval and the rest at the bottom (`two_point_dispersion`). -/
theorem range_dispersion_sharp (q : ι → ℝ) (l W K : ℝ) (hW : 0 < W)
    (hl : ∀ i, l ≤ q i) (hu : ∀ i, q i ≤ l + W)
    (hK : ∀ j : ℤ, (j : ℝ) * ((Fintype.card ι : ℝ) - j) ≤ K) :
    (Fintype.card ι : ℝ) * ∑ i, (q i - (∑ j, q j) / (Fintype.card ι : ℝ)) ^ 2 ≤ K * W ^ 2 := by
  by_cases hn0 : Fintype.card ι = 0
  · have : IsEmpty ι := Fintype.card_eq_zero_iff.mp hn0
    have hK0 := hK 0
    simp at hK0 ⊢
    positivity
  have hn : 0 < Fintype.card ι := Nat.pos_of_ne_zero hn0
  have hN1 : (1 : ℝ) ≤ Fintype.card ι := by exact_mod_cast hn
  obtain ⟨R, hR⟩ : ∃ R, R = ∑ i, q i - (Fintype.card ι : ℝ) * l := ⟨_, rfl⟩
  set m : ℤ := ⌊R / W⌋ with hm
  have hm1 : (m : ℝ) * W ≤ R := (le_div_iff₀ hW).mp (Int.floor_le _)
  have hm2 : R < ((m : ℝ) + 1) * W := (div_lt_iff₀ hW).mp (Int.lt_floor_add_one _)
  have hbox := floor_box_bound q l W hl hu m
  rw [← hR] at hbox
  rw [centered_from_floor q l hn, ← hR]
  obtain ⟨t, ht⟩ : ∃ t, t = R - m * W := ⟨_, rfl⟩
  have ht0 : 0 ≤ t := by linarith
  have htW : t ≤ W := by linarith
  -- the bound as a quadratic in `t`
  have hE : (Fintype.card ι : ℝ) * (W * R - (R - m * W) * ((m + 1) * W - R)) - R ^ 2
      = W ^ 2 * m * ((Fintype.card ι : ℝ) - m) - 2 * m * W * t
        + ((Fintype.card ι : ℝ) - 1) * t ^ 2 := by
    rw [ht]; ring
  have hchord := chord_core (Fintype.card ι : ℝ) m W t W hN1 ht0 htW
  have hK1 := hK m
  have hK2 := hK (m + 1)
  push_cast at hK2
  have hend : W ^ 2 * m * ((Fintype.card ι : ℝ) - m) - 2 * m * W * W
        + ((Fintype.card ι : ℝ) - 1) * W ^ 2
      = W ^ 2 * (((m : ℝ) + 1) * ((Fintype.card ι : ℝ) - (m + 1))) := by ring
  rw [hend] at hchord
  have hA : (W - t) * (W ^ 2 * m * ((Fintype.card ι : ℝ) - m)) ≤ (W - t) * (W ^ 2 * K) := by
    apply mul_le_mul_of_nonneg_left _ (by linarith)
    have : W ^ 2 * (m * ((Fintype.card ι : ℝ) - m)) ≤ W ^ 2 * K :=
      mul_le_mul_of_nonneg_left hK1 (by positivity)
    linarith
  have hB : t * (W ^ 2 * (((m : ℝ) + 1) * ((Fintype.card ι : ℝ) - (m + 1)))) ≤ t * (W ^ 2 * K) :=
    mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hK2 (by positivity)) ht0
  have hfinal : W * (W ^ 2 * m * ((Fintype.card ι : ℝ) - m) - 2 * m * W * t
        + ((Fintype.card ι : ℝ) - 1) * t ^ 2) ≤ W * (K * W ^ 2) := by
    nlinarith
  have hq : W ^ 2 * m * ((Fintype.card ι : ℝ) - m) - 2 * m * W * t
        + ((Fintype.card ι : ℝ) - 1) * t ^ 2 ≤ K * W ^ 2 :=
    le_of_mul_le_mul_left hfinal hW
  have hn' : (0 : ℝ) ≤ Fintype.card ι := by positivity
  have := mul_le_mul_of_nonneg_left hbox hn'
  linarith

/-- **Minimum spread of shares (no floor).**  If every share lies in `[l, l + δ]`, then
`n H - 1 ≤ ⌊n/2⌋⌈n/2⌉ δ²`; equivalently the spread of shares is at least
`√((n H - 1)/(⌊n/2⌋⌈n/2⌉))`. -/
theorem hhi_spread_sharp (s : ι → ℝ) (hs : ∑ i, s i = 1) (l δ : ℝ) (hδ : 0 < δ)
    (hl : ∀ i, l ≤ s i) (hu : ∀ i, s i ≤ l + δ) :
    (Fintype.card ι : ℝ) * ∑ i, s i ^ 2 - 1
      ≤ ((Fintype.card ι / 2 : ℕ) : ℝ) * ((Fintype.card ι : ℝ) - ((Fintype.card ι / 2 : ℕ) : ℝ))
        * δ ^ 2 := by
  have hn : 0 < Fintype.card ι := by
    rcases Nat.eq_zero_or_pos (Fintype.card ι) with h | h
    · have : IsEmpty ι := Fintype.card_eq_zero_iff.mp h
      simp at hs
    · exact h
  have hn' : (Fintype.card ι : ℝ) ≠ 0 := by positivity
  have h := range_dispersion_sharp s l δ _ hδ hl hu (int_mul_sub_le_half (Fintype.card ι))
  rw [hs] at h
  have hr := hhi_radius s hs hn
  rw [hr, mul_add, mul_one_div_cancel hn']
  linarith

/-! ## 3. The HHI ceiling with nonnegative shares -/

/-- **Sum-of-squares ceiling (the reduction behind Proposition `prop:range`).**  Let nonnegative values
lie in an interval `[l, l + W]` with `l ≥ 0` and total `Q`.  If `B` is at least every
two-point value `Q²/n + k (n-k) W²/n` with `k ≤ n`, `k W ≤ Q`, and at least the zero-floor value
`m W² + (Q - m W)²` for the `m` with `m W ≤ Q < (m+1) W` and `m < n`, then `∑ q² ≤ B`.
So the largest sum of squares is reached either with the floor at one of the positions
`l = (Q - k W)/n` or with the floor at zero. -/
theorem sumsq_ceiling (q : ι → ℝ) (Q l W B : ℝ) (hW : 0 < W) (hQ : ∑ i, q i = Q)
    (hl0 : 0 ≤ l) (hl : ∀ i, l ≤ q i) (hu : ∀ i, q i ≤ l + W)
    (hB1 : ∀ k : ℕ, k ≤ Fintype.card ι → (k : ℝ) * W ≤ Q →
        Q ^ 2 / (Fintype.card ι : ℝ) + k * ((Fintype.card ι : ℝ) - k) * W ^ 2 / Fintype.card ι ≤ B)
    (hB2 : ∀ m : ℕ, m < Fintype.card ι → (m : ℝ) * W ≤ Q → Q < ((m : ℝ) + 1) * W →
        (m : ℝ) * W ^ 2 + (Q - m * W) ^ 2 ≤ B) :
    ∑ i, q i ^ 2 ≤ B := by
  by_cases hn0 : Fintype.card ι = 0
  · have : IsEmpty ι := Fintype.card_eq_zero_iff.mp hn0
    have h := hB1 0 (by omega) (by simp [← hQ])
    simp [← hQ] at h ⊢
    simpa [hn0] using h
  have hn : 0 < Fintype.card ι := Nat.pos_of_ne_zero hn0
  have hN : (0 : ℝ) < Fintype.card ι := by exact_mod_cast hn
  have hN1 : (1 : ℝ) ≤ Fintype.card ι := by exact_mod_cast hn
  -- mass above the floor
  obtain ⟨R, hR⟩ : ∃ R, R = Q - (Fintype.card ι : ℝ) * l := ⟨_, rfl⟩
  have hSl : ∑ i, (q i - l) = R := by
    rw [Finset.sum_sub_distrib, hQ, Finset.sum_const, Finset.card_univ, nsmul_eq_mul, hR]
  have hR0 : 0 ≤ R := by
    rw [← hSl]; exact Finset.sum_nonneg (fun i _ => by linarith [hl i])
  have hRQ : R ≤ Q := by
    rw [hR]; nlinarith
  have hRn : R ≤ (Fintype.card ι : ℝ) * W := by
    have h : ∑ i, (q i - l) ≤ ∑ _i : ι, W := Finset.sum_le_sum (fun i _ => by linarith [hu i])
    rw [hSl, Finset.sum_const, Finset.card_univ, nsmul_eq_mul] at h
    linarith
  -- position of `R` on the grid `W ℕ`
  set m : ℕ := ⌊R / W⌋₊ with hm
  have hm1 : (m : ℝ) * W ≤ R := (le_div_iff₀ hW).mp (Nat.floor_le (div_nonneg hR0 hW.le))
  have hm2 : R < ((m : ℝ) + 1) * W := (div_lt_iff₀ hW).mp (Nat.lt_floor_add_one _)
  have hmn : m ≤ Fintype.card ι := by
    have h : (m : ℝ) ≤ Fintype.card ι := le_of_mul_le_mul_right (by linarith) hW
    exact_mod_cast h
  -- the box bound and the decomposition of the sum of squares
  have hbox := floor_box_bound q l W hl hu (m : ℤ)
  rw [hQ, ← hR] at hbox
  push_cast at hbox
  have hcent := centered_from_floor q l hn
  rw [hQ, ← hR] at hcent
  have hsc := sum_sq_centered q hn
  rw [hQ] at hsc
  -- n ∑ q² - Q² ≤ E(t), with t = R - m W
  obtain ⟨t, ht⟩ : ∃ t, t = R - m * W := ⟨_, rfl⟩
  have ht0 : 0 ≤ t := by linarith
  have hE : (Fintype.card ι : ℝ) * (W * R - (R - m * W) * ((m + 1) * W - R)) - R ^ 2
      = W ^ 2 * m * ((Fintype.card ι : ℝ) - m) - 2 * m * W * t
        + ((Fintype.card ι : ℝ) - 1) * t ^ 2 := by
    rw [ht]; ring
  have hmain : (Fintype.card ι : ℝ) * ∑ i, q i ^ 2 - Q ^ 2
      ≤ W ^ 2 * m * ((Fintype.card ι : ℝ) - m) - 2 * m * W * t
        + ((Fintype.card ι : ℝ) - 1) * t ^ 2 := by
    have h1 : (Fintype.card ι : ℝ) * ∑ i, q i ^ 2 - Q ^ 2
        = (Fintype.card ι : ℝ) * ∑ i, (q i - Q / (Fintype.card ι : ℝ)) ^ 2 := by
      rw [hsc]; field_simp
    have h2 := mul_le_mul_of_nonneg_left hbox hN.le
    rw [h1, hcent, ← hE]
    linarith
  -- turn the two kinds of bound on `B` into bounds on `n B - Q²`
  have conv1 : ∀ k : ℕ, k ≤ Fintype.card ι → (k : ℝ) * W ≤ Q →
      W ^ 2 * k * ((Fintype.card ι : ℝ) - k) ≤ (Fintype.card ι : ℝ) * B - Q ^ 2 := by
    intro k hk hkQ
    have h := hB1 k hk hkQ
    have e : Q ^ 2 / (Fintype.card ι : ℝ) + k * ((Fintype.card ι : ℝ) - k) * W ^ 2 / Fintype.card ι
        = (Q ^ 2 + W ^ 2 * k * ((Fintype.card ι : ℝ) - k)) / Fintype.card ι := by ring
    rw [e, div_le_iff₀ hN] at h
    linarith
  have hgoal : (Fintype.card ι : ℝ) * ∑ i, q i ^ 2 ≤ (Fintype.card ι : ℝ) * B := by
    rcases Nat.lt_or_ge m (Fintype.card ι) with hlt | hge
    · by_cases hfull : ((m : ℝ) + 1) * W ≤ Q
      · -- both neighbouring grid points are feasible: chord over `[0, W]`
        have htW : t ≤ W := by linarith
        have hc := chord_core (Fintype.card ι : ℝ) m W t W hN1 ht0 htW
        have hend : W ^ 2 * m * ((Fintype.card ι : ℝ) - m) - 2 * m * W * W
              + ((Fintype.card ι : ℝ) - 1) * W ^ 2
            = W ^ 2 * ((m + 1 : ℕ) : ℝ) * ((Fintype.card ι : ℝ) - ((m + 1 : ℕ) : ℝ)) := by
          push_cast; ring
        rw [hend] at hc
        have hk1 := conv1 m hmn (by linarith)
        have hk2 := conv1 (m + 1) (by omega) (by push_cast; linarith)
        have hA := mul_le_mul_of_nonneg_left hk1 (by linarith : (0 : ℝ) ≤ W - t)
        have hB := mul_le_mul_of_nonneg_left hk2 ht0
        have : W * (W ^ 2 * m * ((Fintype.card ι : ℝ) - m) - 2 * m * W * t
            + ((Fintype.card ι : ℝ) - 1) * t ^ 2)
            ≤ W * ((Fintype.card ι : ℝ) * B - Q ^ 2) := by linarith
        have := le_of_mul_le_mul_left this hW
        linarith
      · -- the top of the range is the zero floor: chord over `[0, Q - m W]`
        rw [not_le] at hfull
        obtain ⟨t₁, ht₁⟩ : ∃ t₁, t₁ = Q - m * W := ⟨_, rfl⟩
        have htt : t ≤ t₁ := by linarith
        have hc := chord_core (Fintype.card ι : ℝ) m W t t₁ hN1 ht0 htt
        have hk1 := conv1 m hmn (by linarith)
        have hz := hB2 m hlt (by linarith) hfull
        have hend : W ^ 2 * m * ((Fintype.card ι : ℝ) - m) - 2 * m * W * t₁
              + ((Fintype.card ι : ℝ) - 1) * t₁ ^ 2
            = (Fintype.card ι : ℝ) * ((m : ℝ) * W ^ 2 + (Q - m * W) ^ 2) - Q ^ 2 := by
          rw [ht₁]; ring
        rw [hend] at hc
        have hz' : (Fintype.card ι : ℝ) * ((m : ℝ) * W ^ 2 + (Q - m * W) ^ 2) - Q ^ 2
            ≤ (Fintype.card ι : ℝ) * B - Q ^ 2 := by
          have := mul_le_mul_of_nonneg_left hz hN.le
          linarith
        have hA := mul_le_mul_of_nonneg_left hk1 (by linarith : (0 : ℝ) ≤ t₁ - t)
        have hB := mul_le_mul_of_nonneg_left hz' ht0
        have hle : t₁ * (W ^ 2 * m * ((Fintype.card ι : ℝ) - m) - 2 * m * W * t
            + ((Fintype.card ι : ℝ) - 1) * t ^ 2)
            ≤ t₁ * ((Fintype.card ι : ℝ) * B - Q ^ 2) := by linarith
        rcases eq_or_lt_of_le (by linarith : (0 : ℝ) ≤ t₁) with h0 | hpos
        · -- `t₁ = 0` forces `t = 0`
          have : t = 0 := by linarith
          rw [this] at hmain
          linarith
        · have := le_of_mul_le_mul_left hle hpos
          linarith
    · -- `m = n`: every value sits at the top, `t = 0`
      have hmeq : m = Fintype.card ι := le_antisymm hmn hge
      have hmR : (m : ℝ) = Fintype.card ι := by exact_mod_cast hmeq
      have ht' : t = 0 := by
        have : R ≤ (m : ℝ) * W := by rw [hmR]; exact hRn
        linarith
      have hk1 := conv1 m hmn (by linarith)
      rw [ht'] at hmain
      linarith
  exact le_of_mul_le_mul_left hgoal hN

/-- **HHI ceiling `H̄(n, δ)`.**  Nonnegative shares within a spread `δ` (all in `[l, l + δ]`,
`l ≥ 0`) have an HHI no larger than any `B` that dominates the two-point values
`1/n + k (n-k) δ²/n` (`k δ ≤ 1`) and the zero-floor value `m δ² + (1 - m δ)²`
(`m = ⌊1/δ⌋ < n`). -/
theorem hhi_ceiling (s : ι → ℝ) (hs : ∑ i, s i = 1) (l δ B : ℝ) (hδ : 0 < δ)
    (hl0 : 0 ≤ l) (hl : ∀ i, l ≤ s i) (hu : ∀ i, s i ≤ l + δ)
    (hB1 : ∀ k : ℕ, k ≤ Fintype.card ι → (k : ℝ) * δ ≤ 1 →
        1 / (Fintype.card ι : ℝ) + k * ((Fintype.card ι : ℝ) - k) * δ ^ 2 / Fintype.card ι ≤ B)
    (hB2 : ∀ m : ℕ, m < Fintype.card ι → (m : ℝ) * δ ≤ 1 → 1 < ((m : ℝ) + 1) * δ →
        (m : ℝ) * δ ^ 2 + (1 - m * δ) ^ 2 ≤ B) :
    ∑ i, s i ^ 2 ≤ B :=
  sumsq_ceiling s 1 l δ B hδ hs hl0 hl hu
    (fun k hk hkQ => by simpa using hB1 k hk hkQ) hB2

/-- The same statement with the spread measured as `max - min` of the shares. -/
theorem hhi_ceiling_spread [Nonempty ι] (s : ι → ℝ) (hs : ∑ i, s i = 1) (h0 : ∀ i, 0 ≤ s i)
    (δ B : ℝ) (hδ : 0 < δ) (hspread : ∀ i j, s i - s j ≤ δ)
    (hB1 : ∀ k : ℕ, k ≤ Fintype.card ι → (k : ℝ) * δ ≤ 1 →
        1 / (Fintype.card ι : ℝ) + k * ((Fintype.card ι : ℝ) - k) * δ ^ 2 / Fintype.card ι ≤ B)
    (hB2 : ∀ m : ℕ, m < Fintype.card ι → (m : ℝ) * δ ≤ 1 → 1 < ((m : ℝ) + 1) * δ →
        (m : ℝ) * δ ^ 2 + (1 - m * δ) ^ 2 ≤ B) :
    ∑ i, s i ^ 2 ≤ B := by
  obtain ⟨i₀, _, hi₀⟩ := Finset.exists_min_image Finset.univ s Finset.univ_nonempty
  refine hhi_ceiling s hs (s i₀) δ B hδ (h0 i₀) (fun i => hi₀ i (Finset.mem_univ i)) ?_ hB1 hB2
  intro i
  have := hspread i i₀
  linarith

/-! ## 4. The ceiling is attained -/

/-- **Two-point configurations.**  With `k = |S|` firms at `b + δ` and the others at
`b = (1 - k δ)/n`, shares sum to one, lie in `[b, b + δ]` (nonnegative when `k δ ≤ 1`) and
`H = 1/n + k (n-k) δ²/n`.  Inverting, `δ_k = √((n H - 1)/(k (n - k)))` is the spread of the
two-point configuration with HHI `H`. -/
theorem two_point_attains [DecidableEq ι] (S : Finset ι) (δ : ℝ) (hn : 0 < Fintype.card ι) :
    let b := (1 - (S.card : ℝ) * δ) / (Fintype.card ι : ℝ)
    let s : ι → ℝ := fun i => if i ∈ S then b + δ else b
    ∑ i, s i = 1
      ∧ ∑ i, s i ^ 2
        = 1 / (Fintype.card ι : ℝ)
          + (S.card : ℝ) * ((Fintype.card ι : ℝ) - S.card) * δ ^ 2 / (Fintype.card ι : ℝ) := by
  intro b s
  have hnR : (Fintype.card ι : ℝ) ≠ 0 := by positivity
  have hsum : ∑ i, s i = 1 := by
    have hq : ∀ i : ι, s i = b + δ * (if i ∈ S then (1 : ℝ) else 0) := by
      intro i; simp only [s]; split_ifs <;> ring
    simp_rw [hq]
    rw [Finset.sum_add_distrib, ← Finset.mul_sum]
    simp only [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, Finset.sum_boole,
      Finset.filter_mem_eq_inter, Finset.univ_inter]
    simp only [b]
    field_simp
    ring
  refine ⟨hsum, ?_⟩
  have hr := hhi_radius s hsum hn
  have hd := two_point_dispersion S b δ hn
  have hs' : (fun i => if i ∈ S then b + δ else b) = s := rfl
  rw [hs', hsum] at hd
  rw [hr, hd]
  ring

/-- **Zero-floor configuration.**  `m` firms at `δ`, one at `1 - m δ`, the rest at zero: shares
in `[0, δ]` with `H = m δ² + (1 - m δ)²` (from `extremal_attains`). -/
theorem zero_floor_attains (n m : ℕ) (hmn : m < n) (δ : ℝ) (hδ : 0 ≤ δ)
    (h1 : (m : ℝ) * δ ≤ 1) (h2 : 1 < ((m : ℝ) + 1) * δ) :
    (∀ i, 0 ≤ extremal m δ 1 i ∧ extremal m δ 1 i ≤ δ)
      ∧ ∑ i ∈ Finset.range n, extremal m δ 1 i = 1
      ∧ ∑ i ∈ Finset.range n, extremal m δ 1 i ^ 2 = m * δ ^ 2 + (1 - m * δ) ^ 2 :=
  extremal_attains n m hmn δ 1 hδ (by linarith) (by linarith)

/-! ## 5. Cournot: the smallest band of marginal costs -/

/-- The two-level moment construction is a feasible nonnegative share vector
whenever the width is nonnegative and the lower level is nonnegative. -/
theorem two_point_feasible [DecidableEq ι] (S : Finset ι) (δ : ℝ)
    (hn : 0 < Fintype.card ι) (hδ : 0 ≤ δ) (hk : (S.card : ℝ) * δ ≤ 1) :
    let b := (1 - (S.card : ℝ) * δ) / (Fintype.card ι : ℝ)
    let s : ι → ℝ := fun i => if i ∈ S then b + δ else b
    (∀ i, 0 ≤ s i) ∧ (∀ i j, s i - s j ≤ δ) ∧
    ∑ i, s i = 1 ∧ ∑ i, s i ^ 2 =
      1 / (Fintype.card ι : ℝ) + (S.card : ℝ) * ((Fintype.card ι : ℝ) - S.card) *
        δ ^ 2 / (Fintype.card ι : ℝ) := by
  intro b s
  have hb : 0 ≤ b := div_nonneg (sub_nonneg.mpr hk) (by positivity)
  refine ⟨?_, ?_, two_point_attains S δ hn⟩
  · intro i
    change 0 ≤ (if i ∈ S then b + δ else b)
    split_ifs <;> linarith
  · intro i j
    change (if i ∈ S then b + δ else b) - (if j ∈ S then b + δ else b) ≤ δ
    split_ifs <;> linarith

/-- All HHIs between the uniform division and a feasible witness are attainable
with the same spread constraint. This includes the zero-width case. -/
theorem hhi_intermediate_spread [Nonempty ι] (p : ι → ℝ) (hp : ∑ i, p i = 1)
    (h0 : ∀ i, 0 ≤ p i) (δ H : ℝ) (hspread : ∀ i j, p i - p j ≤ δ)
    (hHlo : 1 / (Fintype.card ι : ℝ) ≤ H) (hHhi : H ≤ ∑ i, p i ^ 2) :
    ∃ s : ι → ℝ, (∀ i, 0 ≤ s i) ∧ (∀ i j, s i - s j ≤ δ) ∧
      ∑ i, s i = 1 ∧ ∑ i, s i ^ 2 = H := by
  obtain ⟨i₀, _, hi₀⟩ := Finset.exists_min_image Finset.univ p Finset.univ_nonempty
  have hlo : ∀ i, p i₀ ≤ p i := fun i => hi₀ i (Finset.mem_univ i)
  have hhi : ∀ i, p i ≤ p i₀ + δ := by
    intro i
    linarith [hspread i i₀]
  obtain ⟨s, hslo, hshi, hsum, hsq⟩ :=
    box_intermediate p (p i₀) (p i₀ + δ) H Fintype.card_pos hlo hhi
      (by simpa [hp] using hHlo) hHhi
  refine ⟨s, fun i => le_trans (h0 i₀) (hslo i), ?_, hsum.trans hp, hsq⟩
  intro i j
  linarith [hshi i, hslo j]

/-- Positive-width feasibility is equivalent to the ceiling inequality, given
a feasible maximizing witness and a ceiling dominating both candidate families.
This does not select a maximizing candidate or invert the frontier. -/
theorem hhi_feasible_iff_of_ceiling_witness [Nonempty ι] (p : ι → ℝ) (hp : ∑ i, p i = 1)
    (h0 : ∀ i, 0 ≤ p i) (δ H B : ℝ) (hδ : 0 < δ)
    (hspread : ∀ i j, p i - p j ≤ δ) (hB : ∑ i, p i ^ 2 = B)
    (hHlo : 1 / (Fintype.card ι : ℝ) ≤ H)
    (hB1 : ∀ k : ℕ, k ≤ Fintype.card ι → (k : ℝ) * δ ≤ 1 →
        1 / (Fintype.card ι : ℝ) + k * ((Fintype.card ι : ℝ) - k) * δ ^ 2 / Fintype.card ι ≤ B)
    (hB2 : ∀ m : ℕ, m < Fintype.card ι → (m : ℝ) * δ ≤ 1 → 1 < ((m : ℝ) + 1) * δ →
        (m : ℝ) * δ ^ 2 + (1 - m * δ) ^ 2 ≤ B) :
    (∃ s : ι → ℝ, (∀ i, 0 ≤ s i) ∧ (∀ i j, s i - s j ≤ δ) ∧
      ∑ i, s i = 1 ∧ ∑ i, s i ^ 2 = H) ↔ H ≤ B := by
  constructor
  · rintro ⟨s, hs0, hsd, hsum, hsq⟩
    rw [← hsq]
    exact hhi_ceiling_spread s hsum hs0 δ B hδ hsd hB1 hB2
  · intro h
    exact hhi_intermediate_spread p hp h0 δ H hspread hHlo (by simpa [hB] using h)

omit [Fintype ι] in
/-- Feasible shares give unrestricted real costs satisfying the Cournot
first-order equalities with cost differences at most ρP, not necessarily a
global equilibrium or costs above any independent floor. -/
theorem cournot_foc_cost_band_witness (P η ρ : ℝ) (hP : 0 < P) (hη : 0 < η)
    (s : ι → ℝ) (hs : ∀ i j, s i - s j ≤ η * ρ) :
    ∃ mc : ι → ℝ, (∀ i, P - mc i = P * s i / η) ∧
      (∀ i j, mc j - mc i ≤ ρ * P) := by
  refine ⟨fun i => P - P * s i / η, fun i => by ring, ?_⟩
  intro i j
  have h := mul_le_mul_of_nonneg_left (hs i j) hP.le
  have h' : P * (s i - s j) / η ≤ ρ * P := by
    apply (div_le_iff₀ hη).2
    nlinarith only [h]
  calc
    (P - P * s j / η) - (P - P * s i / η) = P * (s i - s j) / η := by ring
    _ ≤ ρ * P := h'


/-- **Minimum cost bound.**  Under Cournot with demand elasticity `η` (Lerner index of firm `i`
equal to `s i / η`, i.e. `P - mc i = P s i / η`), marginal costs in a band `[a₀, a₀ + w]`
force the shares into a spread `δ = η w / P`, so `H ≤ H̄(n, η w / P)`.  Read backwards: if
the observed `H` exceeds `H̄(n, δ)`, costs must differ by more than `P δ / η`. This lemma proves positive-width necessity; the paper's closed-form inversion is separate. -/
theorem cournot_min_cost_range (P η a₀ w B : ℝ) (hP : 0 < P) (hη : 0 < η) (hw : 0 < w)
    (s mc : ι → ℝ) (hs : ∑ i, s i = 1) (h0 : ∀ i, 0 ≤ s i)
    (hfoc : ∀ i, P - mc i = P * s i / η)
    (hlo : ∀ i, a₀ ≤ mc i) (hhi : ∀ i, mc i ≤ a₀ + w)
    (hB1 : ∀ k : ℕ, k ≤ Fintype.card ι → (k : ℝ) * (η * w / P) ≤ 1 →
        1 / (Fintype.card ι : ℝ)
          + k * ((Fintype.card ι : ℝ) - k) * (η * w / P) ^ 2 / Fintype.card ι ≤ B)
    (hB2 : ∀ m : ℕ, m < Fintype.card ι → (m : ℝ) * (η * w / P) ≤ 1 →
        1 < ((m : ℝ) + 1) * (η * w / P) →
        (m : ℝ) * (η * w / P) ^ 2 + (1 - m * (η * w / P)) ^ 2 ≤ B) :
    ∑ i, s i ^ 2 ≤ B := by
  have hshare : ∀ i, s i = η * (P - mc i) / P := by
    intro i
    have := hfoc i
    field_simp
    field_simp at this
    linarith
  set l := η * (P - a₀ - w) / P with hl
  have hδ : 0 < η * w / P := by positivity
  have hlo' : ∀ i, l ≤ s i := by
    intro i
    rw [hshare i, hl]
    apply div_le_div_of_nonneg_right _ hP.le
    have := hhi i
    nlinarith
  have hhi' : ∀ i, s i ≤ l + η * w / P := by
    intro i
    rw [hshare i, hl, ← add_div]
    apply div_le_div_of_nonneg_right _ hP.le
    have := hlo i
    nlinarith
  refine hhi_ceiling s hs (max l 0) (η * w / P) B hδ (le_max_right _ _)
    (fun i => max_le (hlo' i) (h0 i)) (fun i => ?_) hB1 hB2
  have := hhi' i
  have := le_max_left l 0
  linarith

omit [Fintype ι] in
/-- The cost gap between two firms under Cournot, in units of price, is the gap in shares
divided by `η`: `(mc j - mc i)/P = (s i - s j)/η`. -/
theorem cournot_cost_gap (P η : ℝ) (hP : 0 < P) (s mc : ι → ℝ)
    (hfoc : ∀ i, P - mc i = P * s i / η) (i j : ι) :
    (mc j - mc i) / P = (s i - s j) / η := by
  have h1 := hfoc i
  have h2 := hfoc j
  have : mc j - mc i = P * s i / η - P * s j / η := by linarith
  rw [this]
  field_simp

/-! ## 6. The conduct plane -/

omit [Fintype ι] in
/-- Conjectural-variation side (`-1 ≤ y ≤ 0`): with `P - mc i = (1 + y) B q i`, the cost gap
is `(1 - |y|)` times the Cournot gap `B (q i - q j)`. -/
theorem conduct_cost_gap_cv (P B y : ℝ) (hy : y ≤ 0) (q mc : ι → ℝ)
    (hfoc : ∀ i, P - mc i = (1 + y) * B * q i) (i j : ι) :
    mc j - mc i = (1 - |y|) * (B * (q i - q j)) := by
  have h1 := hfoc i
  have h2 := hfoc j
  rw [abs_of_nonpos hy]
  linear_combination h1 - h2

omit [Fintype ι] in
/-- Profit-weight side (`0 ≤ y ≤ 1`): with `P - mc i = B (q i + y (Q - q i))`, the cost gap
is again `(1 - |y|)` times the Cournot gap. -/
theorem conduct_cost_gap_pw (P B y Q : ℝ) (hy : 0 ≤ y) (q mc : ι → ℝ)
    (hfoc : ∀ i, P - mc i = B * (q i + y * (Q - q i))) (i j : ι) :
    mc j - mc i = (1 - |y|) * (B * (q i - q j)) := by
  have h1 := hfoc i
  have h2 := hfoc j
  rw [abs_of_nonneg hy]
  linear_combination h1 - h2

/-- Sales-weighted Lerner index on the conjectural side: `L̄ = (1 + y) H / η`. -/
theorem conduct_lerner_cv (P η y : ℝ) (s mc : ι → ℝ)
    (hfoc : ∀ i, (P - mc i) / P = (1 + y) * s i / η) :
    ∑ i, s i * ((P - mc i) / P) = (1 + y) * (∑ i, s i ^ 2) / η := by
  have : ∀ i, s i * ((P - mc i) / P) = (1 + y) / η * s i ^ 2 := by
    intro i; rw [hfoc i]; ring
  rw [Finset.sum_congr rfl (fun i _ => this i), ← Finset.mul_sum]
  ring

/-- Sales-weighted Lerner index on the profit-weight side: `L̄ = (y + (1 - y) H)/η`. -/
theorem conduct_lerner_pw (P η y : ℝ) (s mc : ι → ℝ) (hs : ∑ i, s i = 1)
    (hfoc : ∀ i, (P - mc i) / P = ((1 - y) * s i + y) / η) :
    ∑ i, s i * ((P - mc i) / P) = (y + (1 - y) * ∑ i, s i ^ 2) / η := by
  have : ∀ i, s i * ((P - mc i) / P) = (1 - y) / η * s i ^ 2 + y / η * s i := by
    intro i; rw [hfoc i]; ring
  rw [Finset.sum_congr rfl (fun i _ => this i), Finset.sum_add_distrib, ← Finset.mul_sum,
    ← Finset.mul_sum, hs]
  ring

/-! ## 7. Accounting markups -/

/-- If marginal cost is `γ` times average variable cost, the Lerner index is
`1 - γ v` with `v = AVC / P`. -/
theorem accounting_lerner (P γ avc : ℝ) (hP : P ≠ 0) :
    (P - γ * avc) / P = 1 - γ * (avc / P) := by
  field_simp

/-- Sales-weighted version: with a common `γ`, the sales-weighted Lerner index is `1 - γ V`,
where `V = ∑ s i v i` is the industry ratio of variable cost to revenue. -/
theorem accounting_lerner_weighted (γ : ℝ) (s v : ι → ℝ) (hs : ∑ i, s i = 1) :
    ∑ i, s i * (1 - γ * v i) = 1 - γ * ∑ i, s i * v i := by
  have : ∀ i, s i * (1 - γ * v i) = s i - γ * (s i * v i) := by intro i; ring
  rw [Finset.sum_congr rfl (fun i _ => this i), Finset.sum_sub_distrib, ← Finset.mul_sum, hs]

/-- **Accounting band.**  With `γ ∈ [γ_lo, γ_hi]` and variable cost a share `V = 1 - π/R - f`
of revenue with fixed-cost share `f ∈ [f_lo, f_hi]`, the Lerner index `1 - γ V` lies in
`[1 - γ_hi (1 - π/R - f_lo), 1 - γ_lo (1 - π/R - f_hi)]` (when the variable-cost shares are
nonnegative). -/
theorem accounting_band (γ γlo γhi f flo fhi m : ℝ) (hγ1 : γlo ≤ γ) (hγ2 : γ ≤ γhi)
    (hγ0 : 0 ≤ γlo) (hf1 : flo ≤ f) (hf2 : f ≤ fhi) (hV : 0 ≤ 1 - m - fhi) :
    1 - γhi * (1 - m - flo) ≤ 1 - γ * (1 - m - f)
      ∧ 1 - γ * (1 - m - f) ≤ 1 - γlo * (1 - m - fhi) := by
  constructor
  · have h1 : 0 ≤ 1 - m - f := by linarith
    nlinarith
  · have h1 : 0 ≤ 1 - m - f := by linarith
    nlinarith

end CournotGeometry
