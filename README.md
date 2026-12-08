# Geometric and computational hardness of bilevel programming — Lean 4 formalization

> J. Bolte, T. Lê, E. Pauwels, S. Vaiter, *Geometric and computational hardness of bilevel programming*,
> [arXiv:2407.12372v2](https://arxiv.org/abs/2407.12372v2) (Mathematical Programming, 2025).

Fully auto-formalized, without human intervention on the Lean code. Lean checks the proofs, **not** that the
statements say what the paper says: read the formalization remarks and the assumed results below. This repository
follows the conventions of [svaiter/mypubs](https://github.com/svaiter/mypubs/blob/main/CONVENTIONS.md).

**Explore it:** [samuelvaiter.com/publications/bolte2025geometric](https://samuelvaiter.com/publications/bolte2025geometric/)
(results, proof dependencies, links to the Lean declarations).

## Summary

* **18 statements** of the paper mapped to Lean in [`sidecar/map.yaml`](sidecar/map.yaml), with their fidelity:
  7 exact, 3 clarified, 1 generalized, 6 corrected, 1 partial (Theorem 3.2: the reduction is formalized, not the
  Σ₂ᵖ-hardness, since Mathlib has no complexity classes).
* **No `sorry`, no axiom**: every main theorem depends only on `propext`, `Classical.choice`, `Quot.sound`.
* **Assumed results: 3, all proved** (next section). Every main theorem is available without any assumption in
  `Bolte2025Geometric.Unconditional`.

## Assumed results

Three published results used by the paper are taken as **hypotheses** (never axioms), as classes of
[SVaiterLib](https://github.com/svaiter/SVaiterLib) (registry with citations: its `assumed.yaml`). The conditional
layer `Bolte2025Geometric` carries them as binders, visible in each signature; the unconditional layer discharges them
with the proofs of `SVaiterLib.Assumed.Proofs`.

| paper | assumed result | status |
|---|---|---|
| Theorem 2.3 (Tarski–Seidenberg) | `SVaiterLib.Assumed.TarskiSeidenberg` | **proved** (TauCeti, cylindrical algebraic decomposition) |
| Proposition 2.4 (closed semialgebraic sets) | `SVaiterLib.Assumed.FinitenessTheorem` | **proved** (SVaiterLib) |
| Proposition 2.5 (growth), **corrected statement** | `SVaiterLib.Assumed.PolynomialGrowth` | **proved** (SVaiterLib) |

Proposition 2.5 is false as stated for `n ≥ 2` (`1/(x₁ − x₂)` off the diagonal, `0` on it); the class adds
"bounded on bounded sets" (remark `e1`).

Which main theorems use which assumed result is extracted from Lean (`lake exe assumed`, see the validator of
svaiter/mypubs), never written by hand:

| paper | conditional form (`Bolte2025Geometric.`) | assumed results used | unconditional form |
|---|---|---|---|
| Theorem 1.1 | `exists_smooth_of_lowerSemicontinuous_proper` | none | (same) |
| Proposition 2.6 | `valueFun_isExtSemialgebraic` | TarskiSeidenberg | `Unconditional.valueFun_isExtSemialgebraic` |
| Corollary 2.9 | `cor29` | none | (same) |
| Theorem 2.12 | `thm212_eq_SA` | TarskiSeidenberg | `Unconditional.thm212_eq_SA` |
| Theorem 2.15 | `thm215_eq` | all three | `Unconditional.thm215_eq` |
| Theorem 2.18 | `thm218_main` | TarskiSeidenberg | `Unconditional.thm218_main` |
| Theorem 2.20 | `thm220_main` | TarskiSeidenberg, FinitenessTheorem | `Unconditional.thm220_main` |
| Theorem 2.21 | `thm221_eq` | all three | `Unconditional.thm221_eq` |
| §2.4 (pessimistic) | `pess_thm11` … `pess_thm221` | as optimistic | `Unconditional.pess_thm212` … `Unconditional.pess_thm221` |
| Lemma 3.3, Theorem 3.2 (reduction) | `SSI.lemma33`, `reduce_correct` | none | (same) |

## Formalization remarks

**Formalization remarks:** Items below reflect formalization notes, implicit hypotheses, or statement observations
surfaced during automated formalization. *These are not claims of errors in the paper unless marked "erratum
(confirmed by the authors)".*

The 29 remarks are in [`sidecar/remarks.yaml`](sidecar/remarks.yaml): 3 implicit hypotheses, 9 statement
observations, 17 formalization notes, each anchored in the TeX and linked to the Lean declarations; all have status
`open` (not yet reviewed by the authors). The longer discussion is the errata table of [`blueprint.md`](blueprint.md) §5.

## Repository

| path | content |
|---|---|
| `tex/` | arXiv v2 TeX, unmodified (hashes in `sidecar/source.lock`) |
| `Bolte2025Geometric/` | conditional layer: `Framework/` (argmin, value functions, Berge, classes), `Semialgebraic/`, `Gadgets/`, `Smooth/`, `Unbounded/`, `Bounded/`, `Convex/`, `Hardness/`, `Pessimistic.lean`, `Assumed.lean` (binder policy) |
| `Bolte2025Geometric/Unconditional/` | the main theorems with every assumed result discharged |
| `sidecar/` | `source.lock`, `map.yaml`, `remarks.yaml` (schemas in svaiter/mypubs) |
| `sidecar/editorial/` | editorial layer of the explorer: `content.json` (titles, summaries, proof steps, `uses` explanations, each anchored in the TeX or the Lean), `figures.js`, `ledger.json` (independent review verdicts, bound to claim and evidence hashes), `audit/` (review packets and calibration) |
| `formalization.yaml` | [formalization.yaml](https://github.com/mathlib-initiative/formalization.yaml) v0.4 metadata |
| `blueprint.md`, `notes/` | mathematical plan, research, audits and per-unit reports of the formalization |

## Build

Lean `leanprover/lean4:v4.36.0-rc2`; SVaiterLib `v2026.12.2`, which pins Mathlib `1b1ccf4b` and TauCeti `2c9b12be`.

```bash
scripts/setup.sh     # once: Mathlib oleans, and the mappings of TauCeti's olean cache
. scripts/env.sh     # in every shell: lets Lake fetch TauCeti modules instead of compiling them
lake build           # conditional and unconditional layers
scripts/check.sh     # build, forbidden tokens, no assumed-result instance in the conditional layer, axioms
```

From a [svaiter/mypubs](https://github.com/svaiter/mypubs) workspace, `scripts/validate papers/bolte2025geometric`
also checks the sidecar files (schemas, TeX hashes, anchors, Lean declarations) and writes `build/assumed.json`.

The explorer (proof map, statements and proofs from the TeX, Lean links, remarks, assumed results) is generated
from these files by the generator of svaiter/mypubs: `node explorer/build.mjs papers/bolte2025geometric`, output
in `build/explorer/`. It replaces the earlier `visual-paper/` generator (in the history of this repository).

This repository was `svaiter/HardnessBilevelProgramming` (library `HardnessBilevel`, namespace `Bilevel`).

## License

The Lean code, sidecar files and documentation are under [Apache-2.0](LICENSE). The files in `tex/` are the
authors' arXiv source, distributed under its arXiv licence (arXiv non-exclusive distribution licence 1.0), not under
Apache-2.0.
