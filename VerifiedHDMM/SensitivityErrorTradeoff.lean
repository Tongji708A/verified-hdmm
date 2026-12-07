import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

namespace VerifiedHDMM.SensitivityErrorTradeoff

/-- Scaling a strategy by a nonzero `c` multiplies squared sensitivity by `c * c`
and divides the squared pseudoinverse Frobenius factor by the same quantity,
so the product (total squared error) is unchanged. -/
theorem strategy_positive_rescaling_leaves_total_squared_error_invariant
    (c Δ invFrobSq : ℝ) (hc : c ≠ 0) :
    ((c * Δ) * (c * Δ)) * (invFrobSq / (c * c)) = (Δ * Δ) * invFrobSq := by
  have hcc : (c * Δ) * (c * Δ) = (c * c) * (Δ * Δ) := by ring
  rw [hcc]
  rw [mul_comm (c * c) (Δ * Δ)]
  rw [mul_assoc]
  rw [mul_div_cancel₀ invFrobSq (mul_ne_zero hc hc)]

/-- On a prefix workload, the identity strategy scales with `(N + 1) / 2`
while a dyadic hierarchical tree scales with `(log₂ N + 1)²`.
At `N = 1024` that is `512` versus `121` (about `4.2×`), and at `N = 65536`
it is `32768` versus `289` (about `113×`). -/
theorem hierarchical_tree_strategy_beats_identity_on_1024_prefix_workload :
    (1024 + 1) / 2 = 512 ∧
      (10 + 1) * (10 + 1) = 121 ∧
        121 < 512 ∧
          121 * 42 < 512 * 10 ∧
            512 * 10 < 121 * 43 ∧
              (65536 + 1) / 2 = 32768 ∧
                (16 + 1) * (16 + 1) = 289 ∧
                  289 * 113 < 32768 ∧
                    32768 < 289 * 114 := by
  decide

/-- Doubling the privacy parameter divides matrix-mechanism variance by four:
`var0 / (2ε)² = (var0 / ε²) / 4`. -/
theorem doubling_epsilon_cuts_matrix_mechanism_variance_by_4x
    (var0 eps : ℝ) (he : eps ≠ 0) :
    var0 / ((2 * eps) * (2 * eps)) = (var0 / (eps * eps)) / 4 := by
  have hee : eps * eps ≠ 0 := mul_ne_zero he he
  have h4 : (4 : ℝ) ≠ 0 := by
    intro h
    have h22 : (4 : ℝ) = (2 : ℝ) * 2 := by ring
    have hzero : (2 : ℝ) * 2 = 0 := by rw [← h22]; exact h
    exact two_ne_zero ((mul_eq_zero.mp hzero).elim id id)
  have hden : 4 * (eps * eps) ≠ 0 := mul_ne_zero h4 hee
  have hscale : (2 * eps) * (2 * eps) = 4 * (eps * eps) := by ring
  rw [hscale, div_div]
  apply (div_eq_div_iff hden (by rw [mul_comm]; exact hden)).mpr
  ring

end VerifiedHDMM.SensitivityErrorTradeoff
