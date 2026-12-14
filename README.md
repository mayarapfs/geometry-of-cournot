# The Geometry of Cournot Competition

Replication files for the paper by Mayara Felix: the paper's source, the programs that
produce every number and figure in it, the machine-checked proofs, and software that
implements the test.

The paper derives necessary conditions for Cournot competition in a market for a
homogeneous good that use only the market's price, total sales, number of firms and
Herfindahl index (HHI), combined with the elasticity or local slope of demand and bounds
on marginal costs. They are necessary conditions, not a full test of conduct.

A narrated video that explains the geometry is at
https://youtu.be/-tK-OqOs3CA.

## Contents

| Folder | Contents |
|---|---|
| `paper/` | LaTeX source and PDF |
| `code/` | Python programs behind every number, table and figure (`geometry.py` holds the calculations of Sections 2 to 4) |
| `data/` | Only `data/README.md`: where to download each input. No data from other papers is redistributed here |
| `results/` | Outputs of the programs, as cited in the paper |
| `additional_analyses/inverse_bounds/` | Programs and results behind Section 7 (costs implied by Cournot) |
| `lean/` | Lean 4 proofs: 90 theorems in five modules (Basic 36, Attainment 21, Subset 3, InverseBounds 24, Applications 6); `lean/VERIFICATION.md` maps each proposition to its theorems and lists what is not formalized |
| `packages/` | `cournotsphere` (provisional name) in Python, R and Stata |

## Reproducing everything

    pip install -r requirements.txt
    ./run_all.sh            # programs, package tests, paper, and Lean if `lake` is installed

or one part at a time: `./run_all.sh code`, `packages`, `paper`, `lean`.

- **Programs.** Two to three minutes in total. Random seeds are fixed. Rerun on December 7, 2026 (Python 3.13 and the versions in
  `requirements.txt`), every file in `results/*.json` was reproduced byte for byte.
- **Data.** None is included. `data/README.md` says where to download each input; a
  program whose inputs are missing is skipped, and the shipped `results/` stay in place.
  With all inputs present, every file in `results/*.json` was reproduced.
- **Paper.** `pdflatex`, `bibtex`, `pdflatex` twice, from `paper/`. The preamble uses
  `newtx` if installed and falls back to `txfonts`.
- **Proofs.** `lean/README.md`. In short: install `elan`, then from `lean/` run
  `lake exe cache get` and `./check_axioms.sh`. Rerun on December 7, 2026 with Lean 4.36.0:
  90 theorems checked, none using `sorry`.

## What has and has not been verified

- The proofs compile with no `sorry` and use only Lean's three standard axioms. What is
  not formalized is listed in the paper's Appendix G and in `lean/VERIFICATION.md`, with
  the way each statement is checked; most of those are checked numerically only.
- The Python package is tested against brute force. **The R and Stata versions have not
  been executed**; `packages/R/test_cases.R` and `packages/stata/cournotsphere_test.do`
  compare them with 300 markets computed in Python.
- The two GitHub workflows in `.github/workflows/` were written without being run.
- The demand slopes for the maize markets are the original authors' estimates, used as
  distributed.

## How this was produced

The draft and code were prepared with AI assistance (OpenAI Codex, Claude and Gemini)
under the author's direction; the research prompts are recorded in the paper's last appendix.

## License

The code is under the MIT license (`LICENSE`). The license does not cover the paper's
text.
