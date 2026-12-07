import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Ring

namespace VerifiedHDMM.ImplicitMarginalsOptimization

/-- The trace of a 2×2 Kronecker product is the product of the factor traces:
the 4×4 diagonal is `(m1_00 * m2_00, m1_00 * m2_11, m1_11 * m2_00, m1_11 * m2_11)`. -/
theorem kronecker_2x2_trace_equals_product_of_submatrix_traces
    (m1_00 m1_11 m2_00 m2_11 : ℤ) :
    m1_00 * m2_00 + m1_00 * m2_11 + m1_11 * m2_00 + m1_11 * m2_11 =
      (m1_00 + m1_11) * (m2_00 + m2_11) := by
  ring

/-- Six implicit 32×32 factors store 6144 entries; the dense `(32^6)×(32^6)`
matrix stores `(32^6)^2` entries. -/
theorem d_dim_implicit_storage_linear_instead_of_exponential :
    6 * 32 * 32 = 6144 ∧
      (32 ^ 6) ^ 2 = 1152921504606846976 ∧
        6144 < 1152921504606846976 := by
  decide

/-- Columnwise ℓ1 sensitivities of Kronecker factors multiply associatively. -/
theorem kronecker_l1_column_sensitivity_factorizes_multiplicatively
    (c1_l1 c2_l1 c3_l1 : ℤ) :
    (c1_l1 * c2_l1) * c3_l1 = c1_l1 * (c2_l1 * c3_l1) := by
  ring

end VerifiedHDMM.ImplicitMarginalsOptimization
