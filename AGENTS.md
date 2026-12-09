# Paper formalization

In the mypubs workspace, read `../../AGENTS.md` and the binding `../../CONVENTIONS.md`.
For a standalone checkout, use the [workspace instructions](https://github.com/svaiter/mypubs/blob/main/AGENTS.md)
and [conventions](https://github.com/svaiter/mypubs/blob/main/CONVENTIONS.md). Paths in those documents are relative to mypubs.

Run `scripts/setup.sh` once per clone. Source `scripts/env.sh` before running Lake.
Run `scripts/check.sh` from this repository to check your changes.

Keep the pinned arXiv source in `tex/` or `.tex/` unmodified. Put reusable Lean results
and assumed literature results in SVaiterLib. Only the authors assign the remark statuses
`acknowledged` and `erratum`. From the mypubs root, run `scripts/validate papers/<bibkey>`
with this repository's bibkey to check the sidecars against the source and Lean.
