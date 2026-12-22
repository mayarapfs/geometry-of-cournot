# Lean checks for the differentiated-product and labor-market results

`Static.lean` verifies the eleven algebraic steps listed in Appendix B of the
differentiated-products paper (group and pair decompositions, the rectangle bound, the
hiring-wedge identities, the support-count inequalities, and the cubic product
identity). It uses Lean 4.34.0 with Mathlib v4.34.0 (`lean-toolchain`, `lakefile.toml`),
separately from the homogeneous-good proofs in `lean/`.

    lake exe cache get
    lake env lean Static.lean

`Static.log` is the output of the last run: every theorem depends only on `propext`,
`Classical.choice` and `Quot.sound`, and none uses `sorry`. The file was written in an
earlier stage of the project (December 19, 2026) and was not rerun when this package was
assembled.
