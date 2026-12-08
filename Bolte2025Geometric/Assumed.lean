/-
# Assumed literature results used by the paper

The paper uses three published results that the formalization takes as **hypotheses**, never as axioms. They are
classes of the shared library, with citations, literature statements and status in `SVaiterLib`'s `assumed.yaml`:

| paper | class | status |
|---|---|---|
| Theorem 2.3 (Tarski–Seidenberg) | `SVaiterLib.Assumed.TarskiSeidenberg` | proved (TauCeti) |
| Proposition 2.4 (closed semialgebraic sets) | `SVaiterLib.Assumed.FinitenessTheorem` | proved (SVaiterLib) |
| Proposition 2.5 (growth), **corrected** | `SVaiterLib.Assumed.PolynomialGrowth` | proved (SVaiterLib) |

Proposition 2.5 is false as stated for `n ≥ 2` (`1 / (x₁ - x₂)` off the diagonal, `0` on it); the class adds the
hypothesis "bounded on bounded sets" (see `sidecar/remarks.yaml`).

## Binder policy

* Every theorem of `Bolte2025Geometric` (the conditional layer) that uses one of these results takes the class as an
  instance-implicit binder, e.g. `[Assumed.TarskiSeidenberg]`, so it is visible in its signature.
* The conditional layer imports `SVaiterLib.Assumed` (classes, no instance), never `SVaiterLib.Assumed.Proofs`:
  `scripts/check.sh` checks that no instance of an assumed result is in scope there.
* `Bolte2025Geometric.Unconditional` imports the proofs and restates the main theorems with no binder.

This file only adds paper-specific restatements of the class fields in the paper's vocabulary.
-/
import SVaiterLib.Assumed
import Bolte2025Geometric.Semialgebraic.Basic

open SVaiterLib

namespace Bolte2025Geometric

/-- The semialgebraicity predicate of this formalization is definitionally TauCeti's, over `ℝ`, so the fields of the
`SVaiterLib.Assumed` classes apply to it with no glue. -/
theorem isSemialgebraic_iff_tauCeti {ι : Type*} (s : Set (ι → ℝ)) :
    IsSemialgebraic s ↔ TauCeti.IsSemialgebraic s := Iff.rfl

/-- `Assumed.PolynomialGrowth` restated with `IsSemialgebraicMap` (definitionally the same hypothesis). -/
theorem growth_of_isSemialgebraicMap [Assumed.PolynomialGrowth] {n : ℕ} {f : (Fin n → ℝ) → ℝ}
    (hf : IsSemialgebraicMap f) (hb : ∀ r : ℝ, ∃ B : ℝ, ∀ x, ∑ i, x i ^ 2 ≤ r → |f x| ≤ B) :
    ∃ (B : ℝ) (M : ℕ), ∀ x, |f x| ≤ B + (1 + ∑ i, x i ^ 2) ^ M :=
  Assumed.PolynomialGrowth.growth hf hb

end Bolte2025Geometric
