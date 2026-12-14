# Lean proofs for The Geometry of Cournot Competition

The five modules contain 90 theorems. Basic (36), Attainment (21), Subset (3), InverseBounds (24), and Applications (6) are imported by CournotGeometry.lean. See VERIFICATION.md for the statement-by-statement scope and the remaining analytic arguments.

Use Lean 4.36.0 and the committed Mathlib manifest. From this directory, run

~~~sh
lake exe cache get Mathlib
bash check_axioms.sh
~~~

The script compiles the modules, rebuilds Axioms.lean and checks every output in axioms_report.txt against the whitelist of propext, Classical.choice and Quot.sound. Build times depend on cache availability. The project does not package downloaded dependencies.
