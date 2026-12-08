#!/usr/bin/env bash
# Rebuilds every number, table input and figure in the paper, then the paper itself.
#   ./run_all.sh            everything
#   ./run_all.sh code       Python programs only
#   ./run_all.sh paper      LaTeX only
#   ./run_all.sh lean       Lean proofs only (needs elan; see lean/README.md)
#   ./run_all.sh packages   tests of the Python package
set -euo pipefail
cd "$(dirname "$0")"
what="${1:-all}"
PY="${PYTHON:-python3}"

have() { for f in "$@"; do [ -f "data/$f" ] || return 1; done; }
run_code() {
  mkdir -p results paper/figures data/maize
  local lab=1 wits=1 maize=1
  have hno2004_data_two_are_few.tab ahow2010_data.dta hno2002_data.xlsx || lab=0
  have india_phosphate_wits_annual.csv india_phosphate_wits_historical_2006_2009.csv || wits=0
  have "Berquist and Dinerstein (2020)/temp/trader_analysis_data_trim.csv" || maize=0
  ( cd code
    $PY 03_simulations.py > ../results/log_03_simulations.txt
    $PY 12_tetrahedron.py > ../results/log_12_tetrahedron.txt
    $PY 13_maize_geometry.py > ../results/log_13_maize_geometry.txt
    if [ $lab = 1 ]; then
      $PY 01_experiments.py      > ../results/log_01_experiments.txt
      $PY 06_checks.py           > ../results/log_06_checks.txt
    else echo "Experimental data not found in data/: skipping 01, 04, 06 (see data/README.md)"; fi
    if [ $wits = 1 ]; then $PY 07_policy.py > ../results/log_07_policy.txt
    else echo "WITS extracts not found in data/: skipping 07 (see data/README.md)"; fi
    if [ $maize = 1 ]; then
      $PY 10_maize.py            > ../results/log_10_maize.txt
      $PY 11_maize_robustness.py > ../results/log_11_maize_robustness.txt
    else echo "Bergquist-Dinerstein package not found in data/: skipping 10, 11 (see data/README.md)"; fi
    if [ $lab = 1 ]; then $PY 04_figures.py > ../results/log_04_figures.txt; fi
  )
  # Section 8 (costs implied by Cournot): checks need no data; the tables need the maize market-weeks
  ( cd additional_analyses/inverse_bounds/code
    $PY 00_checks.py > /dev/null
    if [ -f ../../../data/maize/market_weeks.csv ]; then $PY 01_inverse_bounds.py > /dev/null
    else echo "data/maize/market_weeks.csv not found: skipping 01_inverse_bounds (run 10_maize.py first)"; fi
  )
  echo "Skipped programs leave the shipped results/ and paper/figures/ as they are."
}
run_packages() { ( cd packages/python && PYTHONPATH=src $PY -m pytest -q tests ); }
run_paper() {
  ( cd paper
    pdflatex -interaction=nonstopmode -halt-on-error geometry_of_cournot > /dev/null
    bibtex geometry_of_cournot > /dev/null
    pdflatex -interaction=nonstopmode -halt-on-error geometry_of_cournot > /dev/null
    pdflatex -interaction=nonstopmode -halt-on-error geometry_of_cournot > /dev/null
    echo "paper/geometry_of_cournot.pdf rebuilt" )
}
run_lean() { ./lean/check_axioms.sh; }

case "$what" in
  code) run_code ;;
  packages) run_packages ;;
  paper) run_paper ;;
  lean) run_lean ;;
  all) run_code; run_packages; run_paper
       if command -v lake > /dev/null; then run_lean; else echo "lake not found: skipping Lean (see lean/README.md)"; fi ;;
  *) echo "usage: $0 [all|code|packages|paper|lean]"; exit 2 ;;
esac
