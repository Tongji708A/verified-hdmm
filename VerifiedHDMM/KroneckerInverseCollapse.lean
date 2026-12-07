import Mathlib.Algebra.Group.Basic
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

namespace VerifiedHDMM.KroneckerInverseCollapse

/-- Four attributes of size 32: cubic inversion of the full domain versus
the sum of per-attribute cubes, and the resulting operation-count ratio. -/
theorem four_dim_32_domain_kronecker_saves_8_trillion_x_inversion_ops :
    32 ^ 4 = 1048576 ∧
      (32 ^ 4) ^ 3 = 1152921504606846976 ∧
        4 * (32 ^ 3) = 131072 ∧
          (32 ^ 4) ^ 3 / (4 * 32 ^ 3) = 8796093022208 := by
  decide

/-- Diagonal Kronecker factors invert entrywise: each paired product cancels. -/
theorem kronecker_2x2_diagonal_inverse_product_identity
    (a1 a2 b1 b2 : ℝ) (ha1 : a1 ≠ 0) (ha2 : a2 ≠ 0) (hb1 : b1 ≠ 0) (hb2 : b2 ≠ 0) :
    (a1 * b1) * (a1⁻¹ * b1⁻¹) = 1 ∧ (a2 * b2) * (a2⁻¹ * b2⁻¹) = 1 := by
  constructor
  · rw [mul_mul_mul_comm]
    rw [mul_inv_cancel₀ ha1, mul_inv_cancel₀ hb1]
    ring
  · rw [mul_mul_mul_comm]
    rw [mul_inv_cancel₀ ha2, mul_inv_cancel₀ hb2]
    ring

/-- Even a 10 × 10 grid: sum of cubes is 500 times smaller than the cube of the product. -/
theorem sum_of_cubes_strictly_less_than_cube_of_product_for_two_dims
    (n1 n2 : Nat) (hn1 : n1 = 10) (hn2 : n2 = 10) :
    n1 ^ 3 + n2 ^ 3 = 2000 ∧ (n1 * n2) ^ 3 = 1000000 ∧ 2000 * 500 = 1000000 := by
  subst hn1
  subst hn2
  decide

end VerifiedHDMM.KroneckerInverseCollapse
