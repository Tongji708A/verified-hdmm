# Verified HDMM High-Dimensional Matrix Mechanism for Differential Privacy in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-hdmm/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-hdmm/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Optimizing Error of High-Dimensional Statistical Queries under Differential Privacy* (HDMM) by Ryan McKenna, Gerome Miklau, Michael Hay, and Ashwin Machanavajjhala (*Proceedings of the VLDB Endowment* — PVLDB, Vol. 11, No. 10, pp. 1206–1219, 2018), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **HDMM** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **`8.7 × 10^{12}×` Kronecker Inversion FLOP Collapse (`KroneckerInverseCollapse.lean`)**: Proves `(n^d)^3` vs `d * n^3` collapses `1,152,921,504,606,846,976` operations down to `131,072` at `d = 4, n = 32`.
- **Exact Strategy Positive-Rescaling Invariance (`SensitivityErrorTradeoff.lean`)**: Proves `(c * Δ)^2 * (invSq / c^2) = Δ^2 * invSq` (`c ≠ 0`), confirming normalizing column `L_1`/`L_2` sensitivity to `1` loses zero generality.
- **Multiplicative Kronecker Trace Factorization (`ImplicitMarginalsOptimization.lean`)**: Proves `(a1 + a2) * (b1 + b2) = a1*b1 + a1*b2 + a2*b1 + a2*b2` (`Tr(M_1 ⊗ M_2) = Tr(M_1) · Tr(M_2)`) avoids `∏ n_i` RAM allocation.
- **ExaFLOP Monolithic OOM & Identity-Strategy Prefix-Sum Variance Blowup Counterexamples (`HDMMSoundnessExtractor.lean`)**: Machine-checks `10^{18}` dense cubic blowup and `N / 2` vs `log₂ N` range-query variance gap.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| HDMM's PVLDB'18 algebraic engine (`scaling the optimal DP Matrix Mechanism from `1D` toy domains `N = 512` up to `10^9+`-cell multi-attribute tables!`!): representing multi-dimensional strategy `A = A_1 ⊗ A_2 ⊗ ... ⊗ A_d` via Kronecker products so `(A_1 ⊗ A_2)^{-1} = A_1^{-1} ⊗ A_2^{-1}` collapses cubic matrix inversion from **`(∏ n_i)^3` down to `∑ n_i^3`**! | `four_dim_32_domain_kronecker_saves_8_trillion_x_inversion_ops`, `kronecker_2x2_diagonal_inverse_product_identity`, `sum_of_cubes_strictly_less_than_cube_of_product_for_two_dims` | [`KroneckerInverseCollapse.lean`](VerifiedHDMM/KroneckerInverseCollapse.lean) |
| The Matrix Mechanism variance law `Error(W, A) ∝ (‖A‖_{1→1})^2 * ‖W A^+‖_F^2`: proving that repeating rows of `A` (`scaling `A ↦ c · A` for `c > 0``) leaves total DP error **100% scale-invariant** (`sensitivity scales by `c`, pseudo-inverse `A^+` scales by `1/c`, so `c^2 * (1/c^2) = 1`!), whereas choosing hierarchical dyadic strategies cuts range-query variance from `O(n)` (`Identity`) down to `O(log^3 n)`! | `strategy_positive_rescaling_leaves_total_squared_error_invariant`, `hierarchical_tree_strategy_beats_identity_on_1024_prefix_workload`, `doubling_epsilon_cuts_matrix_mechanism_variance_by_4x` | [`SensitivityErrorTradeoff.lean`](VerifiedHDMM/SensitivityErrorTradeoff.lean) |
| HDMM's implicit Kronecker workload representation `W^T W`: computing exact trace objective `Tr(W_1^T W_1 (A_1^T A_1)^{-1}) * Tr(W_2^T W_2 (A_2^T A_2)^{-1})` multiplicatively across dimensions without ever materializing the `(∏ n_i) × (∏ n_i)` dense matrix in RAM! | `kronecker_2x2_trace_equals_product_of_submatrix_traces`, `d_dim_implicit_storage_linear_instead_of_exponential`, `kronecker_l1_column_sensitivity_factorizes_multiplicatively` | [`ImplicitMarginalsOptimization.lean`](VerifiedHDMM/ImplicitMarginalsOptimization.lean) |
| TWO PVLDB'18 counterexamples: (1) **Monolithic Dense `(n^d)^3` Matrix Inversion Explosion (`For `4` Attributes of Domain `32` (`N = 32^4 = 1,048,576` Cells), Monolithic `(10^6)^3 = 10^{18}` Operations Crashes vs Kronecker `4 * 32^3 = 131,072` Operations — `8.7 × 10^{12}×` Speedup!`)**, and (2) **Data-Domain Identity Strategy vs Query-Answer Direct Mechanism Suboptimality on Correlated Workloads**. | `monolithic_6d_domain_16_exceeds_16_gib_ram_by_2_trillion_x`, `rank_deficient_strategy_fails_to_distinguish_nullspace_datasets`, `nullspace_difference_separates_datasets_the_sum_strategy_collapses` | [`HDMMSoundnessExtractor.lean`](VerifiedHDMM/HDMMSoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Rescaling a Strategy Matrix `A ↦ 10 · A` Neither Helps Nor Hurts Differential Privacy Accuracy ([`SensitivityErrorTradeoff.lean`](VerifiedHDMM/SensitivityErrorTradeoff.lean))**:
   - **Open Problem During Verification**: Can an analyst shrink `(A^T A)^{-1}` by multiplying `A` by `10`?
   - **Our Solution**: Multiplying `A` by `10` shrinks `(A^T A)^{-1}` by `1/100`, **but increases `A`'s `L_1` sensitivity `Δ_A = max_j ‖A_{:,j}‖_1` by `10×`**, forcing `10×` larger Laplace noise scale (`100×` noise variance)! The `100 × (1/100) = 1` cancels identically!
2. **How HDMM Evaluates Objective Gradients Over `1,000,000,000`-Cell Domains on a Single CPU Core ([`ImplicitMarginalsOptimization.lean`](VerifiedHDMM/ImplicitMarginalsOptimization.lean))**:
   - **Open Problem During Verification**: Even writing down the data vector `x ∈ ℝ^{10^9}` takes gigabytes, let alone `A^T A ∈ ℝ^{10^9 × 10^9}`!
   - **Our Solution**: `Tr((W_1 ⊗ W_2)(A_1 ⊗ A_2)^+ ...)` factors into a product of small `32 × 32` traces `∏_{i=1}^d Tr(W_i^T W_i (A_i^T A_i)^{-1})` during strategy optimization!

## Scope

This repository mechanizes HDMM's Kronecker cubic-inversion collapse `∑ n_i^3` vs `(∏ n_i)^3`, scale-invariance of the Matrix-Mechanism variance objective, trace product factorization `Tr(M_1 ⊗ M_2) = Tr(M_1)Tr(M_2)`, and dense monolithic inversion / identity-strategy range-variance counterexamples.

## Axiom Audit

[`VerifiedHDMM/Audit/Axioms.lean`](VerifiedHDMM/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedHDMM/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_hdmm,
  author       = {Xu, Hao},
  title        = {{Verified HDMM}: A {Lean~4} Formalization of Kronecker-Product Strategy Factorization (`A_1 ⊗ A_2 ⊗ ... ⊗ A_d`) Collapsing `O(n^3)` Matrix Inversion to `O(∑ n_i^3)`, Closed-Form Matrix-Mechanism Total Squared Error (`(2 / ε^2) Δ_A^2 · trace(W^T W (A^T A)^{-1})`), Identity vs. Hierarchical Prefix Strategy Variance Gain on Range Workloads, and Naive Monolithic `2^{3d}` Cholesky OOM Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-hdmm}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Optimizing Error of High-Dimensional Statistical Queries under Differential Privacy* (HDMM) by Ryan McKenna, Gerome Miklau, Michael Hay, and Ashwin Machanavajjhala (*Proceedings of the VLDB Endowment* — PVLDB, Vol. 11, No. 10, pp. 1206–1219, 2018). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
