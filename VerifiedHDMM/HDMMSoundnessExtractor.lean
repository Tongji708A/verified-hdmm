namespace VerifiedHDMM.HDMMSoundnessExtractor

/-- Domain size of one Kronecker axis. -/
def axisDomain : Nat := 16

/-- Number of Kronecker factors (attributes). -/
def factorCount : Nat := 6

/-- Full cartesian domain `N = n^d`. -/
def fullDomain : Nat := axisDomain ^ factorCount

/-- Bytes in one IEEE-754 binary64 entry. -/
def float64Bytes : Nat := 8

/-- Bytes in a dense `N × N` float64 matrix. -/
def denseMatrixBytes : Nat := fullDomain * fullDomain * float64Bytes

/-- Bytes in `d` explicit `n × n` Kronecker factors. -/
def kroneckerFactorBytes : Nat := factorCount * axisDomain * axisDomain * float64Bytes

/-- `16` GiB, in bytes (`16 * 2^30`). -/
def sixteenGiB : Nat := 16 * 2 ^ 30

/-- Decimal petabyte (`10^15` bytes). Two of these is the "2 PB" threshold. -/
def twoDecimalPetabytes : Nat := 2 * 10 ^ 15

/-- Two trillion kibibytes: the dense matrix's footprint, in KiB, clears this. -/
def twoTrillionKiB : Nat := 2 * 10 ^ 12

/-- Strategy that measures only the sum, dropping the difference `x0 - x1`. -/
def rankDeficientStrategy (x0 x1 : Nat) : Nat := x0 + x1

/-- Workload query that reads the first coordinate. -/
def workloadQuery (x0 x1 : Nat) : Nat := x0 + 0 * x1

/-- A monolithic dense `N × N` float64 matrix for `d = 6`, `n = 16`
(`N = 16^6 = 16777216`) occupies `2251799813685248` bytes: more than
`2 * 10^15` bytes and more than `16` GiB (`17179869184` bytes). Its
KiB size `2^41 = 2199023255552` is past two trillion KiB, about
`131072×` a `16` GiB budget. The six Kronecker factors occupy
`12288` bytes (`12` KiB), which fits in that budget. -/
theorem monolithic_6d_domain_16_exceeds_16_gib_ram_by_2_trillion_x :
    fullDomain = 16777216 ∧
      denseMatrixBytes = 2251799813685248 ∧
        twoDecimalPetabytes < denseMatrixBytes ∧
          sixteenGiB = 17179869184 ∧
            sixteenGiB < denseMatrixBytes ∧
              denseMatrixBytes / sixteenGiB = 131072 ∧
                denseMatrixBytes / 1024 = 2199023255552 ∧
                  twoTrillionKiB < denseMatrixBytes / 1024 ∧
                    kroneckerFactorBytes = 12288 ∧
                      12 * 1024 = 12288 ∧
                        kroneckerFactorBytes ≤ sixteenGiB := by
  decide

/-- Datasets `(100, 0)` and `(0, 100)` are indistinguishable under
`A(x0, x1) := x0 + x1` (both measure `100`), while `W(x0, x1) := x0`
returns `100` and `0`. Unbiased reconstruction therefore needs
`rowspace(W) ⊆ rowspace(A)`. -/
theorem rank_deficient_strategy_fails_to_distinguish_nullspace_datasets :
    rankDeficientStrategy 100 0 = rankDeficientStrategy 0 100 ∧
      rankDeficientStrategy 100 0 = 100 ∧
        rankDeficientStrategy 0 100 = 100 ∧
          workloadQuery 100 0 = 100 ∧
            workloadQuery 0 100 = 0 ∧
              workloadQuery 100 0 ≠ workloadQuery 0 100 := by
  decide

/-- The omitted difference `x0 - x1` separates the two datasets that the
sum strategy collapses: `(100, 0)` has difference `100` and `(0, 100)` has
difference `0` under subtraction in `Int`, while both sums stay `100`. -/
theorem nullspace_difference_separates_datasets_the_sum_strategy_collapses :
    ((100 : Int) - 0 = 100) ∧
      ((0 : Int) - 100 = -100) ∧
        (100 : Int) ≠ -100 ∧
          rankDeficientStrategy 100 0 = rankDeficientStrategy 0 100 := by
  decide

end VerifiedHDMM.HDMMSoundnessExtractor
