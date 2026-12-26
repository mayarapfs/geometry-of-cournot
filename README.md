# The Geometry of Cournot Competition

Replication package for *The Geometry of Cournot Competition* by Mayara Felix (Yale
University and NBER): LaTeX source and compiled PDF, Python scripts that reproduce every
number, table, and figure, the laboratory and coal input datasets (redistributed under their
original open licenses; the Kenyan maize inputs must be downloaded, see `data/README.md`), Lean 4 machine-checked proofs, software packages (`cournotsphere`), and the log
of AI research prompts.

A Claude-generated narrated video explaining the homogeneous-good geometry is at
https://youtu.be/-tK-OqOs3CA.

## Contents

| Path | Contents |
|---|---|
| `paper/` | Main paper and Online Appendix (Appendices A–K): `geometry_of_cournot.tex` and compiled `geometry_of_cournot.pdf` |
| `code/` | Python scripts: homogeneous-good geometry, laboratory experiments, simulations, and Kenyan maize validation (`10_maize.py`, `11_maize_robustness.py`, `13_maize_geometry.py`, `14_maize_general_demand_uncertainty.py`, `04_figures.py`, etc.); the Belgian coal application (`16_coal_cartel.py`); and differentiated-product checks (`17_ellipse_figure.py`, `linear_checks.py`, `payroll.py`) |
| `data/` | Laboratory and coal input datasets; `data/README.md` gives full citations, DOIs, licenses, and download instructions, including for the Kenyan maize inputs, which are not redistributed here |
| `results/` | Generated JSON/CSV/LaTeX outputs read by the paper |
| `additional_analyses/inverse_bounds/` | Scripts and results for Section 3.5 (costs implied by Cournot) |
| `lean/` | Lean 4 proofs for homogeneous-good theorems (90 theorems across 5 modules, zero `sorry`); `lean/VERIFICATION.md` maps theorems to propositions |
| `lean/differentiated/` | Lean 4 verification of algebraic steps for differentiated products and labor markets (a separate Lean project, Lean 4.34.0) |
| `packages/` | `cournotsphere` (provisional name) implementations in Python, R, and Stata |
| `PROMPTS.md` | Verbatim initial research prompt and log of subsequent substantive AI prompts (including analyses set aside) |

An earlier, homogeneous-good-only version of the paper is in the repository's git history.

## Reproducing everything

```bash
pip install -r requirements.txt
./run_all.sh            # code, package tests, LaTeX PDF, and Lean (if lake is installed)
```

Or run one component at a time:

```bash
./run_all.sh code       # Python analysis and figures
./run_all.sh packages   # Python cournotsphere test suite
./run_all.sh paper      # Compile the PDF with pdflatex + bibtex
./run_all.sh lean       # Verify Lean 4 proofs (requires elan/lake)
```

- **Data:** Download the Kenyan maize inputs first (openICPSR project 119743; see
  `data/README.md`). Without them, `run_all.sh` skips the maize programs and keeps the
  shipped results and figures.
- **Runtime:** Most scripts finish in 2–3 minutes; `14_maize_general_demand_uncertainty.py`
  takes ~20 minutes (300 bootstrap draws of the Bergquist–Dinerstein demand slopes).
- **Paper:** Built with `pdflatex` + `bibtex` + `pdflatex` (three times) from `paper/`. The
  preamble uses `newtx` if installed and falls back to `txfonts`.
- **Lean proofs:** Install `elan`, then from `lean/` run `lake exe cache get` and
  `./check_axioms.sh`. Zero `sorry`; only Lean's three standard axioms (`propext`,
  `Classical.choice`, `Quot.sound`). `lean/differentiated/` builds the same way from its
  own folder.

## Verification notes

- Machine-checked vs. numerically checked statements are documented in Appendix K of the
  paper and in `lean/VERIFICATION.md`.
- The Python `cournotsphere` package is verified against brute-force search. The Stata
  version reproduces Python on 300 test markets; the R version is a direct translation
  shipped with the same test file (`packages/R/test_cases.R`).
- Original authors' published replication estimates (Bergquist and Dinerstein 2020 demand
  slopes; Delabastita and Rubens 2025 GMM markdowns and IV labor supply elasticity) are
  used as distributed.

## AI assistance

This README and the replication package documentation were written by Claude Fable and
Gemini Neon with guidance from Mayara Felix. OpenAI Codex, Anthropic's Claude, Duet,
OpenAI Astra, and Gemini assisted with derivations, code, simulations, figures, proof
checking, drafting, editing, and compiling/organizing the online appendix under the
author's direction. See `PROMPTS.md` for the full prompt log.

## License

Original code in this repository is released under the MIT License (`LICENSE`). Redistributed
datasets in `data/` remain under their respective original licenses as documented in
`data/README.md`. The MIT License does not cover the text of the paper.
