# Lean proofs for "The Geometry of Cournot Competition"

`CournotGeometry/Basic.lean` (36 theorems), `CournotGeometry/Attainment.lean`
(21 theorems), `CournotGeometry/Subset.lean` (3 theorems) and
`CournotGeometry/InverseBounds.lean` (20 theorems, Section 8: costs implied by Cournot) formalize the paper's results. `VERIFICATION.md` maps each proposition to
its theorems and says what is not formalized. All four files were compiled with Lean 4.36.0
and Mathlib v4.36.0, most recently on December 5, 2026: no errors, no `sorry`, and every theorem depends
only on the standard axioms `propext`, `Classical.choice`, `Quot.sound`
(`axioms_report.txt`).

## Checking it from a terminal

With `elan` installed (https://lean-lang.org/install/), from this folder:

    lake exe cache get      # downloads precompiled Mathlib
    ./check_axioms.sh       # builds, then lists the axioms behind every theorem

The script fails if any theorem uses `sorry`.

## Checking it yourself in VS Code

1. Install the "Lean 4" extension (publisher: leanprover). On first use it offers to
   install `elan`, the Lean version manager. Accept.
2. Open this `lean` folder in VS Code (File > Open Folder). The file `lean-toolchain`
   makes it use Lean 4.36.0.
3. In the VS Code terminal, from this folder:

       lake exe cache get      # downloads precompiled Mathlib (a few minutes, several GB on disk)
       lake build              # compiles the proofs (under a minute)

   `Build completed successfully` with no errors means every proof checks.
4. Open `CournotGeometry/Basic.lean` or `CournotGeometry/Attainment.lean`. Putting the cursor inside a proof shows the goal
   state in the "Lean Infoview" panel. To see which axioms a theorem uses, add a line
   such as `#print axioms CournotGeometry.capped_sum` at the end of the file.

Do not skip `lake exe cache get`: without it Lean compiles all of Mathlib from source,
which takes hours.
