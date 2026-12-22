import Mathlib.Tactic.LinearCombination
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Analysis.Real.Sqrt

open Finset
namespace Static
variable {ι : Type*} [Fintype ι]

theorem group_slice (s : ι → ℝ) (q : ℝ) (hs : ∑ i, s i = q)
    (n : ℝ) (hn : n = Fintype.card ι) (hp : 0 < n) :
    ∑ i, (s i - q/n)^2 = ∑ i, (s i)^2 - q^2/n := by
  have h : ∑ i, (s i - q/n)^2 = ∑ i, (s i^2 - (2*q/n)*s i + (q/n)^2) := by
    exact Finset.sum_congr rfl fun i _ => by ring
  rw [h, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum,
      hs, Finset.sum_const, Finset.card_univ, nsmul_eq_mul, ← hn]
  field_simp
  ring

theorem independent (s : ι → ℝ) (a b q J : ℝ) (hs : ∑ i, s i = q)
    (hj : ∑ i, s i ^ 2 = J) :
    ∑ i, s i * (a+b*s i) = a*q+b*J := by
  calc
    _ = ∑ i, (a*s i + b*(s i)^2) := by exact sum_congr rfl fun i _ => by ring
    _ = _ := by rw [sum_add_distrib, ← mul_sum, ← mul_sum, hs, hj]

theorem common_owner (s : ι → ℝ) (a b q J : ℝ) (hs : ∑ i, s i = q)
    (hj : ∑ i, s i ^ 2 = J) :
    (∑ i, s i * (a+b*q)) - (∑ i, s i * (a+b*s i)) = b*(q^2-J) := by
  rw [independent s a b q J hs hj, ← sum_mul, hs]
  ring

theorem triple (a b c x y z d : ℝ)
    (hs : a+b+c=x+y+z) (hj : a^2+b^2+c^2=x^2+y^2+z^2) :
    (1+d*a)*(1+d*b)*(1+d*c) - (1+d*x)*(1+d*y)*(1+d*z)
      = d^3*(a*b*c-x*y*z) := by
  have hp : a*b+b*c+c*a=x*y+y*z+z*x := by
    nlinarith only [hj, congrArg (fun r : ℝ => r^2) hs]
  linear_combination d*hs + d^2*hp

theorem pair_slice (s t u v : ℝ) (hs : s+t+u+v=1) :
    s^2+t^2+u^2+v^2-1/4=(s+t-1/2)^2+((s-t)^2+(u-v)^2)/2 := by
  have he : v = 1-s-t-u := by linarith
  rw [he]
  ring

theorem rectangle_bound (x d e : ℝ)
    (h : (3*d/2)^2 ≤ (1/5-2*x)^2)
    (k : (3*e/2)^2 ≤ (1/5+2*x)^2)
    (hx : x^2 ≤ 1/100) :
    1/4+x^2+(d^2+e^2)/2 ≤ 133/450 := by
  linarith

theorem radius_budget (u v l r a b H : ℝ)
    (h : u+v=H) (hu : l ≤ u) (hu' : u ≤ r) (hv : a ≤ v) (hv' : v ≤ b) :
    max l (H-b) ≤ u ∧ u ≤ min r (H-a) := by
  exact ⟨max_le hu (by linarith), le_min hu' (by linarith)⟩

theorem support_count (q J p x y : ℝ) (hp : 1<p)
    (hy : 0<y) (hx : y<x) (hs : q=(p-1)*x+y)
    (hj : J=(p-1)*x^2+y^2) :
    (p-1)*J < q^2 ∧ q^2 < p*J := by
  rw [hs,hj]
  have hpos : 0 < (p-1)*(x-y)^2 :=
    mul_pos (by linarith) (sq_pos_of_pos (by linarith))
  have hpos' : 0 < y*((p-1)*(2*x-y)+y) :=
    mul_pos hy (add_pos (mul_pos (by linarith) (by linarith)) hy)
  constructor <;> nlinarith only [hpos,hpos']

#print axioms group_slice
#print axioms independent
#print axioms common_owner
#print axioms triple
#print axioms pair_slice
#print axioms rectangle_bound
#print axioms radius_budget
#print axioms support_count
end Static

namespace Static

theorem slice_sufficient (H J l r a b : ℝ)
    (hl : max l (H-b) ≤ J) (hu : J ≤ min r (H-a)) :
    l ≤ J ∧ J ≤ r ∧ a ≤ H-J ∧ H-J ≤ b := by
  obtain ⟨hl₁, hl₂⟩ := max_le_iff.mp hl
  obtain ⟨hu₁, hu₂⟩ := le_min_iff.mp hu
  exact ⟨hl₁, hu₁, by linarith, by linarith⟩

theorem internalization (q J Jlo Jhi b tau : ℝ)
    (h1 : Jlo ≤ J) (h2 : J ≤ Jhi) (ht : 0 ≤ tau) (hb : 0 ≤ b) :
    b*tau*(q^2-Jhi) ≤ b*((1-tau)*J+tau*q^2)-b*J ∧
    b*((1-tau)*J+tau*q^2)-b*J ≤ b*tau*(q^2-Jlo) := by
  have hp := mul_nonneg hb ht
  constructor
  · nlinarith only [mul_le_mul_of_nonneg_left h2 hp]
  · nlinarith only [mul_le_mul_of_nonneg_left h1 hp]

theorem circle_wedge (a b x y : ℝ) (hb : 0 ≤ b)
    (hx : x^2 ≤ 1/4) (hy : y^2 ≤ 1/4) :
    |(a+b*(1/4+x^2))-(a+b*(1/4+y^2))| ≤
      b * min (x^2+y^2) (1/2-(x^2+y^2)) := by
  rw [mul_min_of_nonneg _ _ hb]
  have px := mul_nonneg hb (sq_nonneg x)
  have py := mul_nonneg hb (sq_nonneg y)
  have ux := mul_le_mul_of_nonneg_left hx hb
  have uy := mul_le_mul_of_nonneg_left hy hb
  exact le_min (abs_le.mpr ⟨by linarith, by linarith⟩)
    (abs_le.mpr ⟨by linarith, by linarith⟩)

#print axioms slice_sufficient
#print axioms internalization
#print axioms circle_wedge
end Static
